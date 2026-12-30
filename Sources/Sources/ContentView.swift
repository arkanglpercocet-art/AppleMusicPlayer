import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {

            NavigationStack {
                VStack(alignment: .leading, spacing: 25) {

                    Text("Слушайте музыку")
                        .font(.largeTitle.bold())

                    Text("Недавно добавленные")
                        .font(.title2.bold())

                    RoundedRectangle(cornerRadius: 25)
                        .fill(
                            LinearGradient(
                                colors: [.purple, .black],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 220)
                        .overlay {
                            VStack {
                                Image(systemName: "music.note")
                                    .font(.system(size: 65))
                                Text("Your Music")
                                    .font(.title.bold())
                            }
                        }

                    Spacer()
                }
                .padding()
                .navigationTitle("Слушать")
            }
            .tabItem {
                Label("Слушать", systemImage: "play.circle")
            }
            .tag(0)

            NavigationStack {
                VStack {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 55))

                    Text("Ваша медиатека")
                        .font(.title.bold())

                    Text("Здесь появится ваша музыка")
                        .foregroundStyle(.secondary)
                }
                .navigationTitle("Медиатека")
            }
            .tabItem {
                Label("Медиатека", systemImage: "square.stack")
            }
            .tag(1)

            NavigationStack {
                VStack {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))

                    Text("Поиск музыки")
                        .font(.title.bold())
                }
                .navigationTitle("Поиск")
            }
            .tabItem {
                Label("Поиск", systemImage: "magnifyingglass")
            }
            .tag(2)
        }
        .tint(.pink)
    }
}
