//
//  NetworkManager.swift
//  Hako
//
//  Created by Gao Tianrun on 19/4/24.
//

import SwiftUI
import AuthenticationServices
import KeychainAccess
import FeedKit
import URLMacro

@MainActor
class NetworkManager: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    @Published var isSignedIn = false
    @Published var user: User?
    static let shared = NetworkManager()

    // Caches
    let imageCache = NSCache<NSString, ImageCache>()
    var imageUrlMap = ThreadSafeDictionary<String, String>()

    let animeCache = ItemCache<Int, Anime>()
    let animeNextEpisodeCache = ItemCache<Int, NextAiringEpisode?>()
    let animeCharactersCache = ItemCache<Int, [ListCharacter]>()
    let animeStaffsCache = ItemCache<Int, [Staff]>()
    let animeRelatedMangaCache = ItemCache<Int, [RelatedItem]>()

    let mangaCache = ItemCache<Int, Manga>()
    let mangaCharactersCache = ItemCache<Int, [ListCharacter]>()
    let mangaRelatedAnimeCache = ItemCache<Int, [RelatedItem]>()

    let characterCache = ItemCache<Int, Character>()
    let personCache = ItemCache<Int, Person>()

    private var animeListStatusCache: [Int: ObservableBox<MyListStatus?>] = [:]
    private var mangaListStatusCache: [Int: ObservableBox<MyListStatus?>] = [:]

    // API base urls
    private let tenraiBaseApi = "https://api.tenrai.org/v1"
    private let malBaseApi = "https://api.myanimelist.net/v2"
    private let anilistBaseApi = "https://graphql.anilist.co"

    // Fields for MAL API
    private let animeFields = "alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_episodes,start_season,broadcast,source,average_episode_duration,rating,studios,opening_themes,ending_themes,videos,pictures,recommendations{alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_episodes,start_season,broadcast,source,average_episode_duration,rating,studios,opening_themes,ending_themes,videos,pictures,num_list_users,list_status},related_anime{alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_episodes,start_season,broadcast,source,average_episode_duration,rating,studios,opening_themes,ending_themes,videos,pictures,num_list_users,list_status},num_list_users,list_status"
    private let mangaFields = "alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_volumes,num_chapters,authors{first_name,last_name},serialization,pictures,recommendations{alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_volumes,num_chapters,authors{first_name,last_name},serialization,pictures,num_list_users,list_status},related_manga{alternative_titles,start_date,end_date,synopsis,mean,rank,popularity,media_type,status,genres,my_list_status,num_volumes,num_chapters,authors{first_name,last_name},serialization,pictures,num_list_users,list_status},num_list_users,list_status"

    // API token bucket rate limiting
    private let malBucket = TokenBucket(capacity: 2, refillRate: 1)
    private let tenraiBucket = TokenBucket(capacity: 3, refillRate: 1)
    private let anilistBucket = TokenBucket(capacity: 90, refillRate: 1)

    private let clientId = Bundle.main.infoDictionary?["API_CLIENT_ID"] as! String
    private let keychain = Keychain(service: "mal-api")
    private var authSession: ASWebAuthenticationSession?
    private var refreshTokenTask: Task<Void, Error>?

    override init() {
        super.init()

        // Check if user is currently signed in and load username and profile picture
        if keychain["accessToken"] != nil {
            self.isSignedIn = true
            let defaults = UserDefaults.standard
            if let name = defaults.string(forKey: "name") {
                self.user = User(name: name, joinedAt: defaults.string(forKey: "joinedAt"), picture: defaults.string(forKey: "picture"))

                if let data = defaults.data(forKey: "userImage") {
                    let cache = ImageCache()
                    cache.image = data as NSData
                    self.imageCache.setObject(cache, forKey: "userImage" as NSString)
                }
            } else {
                // Token survived a reinstall but UserDefaults didn't, so restore the profile
                Task {
                    try? await getUserProfile()
                }
            }
        }
    }

    // Functions for user list status global cache
    func getAnimeListStatus(_ id: Int) -> ObservableBox<MyListStatus?> {
        if let box = animeListStatusCache[id] {
            return box
        }
        let box = ObservableBox<MyListStatus?>(nil)
        animeListStatusCache[id] = box
        return box
    }

    func getMangaListStatus(_ id: Int) -> ObservableBox<MyListStatus?> {
        if let box = mangaListStatusCache[id] {
            return box
        }
        let box = ObservableBox<MyListStatus?>(nil)
        mangaListStatusCache[id] = box
        return box
    }

    func setAnimeListStatus(_ id: Int, _ status: MyListStatus?) {
        getAnimeListStatus(id).value = status
    }

    func setMangaListStatus(_ id: Int, _ status: MyListStatus?) {
        getMangaListStatus(id).value = status
    }

    private func makeURL(base: String, path: String? = nil, query: [URLQueryItem] = []) throws -> URL {
        guard var components = URLComponents(string: base) else {
            throw NetworkError.invalidURL
        }

        if let path {
            components.path += path
        }
        if !query.isEmpty {
            components.queryItems = query
            // URLComponents leaves "+" as-is, but servers read "+" as a space. Encode it explicitly.
            components.percentEncodedQuery = components.percentEncodedQuery?
                .replacingOccurrences(of: "+", with: "%2B")
        }

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        return url
    }

    // Generic MALApi request
    private func sendMALRequest<T: Decodable & Sendable>(url: URL, method: String, body: Data? = nil, token: String? = nil, _ contentType: String? = nil, _ retries: Int = 3) async throws -> T {
        if retries == 0 {
            signOut()
            throw NetworkError.outOfRetries
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(clientId, forHTTPHeaderField: "X-MAL-CLIENT-ID")
        if let contentType {
            request.setValue(contentType, forHTTPHeaderField: "Content-Type")
        }
        if let body {
            request.httpBody = body
        }

        var hasToken = false
        if let token = keychain["accessToken"] ?? token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            hasToken = true
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        if httpResponse.statusCode == 401 && hasToken {
            try await refreshTokenOnce()
            let result: T = try await sendMALRequest(url: url, method: method, body: body, token: token, contentType, retries - 1)
            return result
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 404 {
                throw NetworkError.notFound
            } else {
                throw NetworkError.badStatusCode(httpResponse.statusCode)
            }
        }

        if data.isEmpty {
            if let empty = APIEmptyResponse() as? T {
                return empty
            }
            throw NetworkError.badData
        }

        do {
            return try await APIDecoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    // Get access token when user is signing in for the first time
    private func getAccessToken(_ code: String, _ codeVerifier: String) async throws -> String {
        let url = #URL("https://myanimelist.net/v1/oauth2/token")
        let parameters: Data = "client_id=\(clientId)&code=\(code)&code_verifier=\(codeVerifier)&grant_type=authorization_code".data(using: .utf8)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = parameters

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            let responseObject = try await APIDecoder.decode(MALAuthenticationResponse.self, from: data)
            self.keychain["accessToken"] = responseObject.accessToken
            self.keychain["refreshToken"] = responseObject.refreshToken
            return responseObject.accessToken
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    // Refresh access token using stored refresh token
    private func refreshToken() async throws {
        guard let token = keychain["refreshToken"] else {
            signOut()
            throw NetworkError.invalidRefreshToken
        }
        let url = #URL("https://myanimelist.net/v1/oauth2/token")
        let parameters: Data = "client_id=\(clientId)&grant_type=refresh_token&refresh_token=\(token)".data(using: .utf8)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = parameters

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard httpResponse.statusCode != 401 else {
            signOut()
            throw NetworkError.invalidRefreshToken
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            let responseObject = try await APIDecoder.decode(MALAuthenticationResponse.self, from: data)
            self.keychain["accessToken"] = responseObject.accessToken
            self.keychain["refreshToken"] = responseObject.refreshToken
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    // Prevent refresh token from getting called concurrently
    private func refreshTokenOnce() async throws {
        if let refreshTokenTask {
            return try await refreshTokenTask.value
        }
        defer {
            refreshTokenTask = nil
        }
        let task = Task {
            try await self.refreshToken()
        }
        refreshTokenTask = task
        try await task.value
    }

    // Sign in function with old completion handler syntax
    private func signInWithCompletion(_ pkce: String, completion: @escaping (Result<String, NetworkError>) -> Void) {
        let session = ASWebAuthenticationSession(url: URL(string: "https://myanimelist.net/v1/oauth2/authorize?response_type=code&client_id=\(clientId)&code_challenge=\(pkce)")!, callbackURLScheme: "hako") { [weak self] callbackURL, error in
            self?.authSession = nil

            if let error {
                if let authError = error as? ASWebAuthenticationSessionError, authError.code == .canceledLogin {
                    completion(.failure(.cancelledLogin))
                } else {
                    completion(.failure(.unknownError(error)))
                }
                return
            }

            guard let callbackURL, let items = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?.queryItems, let code = items.first(where: { $0.name == "code" })?.value else {
                completion(.failure(.badResponse))
                return
            }

            completion(.success(code))
        }

        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        authSession = session

        if !session.start() {
            authSession = nil
            completion(.failure(.badResponse))
        }
    }

    // Sign in user (async wrapper for signInWithCompletion)
    func signIn() async throws {
        let pkce = PKCE.generateCodeVerifier()
        let token = try await withCheckedThrowingContinuation { continuation in
            signInWithCompletion(pkce) { result in
                switch result {
                case .success(let token):
                    continuation.resume(returning: token)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
        let accessToken = try await getAccessToken(token, pkce)
        self.isSignedIn = true
        try? await getUserProfile(accessToken)
    }

    // Sign out user
    func signOut() {
        self.isSignedIn = false
        self.user = nil
        self.keychain["accessToken"] = nil
        self.keychain["refreshToken"] = nil

        UserDefaults.standard.set(nil, forKey: "name")
        UserDefaults.standard.set(nil, forKey: "joinedAt")
        UserDefaults.standard.set(nil, forKey: "picture")
        UserDefaults.standard.set(nil, forKey: "userImage")

        imageCache.removeObject(forKey: "userImage")

        // To reset all views that might have loaded list statuses
        animeListStatusCache.values.forEach { $0.value = nil }
        mangaListStatusCache.values.forEach { $0.value = nil }
    }

    // Generic MALApi GET request
    private func getMALResponse<T: Codable & Sendable>(path: String, query: [URLQueryItem] = [], type: T.Type) async throws -> T {
        let url = try makeURL(base: malBaseApi, path: path, query: query)
        await malBucket.consumeOrWaitAsync()
        let decoded: T = try await sendMALRequest(url: url, method: "GET")
        return decoded
    }

    // Generic TenraiAPI GET request
    private func getTenraiResponse<T: Codable & Sendable>(path: String, query: [URLQueryItem] = [], type: T.Type) async throws -> T {
        let url = try makeURL(base: tenraiBaseApi, path: path, query: query)
        await tenraiBucket.consumeOrWaitAsync()
        let (data, response) = try await URLSession.shared.data(for: URLRequest(url: url))

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 404 {
                throw NetworkError.notFound
            } else {
                throw NetworkError.badStatusCode(httpResponse.statusCode)
            }
        }

        do {
            let decoded = try await APIDecoder.decode(T.self, from: data)
            return decoded
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    func getUserAnimeList(user: String, page: Int, status: StatusEnum, sort: SortEnum) async throws -> [MALListAnime] {
        var query: [URLQueryItem] = [
            .init(name: "fields", value: animeFields),
            .init(name: "nsfw", value: "true"),
            .init(name: "sort", value: sort.toParameter()),
            .init(name: "limit", value: "1000"),
            .init(name: "offset", value: String((page - 1) * 1000))
        ]
        if status != .none {
            query.append(.init(name: "status", value: status.toParameter()))
        }
        let response = try await getMALResponse(path: "/users/\(user)/animelist", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn && user == Constants.user {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getUserMangaList(user: String, page: Int, status: StatusEnum, sort: SortEnum) async throws -> [MALListManga] {
        var query: [URLQueryItem] = [
            .init(name: "fields", value: mangaFields),
            .init(name: "nsfw", value: "true"),
            .init(name: "sort", value: sort.toParameter()),
            .init(name: "limit", value: "1000"),
            .init(name: "offset", value: String((page - 1) * 1000))
        ]
        if status != .none {
            query.append(.init(name: "status", value: status.toParameter()))
        }
        let response = try await getMALResponse(path: "/users/\(user)/mangalist", query: query, type: APIDataResponse<[MALListManga]>.self)
        if isSignedIn && user == Constants.user {
            response.data.forEach { item in
                setMangaListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getUserProfile(_ token: String? = nil) async throws {
        let url = try makeURL(base: malBaseApi, path: "/users/@me")
        let user: User = try await sendMALRequest(url: url, method: "GET", token: token)
        self.user = user
        UserDefaults.standard.set(user.name, forKey: "name")
        UserDefaults.standard.set(user.joinedAt, forKey: "joinedAt")
        UserDefaults.standard.set(user.picture, forKey: "picture")
    }

    // Deprecated until third party api adds user information endpoints
//    func getUserStatistics(user: String?) async throws -> UserStatistics {
//        let response = try await getJikanResponse(urlExtend: "/users/\(user ?? self.user?.name ?? "")/statistics", type: JikanUserStatisticsResponse.self)
//        return response.data
//    }
//    
//    func getUserFavourites(user: String?) async throws -> UserFavourites {
//        let response = try await getJikanResponse(urlExtend: "/users/\(user ?? self.user?.name ?? "")/favorites", type: JikanUserFavouritesResponse.self)
//        return response.data
//    }

    // Temporary for anime statistics
    func getUserAnimeStatistics() async throws -> MALAnimeStatistics {
        let query: [URLQueryItem] = [.init(name: "fields", value: "anime_statistics")]
        let response = try await getMALResponse(path: "/users/@me", query: query, type: MALUserAnimeStatisticsResponse.self)
        return response.animeStatistics
    }

    func editUserAnime(id: Int, listStatus: MyListStatus, _ retries: Int = 3) async throws {
        guard let status = listStatus.status else {
            // Should not reach here
            return
        }

        let url = try makeURL(base: malBaseApi, path: "/anime/\(id)/my_list_status")
        var components = URLComponents()
        components.queryItems = [
            .init(name: "status", value: status.toParameter()),
            .init(name: "score", value: String(listStatus.score)),
            .init(name: "num_watched_episodes", value: String(listStatus.numEpisodesWatched)),
            .init(name: "start_date", value: listStatus.startDate?.toMALString() ?? ""),
            .init(name: "finish_date", value: listStatus.finishDate?.toMALString() ?? ""),
            .init(name: "is_rewatching", value: "\(listStatus.isRewatching)")
        ]
        let body = components.percentEncodedQuery?.data(using: .utf8)
        let updatedListStatus: MyListStatus = try await sendMALRequest(url: url, method: "PATCH", body: body, "application/x-www-form-urlencoded")
        if isSignedIn {
            setAnimeListStatus(id, updatedListStatus)
        }
    }

    func editUserManga(id: Int, listStatus: MyListStatus, _ retries: Int = 3) async throws {
        guard let status = listStatus.status else {
            // Should not reach here
            return
        }

        let url = try makeURL(base: malBaseApi, path: "/manga/\(id)/my_list_status")
        var components = URLComponents()
        components.queryItems = [
            .init(name: "status", value: status.toParameter()),
            .init(name: "score", value: String(listStatus.score)),
            .init(name: "num_volumes_read", value: String(listStatus.numVolumesRead)),
            .init(name: "num_chapters_read", value: String(listStatus.numChaptersRead)),
            .init(name: "start_date", value: listStatus.startDate?.toMALString() ?? ""),
            .init(name: "finish_date", value: listStatus.finishDate?.toMALString() ?? ""),
            .init(name: "is_rereading", value: "\(listStatus.isRereading)")
        ]
        let body = components.percentEncodedQuery?.data(using: .utf8)
        let updatedListStatus: MyListStatus = try await sendMALRequest(url: url, method: "PATCH", body: body, "application/x-www-form-urlencoded")
        if isSignedIn {
            setMangaListStatus(id, updatedListStatus)
        }
    }

    func deleteUserAnime(id: Int) async throws {
        let url = try makeURL(base: malBaseApi, path: "/anime/\(id)/my_list_status")
        let _: APIEmptyResponse = try await sendMALRequest(url: url, method: "DELETE")
        if isSignedIn {
            setAnimeListStatus(id, nil)
        }
    }

    func deleteUserManga(id: Int) async throws {
        let url = try makeURL(base: malBaseApi, path: "/manga/\(id)/my_list_status")
        let _: APIEmptyResponse = try await sendMALRequest(url: url, method: "DELETE")
        if isSignedIn {
            setMangaListStatus(id, nil)
        }
    }

    func getRandomAnime() async throws -> Int {
        let response = try await getTenraiResponse(path: "/random/anime", type: APIDataResponse<ThirdPartyListItem>.self)
        return response.data.malId
    }

    func getRandomManga() async throws -> Int {
        let response = try await getTenraiResponse(path: "/random/manga", type: APIDataResponse<ThirdPartyListItem>.self)
        return response.data.malId
    }

    func getRandomCharacter() async throws -> Int {
        let response = try await getTenraiResponse(path: "/random/characters", type: APIDataResponse<ThirdPartyListItem>.self)
        return response.data.malId
    }

    func getRandomPerson() async throws -> Int {
        let response = try await getTenraiResponse(path: "/random/people", type: APIDataResponse<ThirdPartyListItem>.self)
        return response.data.malId
    }

    func getCompanies(page: Int) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "favorites"),
            .init(name: "sort", value: "desc"),
            .init(name: "limit", value: "50"),
            .init(name: "page", value: String(page))
        ]
        let response = try await getTenraiResponse(path: "/producers", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getMagazines(page: Int) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "name"),
            .init(name: "sort", value: "asc"),
            .init(name: "limit", value: "100"),
            .init(name: "page", value: String(page))
        ]
        let response = try await getTenraiResponse(path: "/magazines", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getCharacters(page: Int) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "favorites"),
            .init(name: "sort", value: "desc"),
            .init(name: "limit", value: "50"),
            .init(name: "page", value: String(page))
        ]
        let response = try await getTenraiResponse(path: "/characters", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getPeople(page: Int) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "favorites"),
            .init(name: "sort", value: "desc"),
            .init(name: "limit", value: "50"),
            .init(name: "page", value: String(page))
        ]
        let response = try await getTenraiResponse(path: "/people", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getInterestStacks(type: TypeEnum, page: Int, search: String, sort: SortEnum) async throws -> [InterestStack] {
        var items: [URLQueryItem] = [
            .init(name: "stack_type", value: type.rawValue.lowercased()),
            .init(name: "page", value: String(page)),
            .init(name: "order_by", value: sort.toParameter()),
            .init(name: "sort", value: sort.toDirection())
        ]
        if !search.isEmpty {
            items.append(.init(name: "q", value: search))
        }
        let response = try await getTenraiResponse(path: "/stacks", query: items, type: APIDataResponse<[InterestStack]>.self)
        return response.data
    }

    func getInterestStack(id: Int) async throws -> InterestStack {
        let response = try await getTenraiResponse(path: "/stacks/\(id)", type: APIDataResponse<InterestStack>.self)
        return response.data
    }

    func getNews() async throws -> [RSSFeedItem]? {
        let rssfeed = try await RSSFeed(urlString: "https://myanimelist.net/rss/news.xml")
        return rssfeed.channel?.items
    }

    func getUserAnimeSuggestionList() async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [.init(name: "fields", value: animeFields)]
        let response = try await getMALResponse(path: "/anime/suggestions", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getAnimeTopAiringList() async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [
            .init(name: "ranking_type", value: "airing"),
            .init(name: "limit", value: "10"),
            .init(name: "fields", value: animeFields)
        ]
        let response = try await getMALResponse(path: "/anime/ranking", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getAnimeTopUpcomingList() async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [
            .init(name: "ranking_type", value: "upcoming"),
            .init(name: "limit", value: "10"),
            .init(name: "fields", value: animeFields)
        ]
        let response = try await getMALResponse(path: "/anime/ranking", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getAnimeNewlyAddedList() async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "mal_id"),
            .init(name: "sort", value: "desc"),
            .init(name: "limit", value: "20"),
            .init(name: "sfw", value: "true")
        ]
        let response = try await getTenraiResponse(path: "/anime", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getMangaNewlyAddedList() async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "order_by", value: "mal_id"),
            .init(name: "sort", value: "desc"),
            .init(name: "limit", value: "20"),
            .init(name: "sfw", value: "true")
        ]
        let response = try await getTenraiResponse(path: "/manga", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getTopAnimeList(rankingType: RankingEnum, page: Int) async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [
            .init(name: "ranking_type", value: rankingType.rawValue),
            .init(name: "limit", value: "500"),
            .init(name: "offset", value: String((page - 1) * 500)),
            .init(name: "fields", value: animeFields),
            .init(name: "nsfw", value: "true")
        ]
        let response = try await getMALResponse(path: "/anime/ranking", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getTopMangaList(rankingType: RankingEnum, page: Int) async throws -> [MALListManga] {
        let query: [URLQueryItem] = [
            .init(name: "ranking_type", value: rankingType.rawValue),
            .init(name: "limit", value: "500"),
            .init(name: "offset", value: String((page - 1) * 500)),
            .init(name: "fields", value: mangaFields),
            .init(name: "nsfw", value: "true")
        ]
        let response = try await getMALResponse(path: "/manga/ranking", query: query, type: APIDataResponse<[MALListManga]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setMangaListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getSeasonAnimeList(season: SeasonEnum, year: Int, page: Int) async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [
            .init(name: "nsfw", value: "true"),
            .init(name: "fields", value: animeFields),
            .init(name: "sort", value: "anime_num_list_users"),
            .init(name: "limit", value: "500"),
            .init(name: "offset", value: String((page - 1) * 500))
        ]
        let response = try await getMALResponse(path: "/anime/season/\(year)/\(season.rawValue)", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func getAnimeScheduleList(page: Int) async throws -> [AiringSchedule] {
        let url = try makeURL(base: anilistBaseApi)
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        let weekStart = Int(start.timeIntervalSince1970) - 1
        let weekEnd = Int((calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(604800)).timeIntervalSince1970)
        let query = """
            query {
                Page(page: \(page)) {
                    airingSchedules(airingAt_greater: \(weekStart), airingAt_lesser: \(weekEnd), sort: TIME) {
                        episode
                        airingAt
                        media {
                            id
                            idMal
                            title {
                                romaji
                                native
                                english
                            }
                            coverImage {
                                large
                            }
                            season
                            seasonYear
                            duration
                            isAdult
                        }
                    }
                }
            }
        """
        let body = ["query": query]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try! JSONSerialization.data(withJSONObject: body)
        await anilistBucket.consumeOrWaitAsync()
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            let decoded = try await APIDecoder.decode(AniListScheduleResponse.self, from: data)
            return decoded.data.Page.airingSchedules
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    func searchAnime(anime: String) async throws -> [MALListAnime] {
        let query: [URLQueryItem] = [
            .init(name: "q", value: anime),
            .init(name: "limit", value: "100"),
            .init(name: "nsfw", value: "true"),
            .init(name: "fields", value: animeFields)
        ]
        let response = try await getMALResponse(path: "/anime", query: query, type: APIDataResponse<[MALListAnime]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setAnimeListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func searchManga(manga: String) async throws -> [MALListManga] {
        let query: [URLQueryItem] = [
            .init(name: "q", value: manga),
            .init(name: "limit", value: "100"),
            .init(name: "nsfw", value: "true"),
            .init(name: "fields", value: mangaFields)
        ]
        let response = try await getMALResponse(path: "/manga", query: query, type: APIDataResponse<[MALListManga]>.self)
        if isSignedIn {
            response.data.forEach { item in
                setMangaListStatus(item.id, item.node.myListStatus)
            }
        }
        return response.data
    }

    func searchCharacters(character: String) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "q", value: character),
            .init(name: "order_by", value: "favorites"),
            .init(name: "sort", value: "desc")
        ]
        let response = try await getTenraiResponse(path: "/characters", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func searchPeople(person: String) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: "q", value: person),
            .init(name: "order_by", value: "favorites"),
            .init(name: "sort", value: "desc")
        ]
        let response = try await getTenraiResponse(path: "/people", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getAnimeList(group: String, id: Int, page: Int, sort: SortEnum) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: group, value: String(id)),
            .init(name: "page", value: String(page)),
            .init(name: "limit", value: "50"),
            .init(name: "order_by", value: sort.toParameter()),
            .init(name: "sort", value: sort.toDirection())
        ]
        let response = try await getTenraiResponse(path: "/anime", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getMangaList(group: String, id: Int, page: Int, sort: SortEnum) async throws -> [ThirdPartyListItem] {
        let query: [URLQueryItem] = [
            .init(name: group, value: String(id)),
            .init(name: "page", value: String(page)),
            .init(name: "limit", value: "50"),
            .init(name: "order_by", value: sort.toParameter()),
            .init(name: "sort", value: sort.toDirection())
        ]
        let response = try await getTenraiResponse(path: "/manga", query: query, type: APIDataResponse<[ThirdPartyListItem]>.self)
        return response.data
    }

    func getAnimeDetails(id: Int) async throws -> Anime {
        let query: [URLQueryItem] = [.init(name: "fields", value: animeFields)]
        let response = try await getMALResponse(path: "/anime/\(id)", query: query, type: Anime.self)
        if isSignedIn {
            setAnimeListStatus(id, response.myListStatus)
        }
        return response
    }

    func getAnimeNextAiringDetails(id: Int) async throws -> NextAiringEpisode? {
        let url = try makeURL(base: anilistBaseApi)
        let query = """
            query {
                Media(idMal: \(id), type: ANIME) {
                    nextAiringEpisode {
                        airingAt
                        timeUntilAiring
                        episode
                    }
                }
            }
        """
        let body = ["query": query]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try! JSONSerialization.data(withJSONObject: body)
        await anilistBucket.consumeOrWaitAsync()
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            let decoded = try await APIDecoder.decode(AniListAiringResponse.self, from: data)
            return decoded.data.Media.nextAiringEpisode
        } catch {
            throw NetworkError.jsonParseFailure
        }
    }

    func getAnimeCharacters(id: Int) async throws -> [ListCharacter] {
        let response = try await getTenraiResponse(path: "/anime/\(id)/characters", type: APIDataResponse<[ListCharacter]>.self)
        return response.data
    }

    func getAnimeRelations(id: Int) async throws -> [Related] {
        let response = try await getTenraiResponse(path: "/anime/\(id)/relations", type: APIDataResponse<[Related]>.self)
        return response.data
    }

    func getAnimeStaff(id: Int) async throws -> [Staff] {
        let response = try await getTenraiResponse(path: "/anime/\(id)/staff", type: APIDataResponse<[Staff]>.self)
        return response.data
    }

    func getAnimeEpisodesList(id: Int, page: Int) async throws -> [Episode] {
        let query: [URLQueryItem] = [.init(name: "page", value: String(page))]
        let response = try await getTenraiResponse(path: "/anime/\(id)/episodes", query: query, type: APIDataResponse<[Episode]>.self)
        return response.data
    }

    func getAnimeReviewsList(id: Int, page: Int, sentiment: SentimentEnum) async throws -> [Review] {
        var query: [URLQueryItem] = [
            .init(name: "preliminary", value: "true"),
            .init(name: "spoilers", value: "true"),
            .init(name: "page", value: String(page))
        ]
        if sentiment != .all {
            query.append(.init(name: "sentiment", value: sentiment.rawValue))
        }
        let response = try await getTenraiResponse(path: "/anime/\(id)/reviews", query: query, type: APIDataResponse<[Review]>.self)
        return response.data
    }

    func getMangaDetails(id: Int) async throws -> Manga {
        let query: [URLQueryItem] = [.init(name: "fields", value: mangaFields)]
        let response = try await getMALResponse(path: "/manga/\(id)", query: query, type: Manga.self)
        if isSignedIn {
            setMangaListStatus(id, response.myListStatus)
        }
        return response
    }

    func getMangaCharacters(id: Int) async throws -> [ListCharacter] {
        let response = try await getTenraiResponse(path: "/manga/\(id)/characters", type: APIDataResponse<[ListCharacter]>.self)
        return response.data
    }

    func getMangaRelations(id: Int) async throws -> [Related] {
        let response = try await getTenraiResponse(path: "/manga/\(id)/relations", type: APIDataResponse<[Related]>.self)
        return response.data
    }

    func getMangaChaptersList(id: Int, page: Int) async throws -> [Chapter] {
        let query: [URLQueryItem] = [.init(name: "page", value: String(page))]
        let response = try await getTenraiResponse(path: "/manga/\(id)/forum", query: query, type: APIDataResponse<[Chapter]>.self)
        return response.data
    }

    func getMangaReviewsList(id: Int, page: Int, sentiment: SentimentEnum) async throws -> [Review] {
        var query: [URLQueryItem] = [
            .init(name: "preliminary", value: "true"),
            .init(name: "spoilers", value: "true"),
            .init(name: "page", value: String(page))
        ]
        if sentiment != .all {
            query.append(.init(name: "sentiment", value: sentiment.rawValue))
        }
        let response = try await getTenraiResponse(path: "/manga/\(id)/reviews", query: query, type: APIDataResponse<[Review]>.self)
        return response.data
    }

    func getCharacterDetails(id: Int) async throws -> Character {
        let response = try await getTenraiResponse(path: "/characters/\(id)/full", type: APIDataResponse<Character>.self)
        return response.data
    }

    func getPersonDetails(id: Int) async throws -> Person {
        let response = try await getTenraiResponse(path: "/people/\(id)/full", type: APIDataResponse<Person>.self)
        return response.data
    }

    // Download image
    private func download(imageUrl: URL) async throws -> Data {
        let (data, response) = try await ImageLoader.session.data(from: imageUrl)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        return data
    }

    // Wrapper function for download
    func downloadImage(id: String, imageUrl: String?, retry: Int = 3, delay: Int = 4) async -> Data? {
        if let cache = imageCache.object(forKey: id as NSString) {
            return cache.image as Data
        }

        guard let imageUrl, let url = URL(string: imageUrl), retry > 0 else {
            return nil
        }

        do {
            imageUrlMap[id] = imageUrl
            let data = try await download(imageUrl: url)
            let cache = ImageCache()
            cache.image = data as NSData
            self.imageCache.setObject(cache, forKey: id as NSString)
            return data
        } catch {
            try? await Task.sleep(for: .seconds(delay))
            return await downloadImage(id: id, imageUrl: imageUrl, retry: retry - 1, delay: delay * 2)
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return ASPresentationAnchor()
    }
}
