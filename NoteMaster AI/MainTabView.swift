
import SwiftUI

struct MainTabView: View {

    // 현재 선택된 탭
    @State private var selectedTab = 0

    var body: some View {

        TabView(selection: $selectedTab) {

            // MARK: - 홈 화면

            NavigationStack {

                HomeView(
                    selectedTab: $selectedTab
                )
            }
            .tabItem {

                Label(
                    "홈",
                    systemImage: "house.fill"
                )
            }
            .tag(0)

            // MARK: - 필기 스캔 화면

            PhotoScanView()
                .tabItem {

                    Label(
                        "필기 스캔",
                        systemImage: "doc.viewfinder"
                    )
                }
                .tag(1)

            // MARK: - 학습 자료 보관함

            NavigationStack {

                StudyLibraryView()
            }
            .tabItem {

                Label(
                    "학습 자료",
                    systemImage: "books.vertical.fill"
                )
            }
            .tag(2)

            // MARK: - 설정 화면

            NavigationStack {

                SettingsView()
            }
            .tabItem {

                Label(
                    "설정",
                    systemImage: "gearshape.fill"
                )
            }
            .tag(3)
        }
        .tint(.indigo)
    }
}

