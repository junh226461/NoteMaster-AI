
import SwiftUI

struct QuizResultView: View {

    // MARK: - 전달받은 퀴즈 결과

    let quiz: QuizResponse

    let answers: [QuizAnswer]

    let saveSucceeded: Bool

    let saveErrorMessage: String?

    let onRetry: () -> Void

    // MARK: - 결과 계산

    private var result: QuizResult {

        QuizResult(
            questions: quiz.questions,
            answers: answers
        )
    }

    private var scoreColor: Color {

        if result.score >= 80 {
            return .green
        } else if result.score >= 60 {
            return .orange
        } else {
            return .red
        }
    }

    // MARK: - 화면

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                // MARK: - 점수 카드

                VStack(spacing: 16) {

                    Image(systemName: "trophy.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(.yellow)

                    Text("퀴즈 완료!")
                        .font(.title)
                        .fontWeight(.bold)

                    Text(quiz.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Text("\(result.score)점")
                        .font(
                            .system(size: 52, weight: .bold)
                        )
                        .foregroundStyle(scoreColor)

                    Text(
                        "총 \(result.totalCount)문제 중 \(result.correctCount)문제 정답"
                    )
                    .font(.headline)

                    HStack(spacing: 12) {

                        resultStat(
                            title: "정답",
                            value: "\(result.correctCount)",
                            color: .green,
                            icon: "checkmark.circle.fill"
                        )

                        resultStat(
                            title: "오답",
                            value: "\(result.wrongCount)",
                            color: .red,
                            icon: "xmark.circle.fill"
                        )

                        resultStat(
                            title: "정답률",
                            value: "\(result.score)%",
                            color: .indigo,
                            icon: "chart.bar.fill"
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 24)
                )

                // MARK: - 학습 기록 저장 상태

                HStack(
                    alignment: .top,
                    spacing: 12
                ) {

                    Image(
                        systemName: saveSucceeded
                            ? "checkmark.circle.fill"
                            : "exclamationmark.triangle.fill"
                    )
                    .font(.title3)
                    .foregroundStyle(
                        saveSucceeded
                            ? Color.green
                            : Color.orange
                    )

                    VStack(
                        alignment: .leading,
                        spacing: 6
                    ) {

                        Text(
                            saveSucceeded
                                ? "학습 기록 저장 완료"
                                : "학습 기록 저장 실패"
                        )
                        .font(.headline)

                        Text(
                            saveSucceeded
                                ? "이번 퀴즈의 점수와 답안이 저장되었습니다."
                                : (
                                    saveErrorMessage
                                    ?? "학습 기록을 저장하지 못했습니다."
                                )
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(18)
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
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - 문제별 결과

                VStack(
                    alignment: .leading,
                    spacing: 16
                ) {

                    Text("문제별 결과")
                        .font(.title2)
                        .fontWeight(.bold)

                    ForEach(quiz.questions) { question in

                        questionResultCard(question)
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

                // MARK: - 다시 풀기

                Button {

                    onRetry()

                } label: {

                    Label(
                        "다시 풀어보기",
                        systemImage: "arrow.clockwise"
                    )
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .foregroundStyle(.white)
                    .background(.indigo)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 16)
                    )
                }
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("퀴즈 결과")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 결과 통계 카드

    private func resultStat(
        title: String,
        value: String,
        color: Color,
        icon: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .foregroundStyle(color)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 문제별 정답 및 해설

    private func questionResultCard(
        _ question: QuizQuestion
    ) -> some View {

        let answer = answers.first {
            $0.id == question.id
        }

        let isCorrect = answer?.isCorrect ?? false

        return VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack {

                Text("문제 \(question.id)")
                    .font(.headline)

                Spacer()

                Label(
                    isCorrect ? "정답" : "오답",
                    systemImage: isCorrect
                        ? "checkmark.circle.fill"
                        : "xmark.circle.fill"
                )
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(
                    isCorrect
                        ? Color.green
                        : Color.red
                )
            }

            Text(question.question)
                .font(.headline)

            Divider()

            if let selectedIndex = answer?.selectedAnswer,
               question.options.indices.contains(selectedIndex) {

                Text(
                    "내 답: \(selectedIndex + 1)번. \(question.options[selectedIndex])"
                )
                .font(.subheadline)
                .foregroundStyle(
                    isCorrect
                        ? Color.green
                        : Color.red
                )

            } else {

                Text("내 답: 선택하지 않음")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if question.options.indices.contains(
                question.correctAnswer
            ) {

                Text(
                    "정답: \(question.correctAnswer + 1)번. \(question.options[question.correctAnswer])"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
            }

            Text(question.explanation)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(18)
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
            RoundedRectangle(cornerRadius: 18)
        )
    }
}

