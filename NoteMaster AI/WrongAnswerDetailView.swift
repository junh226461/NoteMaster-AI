
import SwiftUI
import SwiftData

struct WrongAnswerDetailView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    // MARK: - 전달받은 오답 데이터

    let wrongAnswer: WrongAnswerData

    // MARK: - 화면 상태

    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // MARK: - 저장된 보기 불러오기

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

    // MARK: - 화면

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                // MARK: - 문제 정보

                headerCard

                // MARK: - 문제 및 보기

                questionCard

                // MARK: - AI 정답 해설

                explanationCard

                // MARK: - 다시 풀기 버튼

                retryCard

                // MARK: - 복습 관리

                reviewCard

            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("오답 상세 보기")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 오류 안내

        .alert(
            "오류가 발생했습니다",
            isPresented: $showErrorAlert
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 상단 정보 카드

    private var headerCard: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            HStack {

                Label(
                    "AI 오답 복습",
                    systemImage: "book.closed.fill"
                )
                .font(.headline)
                .foregroundStyle(.indigo)

                Spacer()

                statusBadge
            }

            Text(wrongAnswer.quizTitle)
                .font(.title3)
                .fontWeight(.bold)

            HStack(spacing: 8) {

                Label(
                    difficultyTitle(wrongAnswer.difficulty),
                    systemImage: "chart.bar"
                )

                Text("·")

                Label(
                    wrongAnswer.createdAt.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ),
                    systemImage: "calendar"
                )
            }
            .font(.caption)
            .foregroundStyle(.secondary)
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

    // MARK: - 복습 상태 표시

    private var statusBadge: some View {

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
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            wrongAnswer.isReviewed
                ? Color.green.opacity(0.12)
                : Color.orange.opacity(0.12)
        )
        .clipShape(Capsule())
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

                Text("문제 보기를 불러오지 못했습니다.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

            } else {

                ForEach(options.indices, id: \.self) { index in

                    optionRow(
                        index: index,
                        text: options[index]
                    )
                }
            }

            // MARK: - 정답 비교

            Divider()

            VStack(
                alignment: .leading,
                spacing: 10
            ) {

                Label(
                    "내가 선택한 답: \(wrongAnswer.selectedAnswer + 1)번",
                    systemImage: "xmark.circle.fill"
                )
                .foregroundStyle(.red)

                Label(
                    "실제 정답: \(wrongAnswer.correctAnswer + 1)번",
                    systemImage: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)
            }
            .font(.subheadline)
            .fontWeight(.semibold)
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

    // MARK: - 보기 디자인

    private func optionRow(
        index: Int,
        text: String
    ) -> some View {

        let isCorrect = index == wrongAnswer.correctAnswer

        let isWrong = index == wrongAnswer.selectedAnswer
            && !isCorrect

        return HStack(
            alignment: .top,
            spacing: 12
        ) {

            Text("\(index + 1)")
                .font(.headline)
                .frame(width: 32, height: 32)
                .foregroundStyle(
                    isCorrect || isWrong
                        ? Color.white
                        : Color.indigo
                )
                .background(
                    isCorrect
                        ? Color.green
                        : (
                            isWrong
                                ? Color.red
                                : Color.indigo.opacity(0.1)
                        )
                )
                .clipShape(Circle())

            VStack(
                alignment: .leading,
                spacing: 6
            ) {

                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )

                if isCorrect {

                    Label(
                        "정답",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.green)

                } else if isWrong {

                    Label(
                        "내가 선택한 오답",
                        systemImage: "xmark.circle.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.red)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            isCorrect
                ? Color.green.opacity(0.1)
                : (
                    isWrong
                        ? Color.red.opacity(0.1)
                        : Color(uiColor: .systemGroupedBackground)
                )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isCorrect
                        ? Color.green
                        : (
                            isWrong
                                ? Color.red
                                : Color.clear
                        ),
                    lineWidth: 1.5
                )
        )
    }

    // MARK: - AI 해설 카드

    private var explanationCard: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "AI 정답 해설",
                systemImage: "sparkles"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Divider()

            Text(wrongAnswer.explanation)
                .font(.body)
                .lineSpacing(6)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )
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

    // MARK: - 오답 다시 풀기 버튼

    private var retryCard: some View {

        NavigationLink {

            WrongAnswerRetryView(
                wrongAnswer: wrongAnswer
            )

        } label: {

            HStack(spacing: 14) {

                Image(
                    systemName: "arrow.clockwise.circle.fill"
                )
                .font(.title2)
                .foregroundStyle(.white)

                VStack(
                    alignment: .leading,
                    spacing: 6
                ) {

                    Text("이 문제 다시 풀기")
                        .font(.headline)
                        .fontWeight(.semibold)

                    Text(
                        "정답을 가린 상태에서 다시 도전하세요."
                    )
                    .font(.caption)
                    .foregroundStyle(
                        Color.white.opacity(0.85)
                    )
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            .foregroundStyle(.white)
            .padding(20)
            .background(Color.indigo)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 복습 관리 카드

    private var reviewCard: some View {

        VStack(spacing: 16) {

            if wrongAnswer.isReviewed {

                Label(
                    "복습을 완료한 문제입니다.",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.headline)
                .foregroundStyle(.green)

                if let reviewedAt = wrongAnswer.reviewedAt {

                    Text(
                        "복습 완료일: \(reviewedAt.formatted(date: .abbreviated, time: .shortened))"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

            } else {

                Text("이 문제를 충분히 복습했나요?")
                    .font(.headline)

                Text(
                    "AI 해설을 확인하거나 문제를 다시 풀어보세요."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            }

            Button {

                toggleReviewStatus()

            } label: {

                Label(
                    wrongAnswer.isReviewed
                        ? "복습 완료 취소"
                        : "복습 완료하기",
                    systemImage: wrongAnswer.isReviewed
                        ? "arrow.uturn.backward.circle.fill"
                        : "checkmark.circle.fill"
                )
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(16)
                .foregroundStyle(.white)
                .background(
                    wrongAnswer.isReviewed
                        ? Color.orange
                        : Color.indigo
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 복습 상태 변경 및 저장

    private func toggleReviewStatus() {

        let previousStatus = wrongAnswer.isReviewed
        let previousDate = wrongAnswer.reviewedAt

        if wrongAnswer.isReviewed {

            wrongAnswer.isReviewed = false
            wrongAnswer.reviewedAt = nil

        } else {

            wrongAnswer.isReviewed = true
            wrongAnswer.reviewedAt = Date()
        }

        do {

            try modelContext.save()

            print("===== 오답 복습 상태 저장 성공 =====")
            print("문제: \(wrongAnswer.question)")
            print(
                "복습 상태: \(wrongAnswer.isReviewed ? "완료" : "필요")"
            )

        } catch {

            modelContext.rollback()

            wrongAnswer.isReviewed = previousStatus
            wrongAnswer.reviewedAt = previousDate

            errorMessage = error.localizedDescription
            showErrorAlert = true

            print("===== 오답 복습 상태 저장 실패 =====")
            print(error.localizedDescription)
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
}

