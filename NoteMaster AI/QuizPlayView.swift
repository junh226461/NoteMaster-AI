
import SwiftUI
import SwiftData

struct QuizPlayView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - 전달받은 AI 퀴즈

    let quiz: QuizResponse

    var difficulty: QuizDifficulty = .normal

    // MARK: - 퀴즈 진행 상태

    @State private var currentQuestionIndex = 0
    @State private var selectedAnswer: Int?
    @State private var hasCheckedAnswer = false
    @State private var answers: [QuizAnswer] = []
    @State private var showResult = false

    // MARK: - 저장 상태

    @State private var hasSavedCurrentAttempt = false
    @State private var saveSucceeded = false
    @State private var saveErrorMessage: String?

    // MARK: - 현재 문제

    private var currentQuestion: QuizQuestion {
        quiz.questions[currentQuestionIndex]
    }

    // MARK: - 진행률

    private var progress: Double {

        guard !quiz.questions.isEmpty else {
            return 0
        }

        return Double(currentQuestionIndex + 1)
            / Double(quiz.questions.count)
    }

    // MARK: - 화면

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                // MARK: - 진행 상태

                VStack(spacing: 12) {

                    HStack {

                        Text(quiz.title)
                            .font(.headline)
                            .lineLimit(2)

                        Spacer()

                        Text(
                            "\(currentQuestionIndex + 1) / \(quiz.questions.count)"
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.indigo)
                    }

                    ProgressView(value: progress)
                        .tint(.indigo)
                }

                // MARK: - 문제 카드

                VStack(
                    alignment: .leading,
                    spacing: 20
                ) {

                    Label(
                        "문제 \(currentQuestion.id)",
                        systemImage: "sparkles"
                    )
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.indigo)

                    Text(currentQuestion.question)
                        .font(.title3)
                        .fontWeight(.bold)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )

                    Divider()

                    // MARK: - 4지선다 보기

                    ForEach(
                        currentQuestion.options.indices,
                        id: \.self
                    ) { index in

                        answerOption(
                            index: index,
                            text: currentQuestion.options[index]
                        )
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

                // MARK: - 정답 확인 후 해설

                if hasCheckedAnswer {
                    explanationCard
                }

                // MARK: - 하단 버튼

                Button {

                    if hasCheckedAnswer {
                        moveToNextQuestion()
                    } else {
                        checkAnswer()
                    }

                } label: {

                    HStack(spacing: 10) {

                        Image(
                            systemName: hasCheckedAnswer
                                ? "arrow.right.circle.fill"
                                : "checkmark.circle.fill"
                        )

                        Text(
                            hasCheckedAnswer
                                ? (
                                    currentQuestionIndex
                                    == quiz.questions.count - 1
                                        ? "결과 확인하기"
                                        : "다음 문제"
                                )
                                : "정답 확인"
                        )
                        .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .foregroundStyle(.white)
                    .background(
                        selectedAnswer == nil
                        && !hasCheckedAnswer
                            ? Color.gray
                            : Color.indigo
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 16)
                    )
                }
                .disabled(
                    selectedAnswer == nil
                    && !hasCheckedAnswer
                )
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("AI 퀴즈")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 결과 화면 이동

        .navigationDestination(
            isPresented: $showResult
        ) {

            QuizResultView(
                quiz: quiz,
                answers: answers,
                saveSucceeded: saveSucceeded,
                saveErrorMessage: saveErrorMessage,
                onRetry: {
                    resetQuiz()
                }
            )
            .navigationBarBackButtonHidden()
        }
    }

    // MARK: - 보기 버튼

    private func answerOption(
        index: Int,
        text: String
    ) -> some View {

        let isSelected = selectedAnswer == index

        let isCorrect = index
            == currentQuestion.correctAnswer

        let showCorrect = hasCheckedAnswer
            && isCorrect

        let showWrong = hasCheckedAnswer
            && isSelected
            && !isCorrect

        return Button {

            guard !hasCheckedAnswer else {
                return
            }

            selectedAnswer = index

        } label: {

            HStack(spacing: 14) {

                Text("\(index + 1)")
                    .font(.headline)
                    .frame(width: 36, height: 36)
                    .foregroundStyle(
                        isSelected
                            ? Color.white
                            : Color.indigo
                    )
                    .background(
                        isSelected
                            ? Color.indigo
                            : Color.indigo.opacity(0.1)
                    )
                    .clipShape(Circle())

                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Spacer()

                if showCorrect {

                    Image(
                        systemName: "checkmark.circle.fill"
                    )
                    .foregroundStyle(.green)

                } else if showWrong {

                    Image(
                        systemName: "xmark.circle.fill"
                    )
                    .foregroundStyle(.red)

                } else if isSelected {

                    Image(
                        systemName: "checkmark.circle"
                    )
                    .foregroundStyle(.indigo)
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

    // MARK: - 정답 해설 카드

    private var explanationCard: some View {

        let isCorrect = selectedAnswer
            == currentQuestion.correctAnswer

        return VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                isCorrect ? "정답입니다!" : "오답입니다.",
                systemImage: isCorrect
                    ? "checkmark.circle.fill"
                    : "xmark.circle.fill"
            )
            .font(.headline)
            .foregroundStyle(
                isCorrect ? Color.green : Color.red
            )

            Text(
                "정답: \(currentQuestion.correctAnswer + 1)번"
            )
            .fontWeight(.semibold)

            Text(currentQuestion.explanation)
                .font(.body)
                .lineSpacing(6)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(20)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }

    // MARK: - 정답 확인

    private func checkAnswer() {

        guard let selectedAnswer = selectedAnswer else {
            return
        }

        guard !hasCheckedAnswer else {
            return
        }

        let isCorrect = selectedAnswer
            == currentQuestion.correctAnswer

        let answer = QuizAnswer(
            id: currentQuestion.id,
            selectedAnswer: selectedAnswer,
            isCorrect: isCorrect
        )

        answers.append(answer)

        hasCheckedAnswer = true
    }

    // MARK: - 다음 문제 이동

    private func moveToNextQuestion() {

        guard hasCheckedAnswer else {
            return
        }

        if currentQuestionIndex
            < quiz.questions.count - 1 {

            currentQuestionIndex += 1

            selectedAnswer = nil

            hasCheckedAnswer = false

        } else {

            // 마지막 문제 완료 시 자동 저장
            saveQuizHistory()

            // 저장 성공 여부와 관계없이 결과 확인
            showResult = true
        }
    }

    // MARK: - 퀴즈 기록 및 오답 자동 저장

    private func saveQuizHistory() {

        // 같은 응시 기록 중복 저장 방지
        guard !hasSavedCurrentAttempt else {
            return
        }

        hasSavedCurrentAttempt = true

        saveSucceeded = false
        saveErrorMessage = nil

        let result = QuizResult(
            questions: quiz.questions,
            answers: answers
        )

        guard answers.count == quiz.questions.count else {

            saveErrorMessage =
                "모든 문제의 답안이 완성되지 않아 기록을 저장하지 못했습니다."

            return
        }

        do {

            // MARK: - 전체 문제 및 답안 JSON 변환

            let questionsData = try JSONEncoder().encode(
                quiz.questions
            )

            let answersData = try JSONEncoder().encode(
                answers
            )

            guard
                let questionsJSON = String(
                    data: questionsData,
                    encoding: .utf8
                ),
                let answersJSON = String(
                    data: answersData,
                    encoding: .utf8
                )
            else {

                saveErrorMessage =
                    "퀴즈 데이터를 문자열로 변환하지 못했습니다."

                return
            }

            // MARK: - 전체 퀴즈 기록 생성

            let history = QuizHistoryData(
                title: quiz.title,
                difficulty: difficulty.rawValue,
                totalCount: result.totalCount,
                correctCount: result.correctCount,
                wrongCount: result.wrongCount,
                score: result.score,
                questionsJSON: questionsJSON,
                answersJSON: answersJSON
            )

            // MARK: - 오답 데이터 생성

            var wrongAnswers: [WrongAnswerData] = []

            for question in quiz.questions {

                guard let answer = answers.first(
                    where: { $0.id == question.id }
                ) else {
                    continue
                }

                // 정답은 오답노트에 저장하지 않음
                if answer.isCorrect {
                    continue
                }

                // 보기 목록을 JSON 문자열로 변환
                let optionsData = try JSONEncoder().encode(
                    question.options
                )

                guard let optionsJSON = String(
                    data: optionsData,
                    encoding: .utf8
                ) else {

                    throw QuizSaveError.encodingFailed
                }

                let wrongAnswer = WrongAnswerData(
                    quizHistoryID: history.id,
                    quizTitle: quiz.title,
                    difficulty: difficulty.rawValue,
                    questionID: question.id,
                    question: question.question,
                    optionsJSON: optionsJSON,
                    correctAnswer: question.correctAnswer,
                    selectedAnswer: answer.selectedAnswer,
                    explanation: question.explanation
                )

                wrongAnswers.append(wrongAnswer)
            }

            // MARK: - SwiftData에 함께 저장

            modelContext.insert(history)

            for wrongAnswer in wrongAnswers {
                modelContext.insert(wrongAnswer)
            }

            do {

                try modelContext.save()

                saveSucceeded = true

                print("===== 퀴즈 및 오답노트 저장 성공 =====")
                print("제목: \(quiz.title)")
                print("난이도: \(difficulty.title)")
                print("점수: \(result.score)점")
                print("정답: \(result.correctCount)개")
                print("오답: \(wrongAnswers.count)개")

            } catch {

                modelContext.rollback()

                throw error
            }

        } catch {

            saveErrorMessage = error.localizedDescription

            print("===== 퀴즈 및 오답노트 저장 실패 =====")
            print(error.localizedDescription)
        }
    }

    // MARK: - 다시 풀기

    private func resetQuiz() {

        currentQuestionIndex = 0

        selectedAnswer = nil

        hasCheckedAnswer = false

        answers = []

        showResult = false

        hasSavedCurrentAttempt = false

        saveSucceeded = false

        saveErrorMessage = nil
    }
}

// MARK: - 저장 오류

private enum QuizSaveError: LocalizedError {

    case encodingFailed

    var errorDescription: String? {

        switch self {

        case .encodingFailed:
            return "오답 데이터를 문자열로 변환하지 못했습니다."
        }
    }
}

