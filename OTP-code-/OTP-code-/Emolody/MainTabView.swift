import SwiftUI

struct MainTabView: View {
    @ObservedObject var user: UserStore
    @ObservedObject var musicManager: EmolodyMusicManager

    var openPlaylist: (String) -> Void
    var startMoodDetection: () -> Void
    var openPreferences: () -> Void
    var logout: () -> Void

    var body: some View {
        TabView {
            HomeView(
                user: user,
                musicManager: musicManager,
                startMoodDetection: startMoodDetection,
                openPlaylist: openPlaylist
            )
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }

            PlaylistIndexView(openPlaylist: openPlaylist)
                .tabItem {
                    Image(systemName: "music.note.list")
                    Text("Playlists")
                }

            PodcastsView()
                .tabItem {
                    Image(systemName: "mic.fill")
                    Text("Podcasts")
                }

            ProfileView(
                user: user,
                musicManager: musicManager,
                openPreferences: openPreferences,
                onLogout: logout
            )
            .tabItem {
                Image(systemName: "person.fill")
                Text("Profile")
            }
        }
    }
}
