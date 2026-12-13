//
//  ProfileView.swift
//  Hako
//
//  Created by Gao Tianrun on 20/11/24.
//  User statistics and favourites deprecated until api adds back user endpoints
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: SettingsManager
    @ObservedObject private var networker = NetworkManager.shared
    @StateObject private var controller = UserProfileViewController()
    @State private var hideTitle = true
    @State private var isRefresh = false
    @State private var isSigningOut = false

    // Temporary setup to load MAL anime statistics
    var body: some View {
        ZStack {
            ScrollView {
                VStack {
                    ScrollViewSection {
                        HStack {
                            ProfileImage(imageUrl: networker.user?.picture, username: networker.user?.name, allowExpand: true)
                                .id(networker.user?.picture)
                            VStack {
                                Text("Hello, \(networker.user?.name ?? "")")
                                    .frame(maxWidth: .infinity)
                                    .font(.title3)
                                    .bold()
                                    .onScrollVisibilityChange({ hideTitle = $0 })
                                Button("Sign Out") {
                                    isSigningOut = true
                                }
                                .tint(.red)
                                .confirmationDialog("Are you sure?", isPresented: $isSigningOut) {
                                    Button("Confirm", role: .destructive) {
                                        Task {
                                            networker.signOut()
                                            dismiss()
                                        }
                                    }
                                } message: {
                                    Text("This will sign you out of your account")
                                }
                                .prominentButtonStyle()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }
                    UserStatisticsInformation(malAnimeStatistics: controller.animeStatistics, loadingState: controller.loadingState)
                    ScrollViewSection {
                        ScrollViewLink(text: "Import list", url: "https://myanimelist.net/import.php")
                            .foregroundStyle(settings.getAccentColor())
                        ScrollViewLink(text: "Account settings", url: "https://myanimelist.net/editprofile.php?go=myoptions")
                            .foregroundStyle(settings.getAccentColor())
                        ScrollViewLink(text: "Delete account", url: "https://myanimelist.net/account_deletion")
                            .foregroundStyle(.red)
                    }
                    HStack {
                        Text("This will bring you to the MyAnimeList website")
                            .foregroundStyle(.secondary)
                            .font(.footnote)
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 10)
                    if let dateString = networker.user?.joinedAt, let date = ISO8601DateFormatter().date(from: dateString) {
                        HStack {
                            Text("Joined MyAnimeList on \(date.toString())")
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                            Spacer()
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 5)
                        .padding(.bottom, 10)
                    }
                }
                .padding(.vertical, 10)
            }
            .refreshable {
                isRefresh = true
            }
            .task(id: isRefresh) {
                if controller.animeStatistics == nil || isRefresh {
                    await controller.refresh()
                    isRefresh = false
                }
            }
            .scrollContentBackground(.hidden)
            .background {
                ImageFrame(id: "userImage", imageUrl: networker.user?.picture ?? "https://myanimelist.net/images/kaomoji_mal_white.png", imageSize: .background)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(networker.user?.name ?? "")
            .toolbar {
                if hideTitle {
                    ToolbarItem(placement: .title) {
                        Text("").hidden()
                    }
                }
                if controller.loadingState == .error {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                await controller.refresh()
                            }
                        } label: {
                            Image(systemName: "exclamationmark.triangle")
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: URL(string: "https://myanimelist.net/profile/\(networker.user?.name ?? "")")!) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }
}
