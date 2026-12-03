
import SwiftUI
import SwiftData

// MARK: - 학습 자료 섹션 모델

struct StudySection: Identifiable {
    let id = UUID()
    let title: String
    let content: String
}

// MARK: - 학습 자료 결과 화면

struct StudyResultView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - 전달받은 학습 자료

    let aiResult: String
    var originalText: String = ""
    var isFromLibrary: Bool = false
    var savedNote: NoteData? = nil

    // MARK: - 화면 상태

    @State private var showSaveSheet = false
    @State private var showSaveSuccess = false
    @State private var isSaved = false
    @State private var showEditSheet = false
    @State private var showQuizGenerator = false
    @State private var showDeleteAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var isDeleting = false

    // MARK: - PDF 관련 상태 (새로 추가)

    @State private var pdfURL: URL?
    @State private var isGeneratingPDF = false

    // MARK: - 현재 학습 자료 내용

    private var currentAIResult: String {
        savedNote?.summary ?? aiResult
    }

    private var currentOriginalText: String {
        savedNote?.ocrText ?? originalText
    }

    private var currentTitle: String {
        savedNote?.title ?? "나의 학습 자료"
    }

    // MARK: - 분석 결과 섹션

    private var sections: [StudySection] {
        parseSections(from: currentAIResult)
    }

    // MARK: - 메인 화면

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // MARK: - 상단 제목 카드

                VStack(alignment: .leading, spacing: 12) {

                    Label(
                        "AI가 생성한 학습 노트",
                        systemImage: "sparkles"
                    )
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.indigo)

                    Text(currentTitle)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        "필기 내용을 바탕으로 Gemini AI가 정리한 학습 자료입니다."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    if let note = savedNote {

                        Label(
                            note.subject?.name ?? "미분류",
                            systemImage: note.subject?.icon
                                ?? "tray.fill"
                        )
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.indigo)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Color.indigo.opacity(0.1)
                        )
                        .clipShape(Capsule())
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(20)
                .background(Color.indigo.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 20)
                )

                // MARK: - AI 학습 자료 카드

                ForEach(sections) { section in

                    VStack(alignment: .leading, spacing: 16) {

                        HStack(spacing: 12) {

                            Image(
                                systemName: iconName(
                                    for: section.title
                                )
                            )
                            .font(.title3)
                            .foregroundStyle(
                                sectionColor(for: section.title)
                            )
                            .frame(width: 44, height: 44)
                            .background(
                                sectionColor(
                                    for: section.title
                                ).opacity(0.12)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )

                            Text(section.title)
                                .font(.headline)
                                .fontWeight(.bold)

                            Spacer()
                        }

                        Divider()

                        Text(
                            markdownText(section.content)
                        )
                        .font(.body)
                        .lineSpacing(7)
                        .textSelection(.enabled)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                    }
                    .padding(18)
                    .background(
                        Color(
                            uiColor: .secondarySystemGroupedBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )
                }

                // MARK: - 원본 필기 내용

                if isFromLibrary &&
                    !currentOriginalText.isEmpty {

                    DisclosureGroup {

                        Text(currentOriginalText)
                            .font(.body)
                            .lineSpacing(6)
                            .textSelection(.enabled)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                            .padding(.top, 12)

                    } label: {

                        Label(
                            "원본 필기 내용 보기",
                            systemImage: "doc.text"
                        )
                        .font(.headline)
                        .foregroundStyle(.indigo)
                    }
                    .padding(18)
                    .background(
                        Color(
                            uiColor: .secondarySystemGroupedBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )
                }

                // MARK: - 새로운 학습 자료 저장

                if !isFromLibrary {

                    Button {
                        showSaveSheet = true
                    } label: {

                        HStack(spacing: 10) {

                            Image(
                                systemName: isSaved
                                    ? "checkmark.circle.fill"
                                    : "bookmark.fill"
                            )

                            Text(
                                isSaved
                                    ? "저장 완료"
                                    : "학습 자료 저장하기"
                            )
                            .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            isSaved ? Color.green : Color.indigo
                        )
                        .foregroundStyle(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                    }
                    .disabled(isSaved)
                }

                // MARK: - AI 퀴즈 생성

                if savedNote != nil && !isDeleting {

                    Button {
                        showQuizGenerator = true
                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "brain.head.profile")
                                .font(.title3)

                            VStack(
                                alignment: .leading,
                                spacing: 4
                            ) {

                                Text("AI 퀴즈 생성하기")
                                    .font(.headline)

                                Text(
                                    "저장된 학습 자료로 예상 시험 문제 풀기"
                                )
                                .font(.caption)
                                .opacity(0.85)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .foregroundStyle(.white)
                        .background(
                            LinearGradient(
                                colors: [.indigo, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }
                    .buttonStyle(.plain)
                }

                // MARK: - PDF 내보내기 (새로 추가)

                if savedNote != nil && !isDeleting {

                    VStack(alignment: .leading, spacing: 12) {

                        HStack(spacing: 10) {

                            Image(systemName: "doc.richtext")
                                .font(.title2)
                                .foregroundStyle(.red)

                            VStack(
                                alignment: .leading,
                                spacing: 4
                            ) {

                                Text("학습 자료 PDF")
                                    .font(.headline)

                                Text(
                                    "AI 요약과 원본 필기를 PDF로 저장하세요."
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }

                        Button {
                            generateStudyPDF()
                        } label: {

                            HStack(spacing: 10) {

                                if isGeneratingPDF {

                                    ProgressView()
                                        .tint(.white)

                                } else {

                                    Image(
                                        systemName: "square.and.arrow.up"
                                    )
                                }

                                Text(
                                    isGeneratingPDF
                                        ? "PDF 생성 중..."
                                        : "PDF로 내보내기"
                                )
                                .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(.white)
                            .background(Color.indigo)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }
                        .disabled(isGeneratingPDF)
                    }
                    .padding(18)
                    .background(
                        Color(
                            uiColor: .secondarySystemGroupedBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )
                }

                // MARK: - 저장된 학습 자료 관리

                if savedNote != nil && !isDeleting {

                    VStack(spacing: 12) {

                        Button {
                            showEditSheet = true
                        } label: {

                            Label(
                                "학습 자료 수정하기",
                                systemImage: "square.and.pencil"
                            )
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(.indigo)
                            .background(
                                Color.indigo.opacity(0.1)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }
                        .buttonStyle(.plain)

                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {

                            Label(
                                "학습 자료 삭제하기",
                                systemImage: "trash"
                            )
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(.red)
                            .background(
                                Color.red.opacity(0.08)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                // MARK: - AI 안내 문구

                Label(
                    "AI가 생성한 내용에는 오류가 있을 수 있습니다. 원본 필기와 함께 확인해주세요.",
                    systemImage: "info.circle"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("AI 학습 자료")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 상단 수정 및 삭제 버튼

        .toolbar {

            if savedNote != nil && !isDeleting {

                ToolbarItemGroup(
                    placement: .topBarTrailing
                ) {

                    Button {
                        showEditSheet = true
                    } label: {

                        Image(
                            systemName: "square.and.pencil"
                        )
                        .foregroundStyle(.indigo)
                    }
                    .accessibilityLabel("학습 자료 수정")

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {

                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }
                    .accessibilityLabel("학습 자료 삭제")
                }
            }
        }

        // MARK: - 과목 선택 저장 화면

        .sheet(
            isPresented: $showSaveSheet,
            onDismiss: {

                if isSaved {
                    showSaveSuccess = true
                }
            }
        ) {

            SaveStudyView(
                aiResult: aiResult,
                originalText: originalText,
                onSaved: {

                    isSaved = true

                    print("===== 학습 자료 저장 완료 =====")
                }
            )
        }

        // MARK: - 학습 자료 수정 화면

        .sheet(isPresented: $showEditSheet) {

            if let note = savedNote {
                EditStudyView(note: note)
            }
        }

        // MARK: - AI 퀴즈 생성 화면

        .navigationDestination(
            isPresented: $showQuizGenerator
        ) {

            QuizGeneratorView(
                studyTitle: currentTitle,
                studyContent: currentAIResult
            )
        }

        // MARK: - PDF 공유 화면 (새로 추가)

        .sheet(
            isPresented: Binding(
                get: { pdfURL != nil },
                set: { isPresented in

                    if !isPresented {
                        pdfURL = nil
                    }
                }
            )
        ) {

            if let url = pdfURL {

                NavigationStack {

                    ShareSheet(activityItems: [url])
                        .navigationTitle("PDF 공유")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {

                            ToolbarItem(
                                placement: .topBarTrailing
                            ) {

                                Button("닫기") {
                                    pdfURL = nil
                                }
                            }
                        }
                }
            }
        }

        // MARK: - 저장 완료 알림

        .alert(
            "저장 완료!",
            isPresented: $showSaveSuccess
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(
                "학습 자료가 선택한 과목에 저장되었습니다."
            )
        }

        // MARK: - 삭제 확인 알림

        .alert(
            "학습 자료 삭제",
            isPresented: $showDeleteAlert
        ) {

            Button("취소", role: .cancel) {}

            Button("삭제", role: .destructive) {
                deleteStudyNote()
            }

        } message: {

            Text(
                "'\(currentTitle)' 자료를 삭제하시겠습니까?\n삭제한 자료는 복구할 수 없습니다."
            )
        }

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

    // MARK: - PDF 생성 함수 (새로 추가)

    private func generateStudyPDF() {

        guard let note = savedNote else {
            return
        }

        guard !isGeneratingPDF else {
            return
        }

        isGeneratingPDF = true

        do {

            let url = try StudyPDFExporter.generatePDF(
                title: note.title,
                subject: note.subject?.name ?? "미분류",
                summary: note.summary,
                originalText: note.ocrText,
                createdAt: note.createdAt
            )

            pdfURL = url

            print("===== PDF 생성 완료 =====")
            print("PDF 파일: \(url.lastPathComponent)")

        } catch {

            errorMessage =
                "PDF 파일 생성에 실패했습니다.\n\(error.localizedDescription)"

            showErrorAlert = true
        }

        isGeneratingPDF = false
    }

    // MARK: - 학습 자료 삭제 함수

    private func deleteStudyNote() {

        guard let note = savedNote else {
            return
        }

        guard !isDeleting else {
            return
        }

        isDeleting = true

        let deletedTitle = note.title

        modelContext.delete(note)

        do {

            try modelContext.save()

            print("===== 학습 자료 삭제 완료 =====")
            print("삭제된 자료: \(deletedTitle)")

            dismiss()

        } catch {

            modelContext.rollback()

            isDeleting = false

            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
    }

    // MARK: - Gemini 결과를 섹션별로 분리

    private func parseSections(
        from text: String
    ) -> [StudySection] {

        var result: [StudySection] = []
        var currentTitle = "학습 내용"
        var currentLines: [String] = []

        let lines = text.components(
            separatedBy: .newlines
        )

        for line in lines {

            let trimmed = line.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            let isHeading = trimmed.hasPrefix("#")

            if isHeading {

                let content = currentLines
                    .joined(separator: "\n")
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

                if !content.isEmpty {

                    result.append(
                        StudySection(
                            title: currentTitle,
                            content: content
                        )
                    )
                }

                currentTitle = trimmed
                    .trimmingCharacters(
                        in: CharacterSet(
                            charactersIn: "# "
                        )
                    )
                    .replacingOccurrences(
                        of: "**",
                        with: ""
                    )

                currentLines = []

            } else {

                currentLines.append(line)
            }
        }

        // 마지막 섹션 저장

        let finalContent = currentLines
            .joined(separator: "\n")
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if !finalContent.isEmpty {

            result.append(
                StudySection(
                    title: currentTitle,
                    content: finalContent
                )
            )
        }

        // 섹션 분리가 안 된 경우

        if result.isEmpty {

            result.append(
                StudySection(
                    title: "AI 분석 결과",
                    content: text
                )
            )
        }

        return result
    }

    // MARK: - Markdown 변환

    private func markdownText(
        _ text: String
    ) -> AttributedString {

        let cleanedText = text
            .components(separatedBy: .newlines)
            .map { line in

                if line.hasPrefix("* ") ||
                    line.hasPrefix("- ") {

                    return "• " + String(
                        line.dropFirst(2)
                    )
                }

                return line
            }
            .joined(separator: "\n")

        if let attributed = try? AttributedString(
            markdown: cleanedText,
            options: .init(
                interpretedSyntax:
                    .inlineOnlyPreservingWhitespace
            )
        ) {

            return attributed
        }

        return AttributedString(cleanedText)
    }

    // MARK: - 섹션별 아이콘

    private func iconName(
        for title: String
    ) -> String {

        if title.contains("제목") {
            return "book.closed.fill"

        } else if title.contains("요약") {
            return "doc.text.fill"

        } else if title.contains("용어") {
            return "lightbulb.fill"

        } else if title.contains("시험") {
            return "target"

        } else if title.contains("기억") {
            return "star.fill"

        } else {
            return "book.fill"
        }
    }

    // MARK: - 섹션별 색상

    private func sectionColor(
        for title: String
    ) -> Color {

        if title.contains("제목") {
            return .indigo

        } else if title.contains("요약") {
            return .blue

        } else if title.contains("용어") {
            return .orange

        } else if title.contains("시험") {
            return .red

        } else if title.contains("기억") {
            return .green

        } else {
            return .purple
        }
    }
}

// MARK: - iOS 공유 시트 (새로 추가)

private struct ShareSheet: UIViewControllerRepresentable {

    let activityItems: [Any]

    func makeUIViewController(
        context: Context
    ) -> UIActivityViewController {

        UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
    }

    func updateUIViewController(
        _ uiViewController: UIActivityViewController,
        context: Context
    ) {
        // 업데이트할 내용 없음
    }
}

// MARK: - 미리보기

#Preview {

    NavigationStack {

        StudyResultView(
            aiResult: "### 1. 단원 제목\n운영체제 기본 개념\n\n### 2. 전체 핵심 요약\n운영체제는 컴퓨터의 자원을 관리한다.",
            originalText: "운영체제는 컴퓨터의 자원을 관리한다."
        )
    }
    .modelContainer(
        for: [
            SubjectData.self,
            NoteData.self
        ],
        inMemory: true
    )
}

