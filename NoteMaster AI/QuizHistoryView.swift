
import SwiftUI
import SwiftData

struct QuizHistoryView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    // 최근 완료한 퀴즈부터 불러오기
    @Query(
        sort: \QuizHistoryData.completedAt,
        order: .reverse
    )
    private var histories: [QuizHistoryData]

    // MARK: - 삭제 상태

    @State private var historyToDelete: QuizHistoryData?

    @State private var showDeleteAlert = false

    @State private var showErrorAlert = false

    @State private var errorMessage = ""

    // MARK: - 통계 계산

    private var totalAttempts: Int {
        histories.count
    }

    private var averageScore: Int {

        guard !histories.isEmpty else {
            return 0
        }

        let total = histories.reduce(0) {
            $0 + $1.score
        }

        return Int(
            Double(total) / Double(histories.count)
        )
    }

    private var highestScore: Int {
        histories.map(\.score).max() ?? 0
    }

    // MARK: - 화면

    var body: some View {

        List {

            // MARK: - 상단 소개

            Section {

                VStack(spacing: 14) {

                    Image(systemName: "chart.bar.doc.horizontal")
                        .font(.system(size: 48))
                        .foregroundStyle(.indigo)

                    Text("나의 퀴즈 학습 기록")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(
                        "지금까지 응시한 AI 퀴즈의\n학습 결과를 확인할 수 있습니다."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 22)
                )
                .listRowInsets(
                    EdgeInsets(
                        top: 8,
                        leading: 16,
                        bottom: 8,
                        trailing: 16
                    )
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            // MARK: - 학습 통계

            Section("학습 통계") {

                HStack(spacing: 10) {

                    statisticCard(
                        title: "총 응시",
                        value: "\(totalAttempts)회",
                        icon: "doc.text.fill",
                        color: .indigo
                    )

                    statisticCard(
                        title: "평균 점수",
                        value: "\(averageScore)점",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .orange
                    )

                    statisticCard(
                        title: "최고 점수",
                        value: "\(highestScore)점",
                        icon: "trophy.fill",
                        color: .green
                    )
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            // MARK: - 최근 학습 기록

            Section {

                if histories.isEmpty {

                    emptyHistoryView
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                } else {

                    ForEach(histories) { history in

                        // MARK: - 상세 화면 이동

                        NavigationLink {

                            QuizHistoryDetailView(
                                history: history
                            )

                        } label: {

                            historyRow(history)
                        }

                        // MARK: - 왼쪽으로 밀어서 삭제

                        .swipeActions(
                            edge: .trailing,
                            allowsFullSwipe: false
                        ) {

                            Button(role: .destructive) {

                                historyToDelete = history

                                showDeleteAlert = true

                            } label: {

                                Label(
                                    "삭제",
                                    systemImage: "trash"
                                )
                            }
                        }
                    }
                }

            } header: {

                HStack {

                    Text("최근 학습 기록")

                    Spacer()

                    Text("\(histories.count)개")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("퀴즈 학습 기록")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 삭제 확인창

        .alert(
            "퀴즈 기록 삭제",
            isPresented: $showDeleteAlert
        ) {

            Button("취소", role: .cancel) {

                historyToDelete = nil
            }

            Button("삭제", role: .destructive) {

                deleteHistory()
            }

        } message: {

            Text(
                "'\(historyToDelete?.title ?? "")' 퀴즈 기록을 삭제하시겠습니까? 삭제한 기록은 복구할 수 없습니다."
            )
        }

        // MARK: - 오류 안내창

        .alert(
            "오류가 발생했습니다",
            isPresented: $showErrorAlert
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 통계 카드

    private func statisticCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 6)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - 기록이 없을 때

    private var emptyHistoryView: some View {

        VStack(spacing: 16) {

            Image(systemName: "tray")
                .font(.system(size: 44))
                .foregroundStyle(.gray)

            Text("아직 퀴즈 기록이 없습니다.")
                .font(.headline)

            Text(
                "AI 퀴즈를 완료하면\n학습 기록이 이곳에 저장됩니다."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }

    // MARK: - 퀴즈 기록 행

    private func historyRow(
        _ history: QuizHistoryData
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: "doc.text.fill")
                .font(.title2)
                .foregroundStyle(.indigo)
                .frame(width: 44, height: 44)
                .background(
                    Color.indigo.opacity(0.1)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

            VStack(
                alignment: .leading,
                spacing: 7
            ) {

                Text(history.title)
                    .font(.headline)
                    .lineLimit(2)

                HStack(spacing: 8) {

                    Text(
                        difficultyTitle(history.difficulty)
                    )

                    Text("·")

                    Text(
                        history.completedAt,
                        format: .dateTime
                            .year()
                            .month()
                            .day()
                    )
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(
                    "\(history.totalCount)문제 · \(history.correctCount)개 정답"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Text("\(history.score)점")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(
                    scoreColor(history.score)
                )
        }
        .padding(.vertical, 8)
    }

    // MARK: - 난이도 표시

    private func difficultyTitle(
        _ difficulty: String
    ) -> String {

        switch difficulty {

        case "easy":
            return "쉬움"

        case "normal":
            return "보통"

        case "hard":
            return "어려움"

        default:
            return "알 수 없음"
        }
    }

    // MARK: - 점수 색상

    private func scoreColor(
        _ score: Int
    ) -> Color {

        if score >= 80 {
            return .green
        } else if score >= 60 {
            return .orange
        } else {
            return .red
        }
    }

    // MARK: - 퀴즈 기록 삭제

    private func deleteHistory() {

        guard let history = historyToDelete else {
            return
        }

        modelContext.delete(history)

        do {

            try modelContext.save()

            print("===== 퀴즈 학습 기록 삭제 성공 =====")
            print("삭제된 퀴즈: \(history.title)")

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription

            showErrorAlert = true

            print("===== 퀴즈 기록 삭제 실패 =====")
            print(error.localizedDescription)
        }

        historyToDelete = nil
    }
}

