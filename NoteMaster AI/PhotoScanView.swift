

import SwiftUI
import PhotosUI
import UIKit

struct PhotoScanView: View {

    // MARK: - 사진 관련 상태

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    
    @State private var showCamera = false
    @State private var showCameraAlert = false

    // MARK: - OCR 관련 상태

    @State private var recognizedText = ""
    @State private var isRecognizing = false

    // MARK: - Gemini 관련 상태

    @State private var aiResult = ""
    @State private var isAnalyzing = false
    @State private var showStudyResult = false

    // MARK: - 오류 메시지

    @State private var errorMessage = ""

    // MARK: - 서비스 연결

    private let ocrService = OCRService()
    private let geminiService = GeminiService()

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 24) {

                    // 화면 제목

                    Text("NoteMaster AI")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("필기 사진을 선택해주세요")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    // MARK: - 선택한 사진 표시

                    if let selectedImage {

                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 350)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 16)
                            )

                    } else {

                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 280)
                            .overlay {

                                VStack(spacing: 12) {

                                    Image(systemName: "doc.viewfinder")
                                        .font(.system(size: 55))
                                        .foregroundStyle(.blue)

                                    Text("필기 사진을 선택하세요")
                                        .foregroundStyle(.secondary)
                                }
                            }
                    }

                    
                    // MARK: - 카메라 촬영 버튼

                    Button {

                        if UIImagePickerController.isSourceTypeAvailable(.camera) {

                            showCamera = true

                        } else {

                            showCameraAlert = true
                        }

                    } label: {

                        HStack {

                            Image(systemName: "camera.fill")

                            Text("카메라로 촬영하기")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.indigo)
                        .foregroundStyle(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .disabled(isRecognizing || isAnalyzing)

                    
                    // MARK: - 사진 선택 버튼

                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images
                    ) {

                        HStack {

                            Image(systemName: "photo.on.rectangle")

                            Text("사진 보관함에서 선택")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .disabled(isRecognizing || isAnalyzing)

                    // MARK: - OCR 실행 버튼

                    if selectedImage != nil {

                        Button {

                            Task {
                                await recognizeImageText()
                            }

                        } label: {

                            HStack {

                                if isRecognizing {

                                    ProgressView()
                                        .tint(.white)

                                    Text("텍스트 인식 중...")

                                } else {

                                    Image(systemName: "text.viewfinder")

                                    Text("텍스트 인식하기")
                                }
                            }
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundStyle(.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }
                        .disabled(isRecognizing || isAnalyzing)

                        // MARK: - 사진 삭제 버튼

                        Button {

                            selectedItem = nil
                            selectedImage = nil
                            recognizedText = ""
                            aiResult = ""
                            errorMessage = ""

                        } label: {

                            Label(
                                "사진 삭제",
                                systemImage: "trash"
                            )
                            .foregroundStyle(.red)
                        }
                        .disabled(isRecognizing || isAnalyzing)
                    }

                    // MARK: - OCR 결과 표시

                    if !recognizedText.isEmpty {

                        VStack(alignment: .leading, spacing: 12) {

                            Label(
                                "인식된 필기 내용",
                                systemImage: "doc.text"
                            )
                            .font(.headline)

                            Text("잘못 인식된 글자는 직접 수정할 수 있습니다.")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            TextEditor(text: $recognizedText)
                                .frame(minHeight: 220)
                                .padding(8)
                                .scrollContentBackground(.hidden)
                                .background(
                                    Color.gray.opacity(0.1)
                                )
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 12)
                                )
                                .disabled(isAnalyzing)
                        }

                        // MARK: - Gemini 분석 버튼

                        Button {

                            Task {
                                await analyzeWithGemini()
                            }

                        } label: {

                            HStack {

                                if isAnalyzing {

                                    ProgressView()
                                        .tint(.white)

                                    Text("AI 분석 중...")

                                } else {

                                    Image(systemName: "sparkles")

                                    Text("Gemini AI 분석하기")
                                }
                            }
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.indigo)
                            .foregroundStyle(.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }
                        .disabled(
                            isAnalyzing ||
                            isRecognizing ||
                            recognizedText.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                        )
                    }

                    
                    // MARK: - AI 분석 결과 표시

                    if !aiResult.isEmpty {

                        VStack(spacing: 14) {

                            Label(
                                "AI 학습 자료 생성 완료!",
                                systemImage: "checkmark.circle.fill"
                            )
                            .font(.headline)
                            .foregroundStyle(.green)

                            Text(
                                "Gemini AI가 필기 내용을 분석하여 학습 자료를 생성했습니다."
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                            Button {

                                showStudyResult = true

                            } label: {

                                HStack {

                                    Image(systemName: "book.fill")

                                    Text("AI 학습 자료 보기")
                                        .fontWeight(.semibold)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.indigo)
                                .foregroundStyle(.white)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 12)
                                )
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green.opacity(0.07))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }


                    // MARK: - 오류 메시지

                    if !errorMessage.isEmpty {

                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("필기 스캔")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            

            .navigationDestination(
                isPresented: $showStudyResult
            ) {

                StudyResultView(
                    aiResult: aiResult,
                    originalText: recognizedText
                )
            }

            .fullScreenCover(isPresented: $showCamera) {

                CameraPicker { image in

                    // 기존 사진 보관함 선택 초기화
                    selectedItem = nil

                    // 촬영한 사진 저장
                    selectedImage = image

                    // 기존 OCR 및 AI 결과 초기화
                    recognizedText = ""
                    aiResult = ""
                    errorMessage = ""
                }
            }
            .alert(
                "카메라를 사용할 수 없습니다",
                isPresented: $showCameraAlert
            ) {

                Button("확인", role: .cancel) {

                }

            } message: {

                Text(
                    "현재 기기에서는 카메라를 사용할 수 없습니다. 사진 보관함에서 사진을 선택해주세요."
                )
            }

        }

        // MARK: - 사진 불러오기

        .task(id: selectedItem) {

            guard let selectedItem else {
                return
            }

            do {

                errorMessage = ""
                recognizedText = ""
                aiResult = ""
                selectedImage = nil

                if let data = try await selectedItem
                    .loadTransferable(type: Data.self),

                   let image = UIImage(data: data) {

                    if !Task.isCancelled {
                        selectedImage = image
                    }

                } else {

                    if !Task.isCancelled {
                        errorMessage = "사진을 불러올 수 없습니다."
                    }
                }

            } catch {

                if !Task.isCancelled {
                    errorMessage =
                        "사진 불러오기 실패: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - OCR 실행 함수

    @MainActor
    private func recognizeImageText() async {

        guard let image = selectedImage else {

            errorMessage = "먼저 필기 사진을 선택해주세요."
            return
        }

        isRecognizing = true
        errorMessage = ""
        recognizedText = ""
        aiResult = ""

        defer {
            isRecognizing = false
        }

        do {

            let text = try await ocrService.recognizeText(
                from: image
            )

            if text.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty {

                errorMessage =
                    "사진에서 글자를 찾을 수 없습니다."

            } else {

                recognizedText = text

                print("===== OCR 인식 결과 =====")
                print(recognizedText)
            }

        } catch {

            errorMessage =
                "텍스트 인식 실패: \(error.localizedDescription)"
        }
    }

    // MARK: - Gemini AI 분석 함수

    @MainActor
    private func analyzeWithGemini() async {

        let text = recognizedText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !text.isEmpty else {

            errorMessage = "분석할 필기 내용이 없습니다."
            return
        }

        isAnalyzing = true
        errorMessage = ""
        aiResult = ""

        defer {
            isAnalyzing = false
        }

        do {

            print("===== Gemini 분석 시작 =====")

            let result = try await geminiService.summarize(
                text: text
            )

            aiResult = result

            print("===== Gemini 분석 완료 =====")
            print(aiResult)

        } catch {

            errorMessage =
                "AI 분석에 실패했습니다: \(error.localizedDescription)"
        }
    }
}

#Preview {
    PhotoScanView()
}
