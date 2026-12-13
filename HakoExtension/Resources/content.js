var isAutomatic = false

function convertURL() {
    const url = window.location.href
    const path = window.location.pathname
    const urlParams = new URLSearchParams(window.location.search)
    const base = isAutomatic ? "https://hako-3e13b.web.app/" : "hako://"
    
    if (path.startsWith("/topanime.php")) {
        let newURL = `${base}top?type=anime`
        if (urlParams.has("type")) {
            newURL += `&ranking=${urlParams.get("type")}`
        }
        window.location.replace(newURL)
    } else if (path.startsWith("/topmanga.php")) {
        let newURL = `${base}top?type=manga`
        if (urlParams.has("type")) {
            newURL += `&ranking=${urlParams.get("type")}`
        }
        window.location.replace(newURL)
    } else if (path.startsWith("/anime/season")) {
        let newURL = `${base}seasons`
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 4) {
            newURL += `?year=${pathArray[2]}&season=${pathArray[3]}`
        }
        window.location.replace(newURL)
    } else if (path.startsWith("/search/all") && urlParams.has("q")) {
        window.location.replace(`${base}explore?query=${encodeURIComponent(urlParams.get("q"))}`)
    } else if (path.startsWith("/anime.php")) {
        if (urlParams.has("q")) {
            window.location.replace(`${base}explore?query=${encodeURIComponent(urlParams.get("q"))}&type=anime`)
        } else {
            window.location.replace(`${base}explore?type=anime`)
        }
    } else if (path.startsWith("/manga.php")) {
        if (urlParams.has("q")) {
            window.location.replace(`${base}explore?query=${encodeURIComponent(urlParams.get("q"))}&type=manga`)
        } else {
            window.location.replace(`${base}explore?type=manga`)
        }
    } else if (path.startsWith("/character.php")) {
        if (urlParams.has("q")) {
            window.location.replace(`${base}explore?query=${encodeURIComponent(urlParams.get("q"))}&type=character`)
        } else {
            window.location.replace(`${base}explore?type=characters`)
        }
    } else if (path.startsWith("/people.php")) {
        if (urlParams.has("q")) {
            window.location.replace(`${base}explore?query=${encodeURIComponent(urlParams.get("q"))}&type=person`)
        } else {
            window.location.replace(`${base}explore?type=people`)
        }
    } else if (path.startsWith("/news")) {
        window.location.replace(`${base}news`)
    } else if (path.startsWith("/anime/genre")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 3) {
            window.location.replace(`${base}genre?type=anime&id=${pathArray[2]}`)
        }
    } else if (path.startsWith("/manga/genre")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 3) {
            window.location.replace(`${base}genre?type=manga&id=${pathArray[2]}`)
        }
    } else if (path.startsWith("/anime/producer")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 3) {
            const name = encodeURIComponent(document.title.split(" - ")[0])
            window.location.replace(`${base}producer?id=${pathArray[2]}&name=${name}`)
        } else {
            window.location.replace(`${base}explore?type=companies`)
        }
    } else if (path.startsWith("/company")) {
        window.location.replace(`${base}explore?type=companies`)
    } else if (path.startsWith("/manga/magazine")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 3) {
            const name = encodeURIComponent(document.title.split(" - ")[0])
            window.location.replace(`${base}magazine?id=${pathArray[2]}&name=${name}`)
        } else {
            window.location.replace(`${base}explore?type=magazines`)
        }
    } else if (path.startsWith("/animelist")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            let newURL = `${base}mylist?type=anime&user=${pathArray[1]}`
            if (urlParams.has("status")) {
                switch(urlParams.get("status")) {
                    case "1":
                        newURL += "&status=watching"
                        break
                    case "2":
                        newURL += "&status=completed"
                        break
                    case "3":
                        newURL += "&status=onHold"
                        break
                    case "4":
                        newURL += "&status=dropped"
                        break
                    case "6":
                        newURL += "&status=planToWatch"
                        break
                }
            }
            if (urlParams.has("order")) {
                switch(urlParams.get("order")) {
                    case "-4":
                        newURL += "&sort=listScore"
                        break
                    case "-5":
                        newURL += "&sort=listUpdatedAt"
                        break
                    case "1":
                        newURL += "&sort=animeTitle"
                        break
                    case "-14":
                        newURL += "&sort=animeStartDate"
                        break
                }
            }
            window.location.replace(newURL)
        }
    } else if (path.startsWith("/mangalist")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            let newURL = `${base}mylist?type=manga&user=${pathArray[1]}`
            if (urlParams.has("status")) {
                switch(urlParams.get("status")) {
                    case "1":
                        newURL += "&status=reading"
                        break
                    case "2":
                        newURL += "&status=completed"
                        break
                    case "3":
                        newURL += "&status=onHold"
                        break
                    case "4":
                        newURL += "&status=dropped"
                        break
                    case "6":
                        newURL += "&status=planToRead"
                        break
                }
            }
            if (urlParams.has("order")) {
                switch(urlParams.get("order")) {
                    case "-4":
                        newURL += "&sort=listScore"
                        break
                    case "-5":
                        newURL += "&sort=listUpdatedAt"
                        break
                    case "1":
                        newURL += "&sort=mangaTitle"
                        break
                    case "-12":
                        newURL += "&sort=mangaStartDate"
                        break
                }
            }
            window.location.replace(newURL)
        }
    } else if (path.startsWith("/anime")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}anime?id=${pathArray[1]}`)
        }
    } else if (path.startsWith("/manga")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}manga?id=${pathArray[1]}`)
        }
    } else if (path.startsWith("/character")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}character?id=${pathArray[1]}`)
        }
    } else if (path.startsWith("/people")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}person?id=${pathArray[1]}`)
        }
    } else if (path.startsWith("/stacks/search")) {
        window.location.replace(`${base}stacks`)
    } else if (path.startsWith("/stacks")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}stack?id=${pathArray[1]}`)
        } else {
            window.location.replace(`${base}stacks`)
        }
    } else if (path.startsWith("/profile")) {
        const pathArray = path.slice(1).split("/")
        if (pathArray.length >= 2) {
            window.location.replace(`${base}profile?user=${pathArray[1]}`)
        }
    }
}

browser.storage.local.get((item) => {
    var automaticObj = item.automaticObj;

    if (automaticObj == undefined) {
        isAutomatic = true;
    } else {
        isAutomatic = automaticObj.isAutomatic;
    }
    
    convertURL()
})
