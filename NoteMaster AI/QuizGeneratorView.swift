
import SwiftUI

struct QuizGeneratorView: View {

    // MARK: - 학습 자료

    let studyTitle: String
    let studyContent: String

    // MARK: - 퀴즈 설정

    @State private var questionCount = 5

    @State private var selectedDifficulty: QuizDifficulty = .normal

    // MARK: - 화면 상태

    @State private var isLoading = false

    @State private var generatedQuiz: QuizResponse?

    @State private var showQuiz = false

    @State private var showError = false

    @State private var errorMessage = ""

    // MARK: - 퀴즈 서비스

    private let quizService = QuizService()

    // MARK: - 메인 화면

    var body: some View {

        ScrollView {

            VStack(spacing: 24) {

                // MARK: - 상단 카드

                VStack(spacing: 16) {

                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 52))
                        .foregroundStyle(.indigo)

                    Text("AI 예상 시험 문제")
                        .font(.title)
                        .fontWeight(.bold)

                    Text(
                        "Gemini AI가 학습 자료를 분석하여\n예상 시험 문제를 생성합니다."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 24)
                )

                // MARK: - 선택한 학습 자료

                VStack(
                    alignment: .leading,
                    spacing: 12
                ) {

                    Label(
                        "선택한 학습 자료",
                        systemImage: "book.closed.fill"
                    )
                    .font(.headline)

                    Text(studyTitle)
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text(studyContent)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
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

                // MARK: - 문제 개수 선택

                VStack(
                    alignment: .leading,
                    spacing: 16
                ) {

                    Label(
                        "문제 개수 선택",
                        systemImage: "number.circle.fill"
                    )
                    .font(.headline)

                    Picker(
                        "문제 개수",
                        selection: $questionCount
                    ) {

                        Text("3문제").tag(3)

                        Text("5문제").tag(5)

                        Text("10문제").tag(10)
                    }
                    .pickerStyle(.segmented)
                    .disabled(isLoading)

                    Text(
                        "선택한 개수만큼 4지선다형 문제가 생성됩니다."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(20)
                .background(
                    Color(
                        uiColor: .secondarySystemGroupedBackground
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - 문제 난이도 선택

                VStack(
                    alignment: .leading,
                    spacing: 16
                ) {

                    Label(
                        "문제 난이도 선택",
                        systemImage: "slider.horizontal.3"
                    )
                    .font(.headline)

                    ForEach(QuizDifficulty.allCases) { difficulty in

                        difficultyButton(difficulty)
                    }
                }
                .padding(20)
                .background(
                    Color(
                        uiColor: .secondarySystemGroupedBackground
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - 선택한 설정 표시

                VStack(
                    alignment: .leading,
                    spacing: 12
                ) {

                    Label(
                        "선택한 퀴즈 설정",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.headline)
                    .foregroundStyle(.indigo)

                    HStack(spacing: 12) {

                        Label(
                            "\(questionCount)문제",
                            systemImage: "list.number"
                        )

                        Spacer()

                        Label(
                            selectedDifficulty.title,
                            systemImage: selectedDifficulty.icon
                        )
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                }
                .padding(20)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - 로딩 표시

                if isLoading {

                    VStack(spacing: 16) {

                        ProgressView()
                            .controlSize(.large)

                        Text("Gemini가 문제를 생성하고 있어요...")
                            .font(.headline)

                        Text(
                            "선택한 난이도에 맞는 예상 시험 문제를 생성하고 있습니다."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                }

                // MARK: - 퀴즈 생성 버튼

                Button {

                    Task {
                        await generateQuiz()
                    }

                } label: {

                    HStack(spacing: 10) {

                        Image(systemName: "sparkles")

                        Text(
                            isLoading
                                ? "퀴즈 생성 중..."
                                : "AI 퀴즈 생성하기"
                        )
                        .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .foregroundStyle(.white)
                    .background(
                        isLoading
                            ? Color.gray
                            : Color.indigo
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 16)
                    )
                }
                .disabled(isLoading)
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("AI 퀴즈 생성")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 퀴즈 풀이 화면 이동

        .navigationDestination(
            isPresented: $showQuiz
        ) {

            if let quiz = generatedQuiz {

                QuizPlayView(
                    quiz: quiz,
                    difficulty: selectedDifficulty
                )            }
        }

        // MARK: - 오류 안내

        .alert(
            "퀴즈 생성 실패",
            isPresented: $showError
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 난이도 선택 버튼

    private func difficultyButton(
        _ difficulty: QuizDifficulty
    ) -> some View {

        let isSelected = selectedDifficulty == difficulty

        return Button {

            selectedDifficulty = difficulty

        } label: {

            HStack(spacing: 14) {

                Image(systemName: difficulty.icon)
                    .font(.title3)
                    .foregroundStyle(
                        isSelected ? Color.indigo : Color.secondary
                    )
                    .frame(width: 32)

                VStack(
                    alignment: .leading,
                    spacing: 5
                ) {

                    Text(difficulty.title)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(difficulty.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(
                    systemName: isSelected
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .foregroundStyle(
                    isSelected ? Color.indigo : Color.gray
                )
            }
            .padding(16)
            .background(
                isSelected
                    ? Color.indigo.opacity(0.08)
                    : Color(
                        uiColor: .systemGroupedBackground
                    )
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color.indigo : Color.clear,
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }

    // MARK: - Gemini AI 퀴즈 생성

    @MainActor
    private func generateQuiz() async {

        guard !isLoading else {
            return
        }

        isLoading = true

        generatedQuiz = nil

        do {

            print("===== 퀴즈 생성 시작 =====")

            print("문제 개수: \(questionCount)")

            print("선택 난이도: \(selectedDifficulty.title)")

            let quiz = try await quizService.generateQuiz(
                text: studyContent,
                count: questionCount,
                difficulty: selectedDifficulty
            )

            generatedQuiz = quiz

            isLoading = false

            print("===== 퀴즈 생성 완료 =====")

            showQuiz = true

        } catch {

            isLoading = false

            errorMessage = error.localizedDescription

            showError = true

            print("===== 퀴즈 생성 오류 =====")

            print(error.localizedDescription)
        }
    }
}
