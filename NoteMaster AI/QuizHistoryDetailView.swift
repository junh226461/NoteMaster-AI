
import SwiftUI
import Foundation

struct QuizHistoryDetailView: View {

    // MARK: - 저장된 퀴즈 기록

    let history: QuizHistoryData

    // MARK: - 저장된 문제 불러오기

    private var questions: [QuizQuestion] {

        guard let data = history.questionsJSON.data(
            using: .utf8
        ) else {
            return []
        }

        return (
            try? JSONDecoder().decode(
                [QuizQuestion].self,
                from: data
            )
        ) ?? []
    }

    // MARK: - 저장된 답안 불러오기

    private var answers: [QuizAnswer] {

        guard let data = history.answersJSON.data(
            using: .utf8
        ) else {
            return []
        }

        return (
            try? JSONDecoder().decode(
                [QuizAnswer].self,
                from: data
            )
        ) ?? []
    }

    // MARK: - 점수 색상

    private var scoreColor: Color {

        if history.score >= 80 {
            return .green
        } else if history.score >= 60 {
            return .orange
        } else {
            return .red
        }
    }

    // MARK: - 난이도 표시

    private var difficultyTitle: String {

        switch history.difficulty {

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

    // MARK: - 메인 화면

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                // MARK: - 퀴즈 결과 카드

                VStack(spacing: 16) {

                    Image(systemName: "trophy.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.yellow)

                    Text(history.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text("\(history.score)점")
                        .font(
                            .system(size: 48, weight: .bold)
                        )
                        .foregroundStyle(scoreColor)

                    HStack(spacing: 12) {

                        resultStat(
                            title: "전체",
                            value: "\(history.totalCount)",
                            color: .indigo
                        )

                        resultStat(
                            title: "정답",
                            value: "\(history.correctCount)",
                            color: .green
                        )

                        resultStat(
                            title: "오답",
                            value: "\(history.wrongCount)",
                            color: .red
                        )
                    }

                    Divider()

                    HStack {

                        Label(
                            difficultyTitle,
                            systemImage: "slider.horizontal.3"
                        )

                        Spacer()

                        Text(
                            history.completedAt.formatted(
                                date: .abbreviated,
                                time: .shortened
                            )
                        )
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 24)
                )

                // MARK: - 문제별 복습

                VStack(
                    alignment: .leading,
                    spacing: 16
                ) {

                    Label(
                        "문제별 복습",
                        systemImage: "book.pages.fill"
                    )
                    .font(.title2)
                    .fontWeight(.bold)

                    if questions.isEmpty {

                        ContentUnavailableView(
                            "문제 데이터를 불러올 수 없습니다",
                            systemImage: "exclamationmark.triangle",
                            description: Text(
                                "저장된 퀴즈 데이터를 확인해주세요."
                            )
                        )

                    } else {

                        ForEach(questions) { question in

                            questionCard(question)
                        }
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("퀴즈 상세 기록")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 결과 통계 카드

    private func resultStat(
        title: String,
        value: String,
        color: Color
    ) -> some View {

        VStack(spacing: 8) {

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 문제별 복습 카드

    private func questionCard(
        _ question: QuizQuestion
    ) -> some View {

        let answer = answers.first {
            $0.id == question.id
        }

        let isCorrect = answer?.isCorrect ?? false

        return VStack(
            alignment: .leading,
            spacing: 14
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
                .foregroundStyle(
                    isCorrect
                        ? Color.green
                        : Color.red
                )
            }

            Text(question.question)
                .font(.headline)

            Divider()

            // MARK: - 내가 선택한 답안

            if let selectedIndex = answer?.selectedAnswer,
               question.options.indices.contains(
                    selectedIndex
               ) {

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

            // MARK: - 정답

            if question.options.indices.contains(
                question.correctAnswer
            ) {

                Text(
                    "정답: \(question.correctAnswer + 1)번. \(question.options[question.correctAnswer])"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
            }

            // MARK: - 해설

            VStack(
                alignment: .leading,
                spacing: 8
            ) {

                Label(
                    "AI 정답 해설",
                    systemImage: "lightbulb.fill"
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.indigo)

                Text(question.explanation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .background(
                Color.indigo.opacity(0.06)
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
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

