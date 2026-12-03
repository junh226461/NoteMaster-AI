import SwiftUI

struct GeminiTestView: View {

    @State private var inputText =
    """
    운영체제는 컴퓨터의 하드웨어와
    소프트웨어 자원을 관리한다.

    프로세스는 실행 중인 프로그램이며
    스레드는 프로세스 내부의 실행 단위이다.

    CPU 스케줄링은 CPU 사용 순서를
    결정하는 과정이다.
    """

    @State private var resultText = ""

    @State private var isLoading = false

    @State private var errorMessage = ""

    private let geminiService = GeminiService()

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    Text("NoteMaster AI")
                        .font(.largeTitle)
                        .bold()

                    Text("Gemini AI 필기 분석 테스트")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    // 필기 입력
                    VStack(alignment: .leading, spacing: 10) {

                        Text("필기 내용")
                            .font(.headline)

                        TextEditor(text: $inputText)
                            .frame(height: 180)
                            .padding(8)
                            .background(
                                Color.gray.opacity(0.10)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                    }

                    // AI 분석 버튼
                    Button {

                        Task {
                            await analyzeNote()
                        }

                    } label: {

                        HStack {

                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "sparkles")
                            }

                            Text(
                                isLoading
                                ? "AI 분석 중..."
                                : "Gemini AI 분석 시작"
                            )
                            .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundStyle(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                    }
                    .disabled(isLoading || inputText.isEmpty)

                    // 오류 표시
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }

                    // AI 결과
                    if !resultText.isEmpty {

                        VStack(alignment: .leading, spacing: 12) {

                            Label(
                                "Gemini AI 분석 결과",
                                systemImage: "brain.head.profile"
                            )
                            .font(.headline)
                            .foregroundStyle(.purple)

                            Text(resultText)
                                .font(.body)
                                .textSelection(.enabled)
                        }
                        .padding()
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(
                            Color.purple.opacity(0.08)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // Gemini 분석 실행
    @MainActor
    private func analyzeNote() async {

        isLoading = true

        resultText = ""
        errorMessage = ""

        defer {
            isLoading = false
        }

        do {

            let response = try await geminiService.summarize(
                text: inputText
            )

            resultText = response

        } catch {

            errorMessage =
                "AI 분석에 실패했습니다: \(error.localizedDescription)"
        }
    }
}

#Preview {
    GeminiTestView()
}
