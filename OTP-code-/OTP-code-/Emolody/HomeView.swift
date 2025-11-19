import SwiftUI

struct HomeView: View {
    @ObservedObject var user: UserStore
    var musicManager: EmolodyMusicManager?
    var startMoodDetection: () -> Void
    var openPlaylist: (String) -> Void

    var body: some View {
        ZStack {
            AppScreenBackground()

            VStack(spacing: 20) {
                // Greeting - SHOWS REAL APPLE USER NAME IF CONNECTED
                VStack(alignment: .leading, spacing: 5) {
                    Text("Hello\(getUserName())!")
                        .font(.title).bold()
                        .foregroundStyle(Brand.textPrimary)
                    Text("How are you feeling today?")
                        .font(.subheadline)
                        .foregroundStyle(Brand.textSecondary)
                    
                    // Show Apple connection status
                    if let musicManager = musicManager, musicManager.isAuthorized {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                            Text("Connected to Apple Music")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 40)

                Spacer()

                // Mood Detection Button
                Button(action: startMoodDetection) {
                    Text("Start\nMood Detection")
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(50)
                        .background(Circle().fill(Brand.primary))
                        .shadow(radius: 10)
                }

                Spacer()

                // Last Detected Mood
                if !user.lastMood.isEmpty {
                    HStack {
                        Text("😊 \(user.lastMood)\nLast detected recently")
                            .font(.subheadline)
                            .foregroundColor(.black)
                        Spacer()
                        Button("View Playlist") {
                            openPlaylist(user.lastMood)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.yellow, Color.orange]),
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                    )
                    .padding(.horizontal)
                }

                // Apple Music Stats (NEW)
                if let musicManager = musicManager, musicManager.isAuthorized {
                    VStack(spacing: 10) {
                        Text("Your Apple Music")
                            .font(.headline)
                            .foregroundStyle(Brand.textPrimary)
                        
                        HStack {
                            VStack {
                                Text("\(musicManager.userPlaylists.count)")
                                    .font(.title2)
                                    .bold()
                                    .foregroundColor(.red)
                                Text("Playlists")
                                    .font(.caption)
                                    .foregroundColor(Brand.textSecondary)
                            }
                            Spacer()
                            VStack {
                                Image(systemName: "applelogo")
                                    .font(.title2)
                                    .foregroundColor(.red)
                                Text("Connected")
                                    .font(.caption)
                                    .foregroundColor(Brand.textSecondary)
                            }
                            Spacer()
                            VStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.green)
                                Text("Active")
                                    .font(.caption)
                                    .foregroundColor(Brand.textSecondary)
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }

                // Suggested (بناءً على التفضيلات لاحقًا)
                VStack(spacing: 15) {
                    SuggestedRow(title: "Happy Vibes", type: "Playlist") {
                        openPlaylist("Happy")
                    }
                    SuggestedRow(title: "Motivational Podcasts", type: "Podcast") {
                        // open podcasts tab
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
        }
    }
    
    // Helper to get user name - NOW USES REAL APPLE NAME
    private func getUserName() -> String {
        if let musicManager = musicManager, musicManager.isAuthorized && !musicManager.appleUserName.isEmpty {
            return ", \(musicManager.appleUserName)"
        } else if !user.name.isEmpty {
            return ", \(user.name)"
        } else {
            return ""
        }
    }
}

struct SuggestedRow: View {
    let title: String
    let type: String
    var onOpen: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title).font(.headline).foregroundStyle(Brand.textPrimary)
                Text(type).font(.caption).foregroundStyle(Brand.textSecondary)
            }
            Spacer()

            Button("Open", action: onOpen)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color(UIColor.systemGray5))
                .cornerRadius(20)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
