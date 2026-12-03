
import SwiftUI
import SwiftData

// MARK: - 오답노트 필터

private enum WrongAnswerFilter: String, CaseIterable {

    case all = "전체"
    case needReview = "복습 필요"
    case reviewed = "복습 완료"
}

// MARK: - AI 오답노트 목록 화면

struct WrongAnswerListView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \WrongAnswerData.createdAt,
        order: .reverse
    )
    private var wrongAnswers: [WrongAnswerData]

    // MARK: - 화면 상태

    @State private var selectedFilter: WrongAnswerFilter = .all

    @State private var wrongAnswerToDelete: WrongAnswerData?

    @State private var showDeleteAlert = false

    @State private var showErrorAlert = false

    @State private var errorMessage = ""

    // MARK: - 오답 통계

    private var totalCount: Int {
        wrongAnswers.count
    }

    private var reviewedCount: Int {
        wrongAnswers.filter {
            $0.isReviewed
        }.count
    }

    private var needReviewCount: Int {
        wrongAnswers.filter {
            !$0.isReviewed
        }.count
    }

    // MARK: - 집중 퀴즈에 사용할 오답

    private var focusQuizQuestions: [WrongAnswerData] {

        wrongAnswers.filter {
            !$0.isReviewed
        }
    }

    // MARK: - 필터 결과

    private var filteredWrongAnswers: [WrongAnswerData] {

        switch selectedFilter {

        case .all:
            return wrongAnswers

        case .needReview:
            return wrongAnswers.filter {
                !$0.isReviewed
            }

        case .reviewed:
            return wrongAnswers.filter {
                $0.isReviewed
            }
        }
    }

    // MARK: - 화면 구성

    var body: some View {

        List {

            // MARK: - 상단 소개 카드

            Section {

                VStack(spacing: 14) {

                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 46))
                        .foregroundStyle(.indigo)

                    Text("나의 AI 오답노트")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(
                        "틀린 문제를 다시 확인하고\n부족한 개념을 복습하세요."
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

            // MARK: - 오답 통계

            Section("오답 학습 통계") {

                HStack(spacing: 10) {

                    statisticCard(
                        title: "누적 오답",
                        value: "\(totalCount)개",
                        icon: "doc.text.fill",
                        color: .indigo
                    )

                    statisticCard(
                        title: "복습 완료",
                        value: "\(reviewedCount)개",
                        icon: "checkmark.circle.fill",
                        color: .green
                    )

                    statisticCard(
                        title: "복습 필요",
                        value: "\(needReviewCount)개",
                        icon: "clock.fill",
                        color: .orange
                    )
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            // MARK: - 오답 집중 퀴즈

            Section("오답 집중 학습") {

                VStack(
                    alignment: .leading,
                    spacing: 16
                ) {

                    HStack(spacing: 12) {

                        Image(
                            systemName: "brain.head.profile"
                        )
                        .font(.title2)
                        .foregroundStyle(.indigo)

                        VStack(
                            alignment: .leading,
                            spacing: 5
                        ) {

                            Text("오답 집중 퀴즈")
                                .font(.headline)

                            Text("복습이 필요한 문제를 연속으로 풀어보세요.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Divider()

                    HStack {

                        Label(
                            "복습할 문제",
                            systemImage: "list.number"
                        )
                        .font(.subheadline)

                        Spacer()

                        Text("\(needReviewCount)개")
                            .font(.headline)
                            .foregroundStyle(.indigo)
                    }

                    Text(
                        "정답을 맞힌 문제는 복습 완료로 저장되고, 틀린 문제는 복습 필요 상태로 유지됩니다."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    // MARK: - 집중 퀴즈 시작 버튼

                    if focusQuizQuestions.isEmpty {

                        Label(
                            "현재 복습이 필요한 문제가 없습니다.",
                            systemImage: "checkmark.seal.fill"
                        )
                        .font(.subheadline)
                        .foregroundStyle(.green)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(
                            Color.green.opacity(0.08)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                    } else {

                        NavigationLink {

                            WrongAnswerFocusQuizView(
                                wrongAnswers: focusQuizQuestions
                            )

                        } label: {

                            Label(
                                "오답 집중 퀴즈 시작",
                                systemImage: "play.circle.fill"
                            )
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .foregroundStyle(.white)
                            .background(Color.indigo)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 10)
            }

            // MARK: - 복습 상태 필터

            Section {

                Picker(
                    "복습 상태",
                    selection: $selectedFilter
                ) {

                    ForEach(
                        WrongAnswerFilter.allCases,
                        id: \.self
                    ) { filter in

                        Text(filter.rawValue)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, 6)
            }

            // MARK: - 오답 목록

            Section {

                if filteredWrongAnswers.isEmpty {

                    emptyView
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                } else {

                    ForEach(filteredWrongAnswers) { wrongAnswer in

                        // MARK: - 오답 상세 화면 연결

                        NavigationLink {

                            WrongAnswerDetailView(
                                wrongAnswer: wrongAnswer
                            )

                        } label: {

                            wrongAnswerRow(wrongAnswer)
                        }

                        // MARK: - 왼쪽으로 밀어 삭제

                        .swipeActions(
                            edge: .trailing,
                            allowsFullSwipe: false
                        ) {

                            Button(role: .destructive) {

                                wrongAnswerToDelete = wrongAnswer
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

                    Text("틀린 문제 목록")

                    Spacer()

                    Text("\(filteredWrongAnswers.count)개")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("AI 오답노트")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 삭제 확인창

        .alert(
            "오답 기록 삭제",
            isPresented: $showDeleteAlert
        ) {

            Button("취소", role: .cancel) {
                wrongAnswerToDelete = nil
            }

            Button("삭제", role: .destructive) {
                deleteWrongAnswer()
            }

        } message: {

            Text(
                "선택한 오답 기록을 삭제하시겠습니까? 삭제한 기록은 복구할 수 없습니다."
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

    // MARK: - 오답 목록 행

    private func wrongAnswerRow(
        _ wrongAnswer: WrongAnswerData
    ) -> some View {

        HStack(spacing: 14) {

            Image(
                systemName: wrongAnswer.isReviewed
                    ? "checkmark.circle.fill"
                    : "xmark.circle.fill"
            )
            .font(.title2)
            .foregroundStyle(
                wrongAnswer.isReviewed
                    ? Color.green
                    : Color.orange
            )
            .frame(width: 44, height: 44)
            .background(
                wrongAnswer.isReviewed
                    ? Color.green.opacity(0.1)
                    : Color.orange.opacity(0.1)
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            VStack(
                alignment: .leading,
                spacing: 8
            ) {

                Text(wrongAnswer.quizTitle)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.indigo)
                    .lineLimit(1)

                Text(wrongAnswer.question)
                    .font(.headline)
                    .lineLimit(3)

                HStack(spacing: 8) {

                    Text(
                        difficultyTitle(
                            wrongAnswer.difficulty
                        )
                    )

                    Text("·")

                    Text(
                        wrongAnswer.createdAt,
                        format: .dateTime
                            .year()
                            .month()
                            .day()
                    )
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(
                    wrongAnswer.isReviewed
                        ? "복습 완료"
                        : "복습 필요"
                )
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(
                    wrongAnswer.isReviewed
                        ? Color.green
                        : Color.orange
                )
            }

            Spacer(minLength: 4)
        }
        .padding(.vertical, 8)
    }

    // MARK: - 빈 화면

    private var emptyView: some View {

        VStack(spacing: 16) {

            Image(systemName: "tray")
                .font(.system(size: 42))
                .foregroundStyle(.gray)

            Text(emptyMessage)
                .font(.headline)

            Text(
                "AI 퀴즈를 풀고 틀린 문제를\n오답노트에서 복습할 수 있습니다."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(30)
    }

    private var emptyMessage: String {

        switch selectedFilter {

        case .all:
            return "저장된 오답이 없습니다."

        case .needReview:
            return "복습이 필요한 문제가 없습니다."

        case .reviewed:
            return "복습 완료한 문제가 없습니다."
        }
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

    // MARK: - 오답 기록 삭제

    private func deleteWrongAnswer() {

        guard let wrongAnswer = wrongAnswerToDelete else {
            return
        }

        modelContext.delete(wrongAnswer)

        do {

            try modelContext.save()

            print("===== 오답 기록 삭제 성공 =====")

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription
            showErrorAlert = true
        }

        wrongAnswerToDelete = nil
    }
}

