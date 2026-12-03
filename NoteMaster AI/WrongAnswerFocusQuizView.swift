
import SwiftUI
import SwiftData

struct WrongAnswerFocusQuizView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - 집중 학습할 오답 목록

    let wrongAnswers: [WrongAnswerData]

    // MARK: - 퀴즈 진행 상태

    @State private var currentIndex = 0

    @State private var selectedAnswer: Int?

    @State private var hasCheckedAnswer = false

    @State private var correctCount = 0

    @State private var isFinished = false

    @State private var showErrorAlert = false

    @State private var errorMessage = ""

    // MARK: - 현재 문제

    private var currentQuestion: WrongAnswerData? {

        guard wrongAnswers.indices.contains(currentIndex) else {
            return nil
        }

        return wrongAnswers[currentIndex]
    }

    // MARK: - 현재 문제 보기

    private var options: [String] {

        guard let question = currentQuestion,
              let data = question.optionsJSON.data(
                using: .utf8
              ) else {
            return []
        }

        return (try? JSONDecoder().decode(
            [String].self,
            from: data
        )) ?? []
    }

    // MARK: - 현재 문제 정답 여부

    private var isCorrect: Bool {

        guard let question = currentQuestion,
              let selectedAnswer = selectedAnswer else {
            return false
        }

        return selectedAnswer == question.correctAnswer
    }

    // MARK: - 진행률

    private var progress: Double {

        guard !wrongAnswers.isEmpty else {
            return 0
        }

        return Double(currentIndex + 1)
            / Double(wrongAnswers.count)
    }

    // MARK: - 최종 점수

    private var finalScore: Int {

        guard !wrongAnswers.isEmpty else {
            return 0
        }

        return Int(
            Double(correctCount)
            / Double(wrongAnswers.count)
            * 100
        )
    }

    // MARK: - 화면

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                if wrongAnswers.isEmpty {

                    emptyView

                } else if isFinished {

                    resultView

                } else if let question = currentQuestion {

                    progressCard

                    questionCard(question)

                    if hasCheckedAnswer {
                        explanationCard(question)
                    }

                    actionButton
                }
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("오답 집중 퀴즈")
        .navigationBarTitleDisplayMode(.inline)

        .alert(
            "저장 오류",
            isPresented: $showErrorAlert
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 진행률 카드

    private var progressCard: some View {

        VStack(spacing: 14) {

            HStack {

                Text("학습 진행률")
                    .font(.headline)

                Spacer()

                Text(
                    "\(currentIndex + 1) / \(wrongAnswers.count)"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.indigo)
            }

            ProgressView(value: progress)
                .tint(.indigo)

            Text(
                "복습이 필요한 문제를 차례대로 풀어보세요."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .padding(20)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 문제 카드

    private func questionCard(
        _ question: WrongAnswerData
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            HStack {

                Label(
                    "문제 \(currentIndex + 1)",
                    systemImage: "questionmark.circle.fill"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.indigo)

                Spacer()

                Text(
                    difficultyTitle(question.difficulty)
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Text(question.quizTitle)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(question.question)
                .font(.title3)
                .fontWeight(.bold)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            Divider()

            if options.isEmpty {

                Text("문제 보기를 불러올 수 없습니다.")
                    .foregroundStyle(.secondary)

            } else {

                ForEach(options.indices, id: \.self) { index in

                    answerOption(
                        index: index,
                        text: options[index],
                        question: question
                    )
                }
            }
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 보기 버튼

    private func answerOption(
        index: Int,
        text: String,
        question: WrongAnswerData
    ) -> some View {

        let isSelected = selectedAnswer == index

        let showCorrect = hasCheckedAnswer
            && index == question.correctAnswer

        let showWrong = hasCheckedAnswer
            && isSelected
            && !isCorrect

        return Button {

            guard !hasCheckedAnswer else {
                return
            }

            selectedAnswer = index

        } label: {

            HStack(spacing: 12) {

                Text("\(index + 1)")
                    .font(.headline)
                    .frame(width: 34, height: 34)
                    .foregroundStyle(
                        isSelected
                            ? Color.white
                            : Color.indigo
                    )
                    .background(
                        showCorrect
                            ? Color.green
                            : (
                                showWrong
                                    ? Color.red
                                    : (
                                        isSelected
                                            ? Color.indigo
                                            : Color.indigo.opacity(0.1)
                                    )
                            )
                    )
                    .clipShape(Circle())

                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 4)

                if showCorrect {

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)

                } else if showWrong {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
            }
            .padding(14)
            .background(
                showCorrect
                    ? Color.green.opacity(0.1)
                    : (
                        showWrong
                            ? Color.red.opacity(0.1)
                            : (
                                isSelected
                                    ? Color.indigo.opacity(0.08)
                                    : Color(
                                        uiColor: .systemGroupedBackground
                                    )
                            )
                    )
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        showCorrect
                            ? Color.green
                            : (
                                showWrong
                                    ? Color.red
                                    : (
                                        isSelected
                                            ? Color.indigo
                                            : Color.clear
                                    )
                            ),
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 정답 및 AI 해설

    private func explanationCard(
        _ question: WrongAnswerData
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                isCorrect
                    ? "정답입니다!"
                    : "아쉽지만 오답입니다.",
                systemImage: isCorrect
                    ? "checkmark.circle.fill"
                    : "xmark.circle.fill"
            )
            .font(.headline)
            .foregroundStyle(
                isCorrect
                    ? Color.green
                    : Color.red
            )

            Divider()

            Text(
                "정답: \(question.correctAnswer + 1)번"
            )
            .fontWeight(.semibold)

            Text(question.explanation)
                .font(.body)
                .lineSpacing(6)
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 정답 확인 및 다음 문제

    private var actionButton: some View {

        Button {

            if hasCheckedAnswer {

                moveToNextQuestion()

            } else {

                checkAnswer()
            }

        } label: {

            Label(
                hasCheckedAnswer
                    ? (
                        currentIndex == wrongAnswers.count - 1
                            ? "최종 결과 확인"
                            : "다음 문제"
                    )
                    : "정답 확인하기",
                systemImage: hasCheckedAnswer
                    ? "arrow.right.circle.fill"
                    : "checkmark.circle.fill"
            )
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding(18)
            .foregroundStyle(.white)
            .background(
                !hasCheckedAnswer && selectedAnswer == nil
                    ? Color.gray
                    : Color.indigo
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .disabled(
            !hasCheckedAnswer
            && (
                selectedAnswer == nil
                || options.isEmpty
            )
        )
    }

    // MARK: - 정답 확인

    private func checkAnswer() {

        guard !hasCheckedAnswer,
              selectedAnswer != nil,
              let question = currentQuestion else {
            return
        }

        hasCheckedAnswer = true

        if isCorrect {
            correctCount += 1
        }

        updateReviewStatus(
            question,
            reviewed: isCorrect
        )
    }

    // MARK: - 복습 상태 저장

    private func updateReviewStatus(
        _ question: WrongAnswerData,
        reviewed: Bool
    ) {

        let previousStatus = question.isReviewed
        let previousDate = question.reviewedAt

        question.isReviewed = reviewed

        question.reviewedAt = reviewed
            ? Date()
            : nil

        do {

            try modelContext.save()

            print("===== 오답 집중 퀴즈 결과 저장 =====")
            print("문제: \(question.question)")
            print(
                "결과: \(reviewed ? "복습 완료" : "복습 필요")"
            )

        } catch {

            modelContext.rollback()

            question.isReviewed = previousStatus
            question.reviewedAt = previousDate

            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
    }

    // MARK: - 다음 문제 이동

    private func moveToNextQuestion() {

        if currentIndex < wrongAnswers.count - 1 {

            currentIndex += 1

            selectedAnswer = nil

            hasCheckedAnswer = false

        } else {

            isFinished = true
        }
    }

    // MARK: - 최종 결과 화면

    private var resultView: some View {

        VStack(spacing: 24) {

            Image(
                systemName: "checkmark.seal.fill"
            )
            .font(.system(size: 64))
            .foregroundStyle(.indigo)

            Text("오답 집중 퀴즈 완료!")
                .font(.title2)
                .fontWeight(.bold)

            Text("\(finalScore)점")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(.indigo)

            HStack(spacing: 12) {

                resultStatistic(
                    title: "전체 문제",
                    value: wrongAnswers.count,
                    color: .indigo
                )

                resultStatistic(
                    title: "정답",
                    value: correctCount,
                    color: .green
                )

                resultStatistic(
                    title: "오답",
                    value: wrongAnswers.count - correctCount,
                    color: .red
                )
            }

            Text(
                "정답을 맞힌 문제는 복습 완료로 저장되며,\n틀린 문제는 복습 필요 상태로 유지됩니다."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)

            Button {

                dismiss()

            } label: {

                Label(
                    "오답노트로 돌아가기",
                    systemImage: "arrow.left"
                )
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(18)
                .foregroundStyle(.white)
                .background(Color.indigo)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 22)
        )
    }

    // MARK: - 결과 통계 카드

    private func resultStatistic(
        title: String,
        value: Int,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Text("\(value)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 오답이 없는 경우

    private var emptyView: some View {

        ContentUnavailableView(
            "복습할 문제가 없습니다",
            systemImage: "checkmark.seal",
            description: Text(
                "현재 복습이 필요한 오답이 없습니다."
            )
        )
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
}

