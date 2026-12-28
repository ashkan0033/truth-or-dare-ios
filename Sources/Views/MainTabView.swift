import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .game

    enum Tab: Hashable {
        case game
        case players
        case scores
        case customCards
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            GameView()
                .tabItem {
                    Label("بازی", systemImage: "gamecontroller.fill")
                }
                .tag(Tab.game)

            SetupView(onStartGame: {
                selectedTab = .game
            })
            .tabItem {
                Label("بازیکنان", systemImage: "person.3.fill")
            }
            .tag(Tab.players)

            ScoreboardView()
                .tabItem {
                    Label("امتیازها", systemImage: "trophy.fill")
                }
                .tag(Tab.scores)

            CustomCardsView()
                .tabItem {
                    Label("کارت‌های من", systemImage: "square.stack.3d.up.fill")
                }
                .tag(Tab.customCards)
        }
        .tint(Color(red: 0.96, green: 0.30, blue: 0.44))
    }
}
