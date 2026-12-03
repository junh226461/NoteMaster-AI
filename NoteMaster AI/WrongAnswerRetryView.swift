
import SwiftUI
import SwiftData

struct WrongAnswerRetryView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - 전달받은 오답 문제

    let wrongAnswer: WrongAnswerData

    // MARK: - 문제 풀이 상태

    @State private var selectedAnswer: Int?
    @State private var hasCheckedAnswer = false

    // MARK: - 저장 상태

    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // MARK: - 문제 보기 불러오기

    private var options: [String] {

        guard let data = wrongAnswer.optionsJSON.data(
            using: .utf8
        ) else {
            return []
        }

        return (try? JSONDecoder().decode(
            [String].self,
            from: data
        )) ?? []
    }

    // MARK: - 정답 여부

    private var isCorrect: Bool {

        guard let selectedAnswer = selectedAnswer else {
            return false
        }

        return selectedAnswer == wrongAnswer.correctAnswer
    }

    // MARK: - 화면

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                headerCard

                questionCard

                if hasCheckedAnswer {
                    resultCard
                }

                actionButton
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("오답 다시 풀기")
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

    // MARK: - 상단 카드

    private var headerCard: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "AI 오답 재도전",
                systemImage: "arrow.clockwise.circle.fill"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text(wrongAnswer.quizTitle)
                .font(.title3)
                .fontWeight(.bold)

            Text(
                "이전에 틀린 문제를 정답을 보지 않고 다시 풀어보세요."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack {

                Label(
                    difficultyTitle(wrongAnswer.difficulty),
                    systemImage: "chart.bar"
                )

                Spacer()

                Label(
                    wrongAnswer.isReviewed
                        ? "복습 완료"
                        : "복습 필요",
                    systemImage: wrongAnswer.isReviewed
                        ? "checkmark.circle.fill"
                        : "clock"
                )
                .foregroundStyle(
                    wrongAnswer.isReviewed
                        ? Color.green
                        : Color.orange
                )
            }
            .font(.caption)
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color.indigo.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 문제 카드

    private var questionCard: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "문제 \(wrongAnswer.questionID)",
                systemImage: "questionmark.circle.fill"
            )
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.indigo)

            Text(wrongAnswer.question)
                .font(.title3)
                .fontWeight(.bold)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            Divider()

            if options.isEmpty {

                ContentUnavailableView(
                    "문제 보기를 불러올 수 없습니다",
                    systemImage: "exclamationmark.triangle",
                    description: Text(
                        "저장된 문제 데이터를 확인해주세요."
                    )
                )

            } else {

                ForEach(options.indices, id: \.self) { index in

                    answerOption(
                        index: index,
                        text: options[index]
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
        text: String
    ) -> some View {

        let isSelected = selectedAnswer == index

        let showCorrect = hasCheckedAnswer
            && index == wrongAnswer.correctAnswer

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
                                    : Color(uiColor: .systemGroupedBackground)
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

    // MARK: - 채점 결과 카드

    private var resultCard: some View {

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

            Text(
                isCorrect
                    ? "정답을 맞혔습니다. 복습 완료 상태로 저장합니다."
                    : "정답을 다시 확인하고 재도전해보세요."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Divider()

            Text(
                "정답: \(wrongAnswer.correctAnswer + 1)번"
            )
            .fontWeight(.semibold)

            Text(wrongAnswer.explanation)
                .font(.body)
                .lineSpacing(6)

            if isCorrect {

                Label(
                    "복습 완료",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.green)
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

    // MARK: - 하단 버튼

    private var actionButton: some View {

        Button {

            if hasCheckedAnswer {
                resetQuestion()
            } else {
                checkAnswer()
            }

        } label: {

            Label(
                hasCheckedAnswer
                    ? "다시 풀기"
                    : "정답 확인하기",
                systemImage: hasCheckedAnswer
                    ? "arrow.clockwise"
                    : "checkmark.circle.fill"
            )
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding(18)
            .foregroundStyle(.white)
            .background(
                selectedAnswer == nil
                    ? Color.gray
                    : Color.indigo
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
        }
        .disabled(
            !hasCheckedAnswer
            && selectedAnswer == nil
        )
    }

    // MARK: - 정답 확인

    private func checkAnswer() {

        guard selectedAnswer != nil else {
            return
        }

        guard !hasCheckedAnswer else {
            return
        }

        hasCheckedAnswer = true

        if isCorrect {

            // 정답이면 복습 완료로 자동 변경
            updateReviewStatus(true)

        } else {

            // 오답이면 복습 필요 상태로 변경
            updateReviewStatus(false)
        }
    }

    // MARK: - 복습 상태 저장

    private func updateReviewStatus(
        _ reviewed: Bool
    ) {

        let previousStatus = wrongAnswer.isReviewed
        let previousDate = wrongAnswer.reviewedAt

        wrongAnswer.isReviewed = reviewed

        wrongAnswer.reviewedAt = reviewed
            ? Date()
            : nil

        do {

            try modelContext.save()

            print("===== 오답 다시 풀기 결과 저장 =====")
            print("문제: \(wrongAnswer.question)")
            print(
                "결과: \(reviewed ? "복습 완료" : "복습 필요")"
            )

        } catch {

            modelContext.rollback()

            wrongAnswer.isReviewed = previousStatus
            wrongAnswer.reviewedAt = previousDate

            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
    }

    // MARK: - 다시 풀기 초기화

    private func resetQuestion() {

        selectedAnswer = nil
        hasCheckedAnswer = false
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

