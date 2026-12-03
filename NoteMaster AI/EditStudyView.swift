
import SwiftUI
import SwiftData

struct EditStudyView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.dismiss)
    private var dismiss

    // MARK: - 저장된 과목 불러오기

    @Query(
        sort: \SubjectData.createdAt,
        order: .reverse
    )
    private var subjects: [SubjectData]

    // MARK: - 수정할 학습 자료

    let note: NoteData

    // MARK: - 수정 화면 상태

    @State private var title = ""

    @State private var originalText = ""

    @State private var aiResult = ""

    @State private var selectedSubject: SubjectData?

    @State private var showError = false

    @State private var errorMessage = ""

    @State private var isSaving = false

    @State private var didLoad = false

    // MARK: - 제목 입력 확인

    private var isTitleEmpty: Bool {

        title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

    // MARK: - 메인 화면

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(
                    alignment: .leading,
                    spacing: 24
                ) {

                    // MARK: - 상단 안내 카드

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Image(
                            systemName: "square.and.pencil"
                        )
                        .font(.system(size: 32))
                        .foregroundStyle(.indigo)

                        Text("학습 자료 수정")
                            .font(.title)
                            .fontWeight(.bold)

                        Text(
                            "저장된 학습 자료의 제목, 과목, 내용을 수정할 수 있습니다."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(24)
                    .background(
                        Color.indigo.opacity(0.1)
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 24
                        )
                    )

                    // MARK: - 제목 수정

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Label(
                            "학습 자료 제목",
                            systemImage: "textformat"
                        )
                        .font(.headline)

                        TextField(
                            "제목을 입력하세요",
                            text: $title
                        )
                        .padding(16)
                        .background(
                            Color(
                                uiColor: .secondarySystemGroupedBackground
                            )
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 14
                            )
                        )
                    }

                    // MARK: - 과목 변경

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Label(
                            "과목 변경",
                            systemImage: "folder.fill"
                        )
                        .font(.headline)

                        Text(
                            "학습 자료를 이동할 과목을 선택하세요."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                        ForEach(subjects) { subject in

                            Button {

                                selectedSubject = subject

                            } label: {

                                subjectRow(
                                    name: subject.name,
                                    icon: subject.icon,
                                    isSelected:
                                        selectedSubject?
                                        .persistentModelID
                                        == subject.persistentModelID
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        // 미분류 선택

                        Button {

                            selectedSubject = nil

                        } label: {

                            subjectRow(
                                name: "미분류",
                                icon: "tray.fill",
                                isSelected:
                                    selectedSubject == nil
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: - 원본 필기 수정

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Label(
                            "원본 필기 내용",
                            systemImage: "doc.text"
                        )
                        .font(.headline)

                        Text(
                            "OCR이 잘못 인식한 글자를 직접 수정할 수 있습니다."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        TextEditor(text: $originalText)
                            .font(.body)
                            .frame(minHeight: 180)
                            .padding(10)
                            .scrollContentBackground(
                                .hidden
                            )
                            .background(
                                Color(
                                    uiColor: .secondarySystemGroupedBackground
                                )
                            )
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 16
                                )
                            )
                    }

                    // MARK: - AI 학습 자료 수정

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Label(
                            "AI 학습 자료",
                            systemImage: "sparkles"
                        )
                        .font(.headline)

                        Text(
                            "AI가 생성한 내용 중 수정이 필요한 부분을 직접 편집할 수 있습니다."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        TextEditor(text: $aiResult)
                            .font(.body)
                            .frame(minHeight: 260)
                            .padding(10)
                            .scrollContentBackground(
                                .hidden
                            )
                            .background(
                                Color(
                                    uiColor: .secondarySystemGroupedBackground
                                )
                            )
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 16
                                )
                            )

                        Text(
                            "제목을 구분하는 ### 기호는 유지하면 기존 학습 자료 카드 디자인이 유지됩니다."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    // MARK: - 변경 사항 저장 버튼

                    Button {

                        saveChanges()

                    } label: {

                        HStack(spacing: 10) {

                            if isSaving {

                                ProgressView()
                                    .tint(.white)

                            } else {

                                Image(
                                    systemName: "checkmark.circle.fill"
                                )
                            }

                            Text(
                                isSaving
                                    ? "저장 중..."
                                    : "변경 사항 저장"
                            )
                            .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .foregroundStyle(.white)
                        .background(
                            isTitleEmpty
                                ? Color.gray
                                : Color.indigo
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 16
                            )
                        )
                    }
                    .disabled(
                        isTitleEmpty || isSaving
                    )
                }
                .padding()
            }
            .background(
                Color(uiColor: .systemGroupedBackground)
            )
            .navigationTitle("학습 자료 수정")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)

            // MARK: - 상단 버튼

            .toolbar {

                ToolbarItem(
                    placement: .cancellationAction
                ) {

                    Button("취소") {

                        dismiss()
                    }
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {

                    Button("저장") {

                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(
                        isTitleEmpty || isSaving
                    )
                }
            }

            // MARK: - 기존 자료 불러오기

            .onAppear {

                loadNote()
            }

            // MARK: - 저장 오류 안내

            .alert(
                "수정 실패",
                isPresented: $showError
            ) {

                Button(
                    "확인",
                    role: .cancel
                ) {}

            } message: {

                Text(errorMessage)
            }
        }
        .tint(.indigo)
    }

    // MARK: - 과목 선택 행 디자인

    private func subjectRow(
        name: String,
        icon: String,
        isSelected: Bool
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.indigo)
                .frame(
                    width: 44,
                    height: 44
                )
                .background(
                    Color.indigo.opacity(0.1)
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 12
                    )
                )

            Text(name)
                .font(.headline)
                .foregroundStyle(.primary)

            Spacer()

            Image(
                systemName: isSelected
                    ? "checkmark.circle.fill"
                    : "circle"
            )
            .font(.title2)
            .foregroundStyle(
                isSelected
                    ? Color.indigo
                    : Color.gray
            )
        }
        .padding(14)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16
            )
        )
    }

    // MARK: - 기존 학습 자료 불러오기

    private func loadNote() {

        guard !didLoad else {

            return
        }

        title = note.title

        originalText = note.ocrText

        aiResult = note.summary

        selectedSubject = note.subject

        didLoad = true
    }

    // MARK: - 수정한 내용 저장

    private func saveChanges() {

        let cleanTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanTitle.isEmpty else {

            return
        }

        guard !isSaving else {

            return
        }

        isSaving = true

        // 기존 학습 자료 내용 변경

        note.title = cleanTitle

        note.ocrText = originalText

        note.summary = aiResult

        note.subject = selectedSubject

        do {

            // SwiftData에 변경 사항 저장

            try modelContext.save()

            print("===== 학습 자료 수정 완료 =====")

            print("제목: \(note.title)")

            print(
                "과목: \(note.subject?.name ?? "미분류")"
            )

            isSaving = false

            dismiss()

        } catch {

            // 저장 실패 시 변경 사항 되돌리기

            modelContext.rollback()

            isSaving = false

            errorMessage = error.localizedDescription

            showError = true
        }
    }
}

