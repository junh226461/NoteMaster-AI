import SwiftUI

struct Subject: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let noteCount: Int
    let progress: Double
}

struct ContentView: View {

    @State private var selectedTab = 0

    @State private var subjects = [
        Subject(
            name: "모바일 프로그래밍",
            icon: "iphone",
            noteCount: 12,
            progress: 0.78
        ),
        Subject(
            name: "운영체제",
            icon: "desktopcomputer",
            noteCount: 8,
            progress: 0.62
        ),
        Subject(
            name: "정보보안",
            icon: "lock.shield",
            noteCount: 5,
            progress: 0.35
        )
    ]

    var body: some View {

        TabView(selection: $selectedTab) {

            homeView
                .tabItem {
                    Label("홈", systemImage: "house")
                }
                .tag(0)

            Text("학습 자료")
                .tabItem {
                    Label("학습", systemImage: "book")
                }
                .tag(1)

            Text("오답노트")
                .tabItem {
                    Label("오답노트", systemImage: "checkmark.square")
                }
                .tag(2)

            Text("설정")
                .tabItem {
                    Label("설정", systemImage: "gearshape")
                }
                .tag(3)
        }
        .tint(.purple)
    }

    private var homeView: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    // 앱 제목
                    HStack {
                        VStack(alignment: .leading) {
                            Text("NoteMaster AI")
                                .font(.largeTitle)
                                .bold()

                            Text("AI와 함께 스마트하게 공부하세요")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "bell")
                            .font(.title2)
                    }

                    // AI 안내 카드
                    HStack(spacing: 14) {

                        Image(systemName: "sparkles")
                            .font(.largeTitle)
                            .foregroundStyle(.purple)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("AI 학습을 시작해 보세요!")
                                .font(.headline)

                            Text("필기를 분석하고 시험 문제를 만들어 드려요.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding()
                    .background(Color.purple.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // 과목 폴더
                    HStack {
                        Text("내 과목 폴더")
                            .font(.title2)
                            .bold()

                        Spacer()

                        Button {
                            // 추후 과목 추가 기능 연결
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                    }

                    ForEach(subjects) { subject in

                        VStack(alignment: .leading, spacing: 12) {

                            HStack(spacing: 14) {

                                Image(systemName: subject.icon)
                                    .font(.title2)
                                    .foregroundStyle(.purple)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        Color.purple.opacity(0.10)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 5) {

                                    Text(subject.name)
                                        .font(.headline)

                                    Text("\(subject.noteCount)개 노트")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }

                            ProgressView(value: subject.progress)
                                .tint(.purple)

                            Text("학습 완료 \(Int(subject.progress * 100))%")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // 최근 활동
                    Text("최근 활동")
                        .font(.title2)
                        .bold()

                    HStack {
                        Image(systemName: "doc.text")
                            .font(.title2)
                            .foregroundStyle(.blue)

                        VStack(alignment: .leading) {
                            Text("운영체제 5주차 필기")
                                .font(.headline)

                            Text("AI 요약 완료")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("완료")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    ContentView()
}
