import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var audio = AudioPlayer()
    @State private var showImporter = false

    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 25) {
                    HStack {
                        Text("Слушать")
                            .font(.largeTitle.bold())
                        Spacer()

                        Button {
                            showImporter = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                        }
                    }

                    if let track = audio.currentTrack {
                        VStack(spacing: 15) {
                            Image(systemName: "music.note")
                                .font(.system(size: 75))
                                .frame(maxWidth: .infinity)
                                .frame(height: 230)
                                .background(
                                    LinearGradient(
                                        colors: [.purple, .black],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 20))

                            Text(track.title)
                                .font(.title2.bold())

                            Slider(
                                value: Binding(
                                    get: { audio.currentTime },
                                    set: { audio.seek(to: $0) }
                                ),
                                in: 0...max(audio.duration, 1)
                            )

                            HStack {
                                Button(action: audio.previous) {
                                    Image(systemName: "backward.fill")
                                }

                                Button(action: audio.togglePlayback) {
                                    Image(systemName: audio.isPlaying
                                          ? "pause.fill" : "play.fill")
                                        .font(.largeTitle)
                                }

                                Button(action: audio.next) {
                                    Image(systemName: "forward.fill")
                                }
                            }
                            .font(.title)
                            .padding()
                        }
                    } else {
                        ContentUnavailableView(
                            "Ваша музыка",
                            systemImage: "music.note",
                            description: Text("Добавьте свои аудиофайлы")
                        )

                        Button("Импортировать музыку") {
                            showImporter = true
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Spacer()
                }
                .padding()
                .navigationBarHidden(true)
                .fileImporter(
                    isPresented: $showImporter,
                    allowedContentTypes: [.audio],
                    allowsMultipleSelection: true
                ) { result in
                    if case .success(let urls) = result {
                        for url in urls {
                            let access = url.startAccessingSecurityScopedResource()
                            audio.addTrack(url: url)
                            if access {
                                url.stopAccessingSecurityScopedResource()
                            }
                        }
                    }
                }
            }
            .tabItem {
                Label("Слушать", systemImage: "play.circle")
            }

            NavigationStack {
                List {
                    ForEach(Array(audio.tracks.enumerated()), id: \.element.id) { index, track in
                        Button {
                            audio.play(index: index)
                        } label: {
                            HStack {
                                Image(systemName: "music.note")
                                Text(track.title)
                                Spacer()
                                if audio.currentIndex == index {
                                    Image(systemName: "waveform")
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Медиатека")
            }
            .tabItem {
                Label("Медиатека", systemImage: "square.stack")
            }
        }
        .tint(.pink)
    }
}
