
import SwiftUI
import SwiftData

struct SaveStudyView: View {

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

    // MARK: - 전달받은 학습 자료

    let aiResult: String

    let originalText: String

    // 저장 완료 후 실행할 동작

    let onSaved: () -> Void

    // MARK: - 저장 화면 상태

    @State private var title = ""

    @State private var selectedSubject: SubjectData?

    @State private var showError = false

    @State private var errorMessage = ""

    @State private var isSaving = false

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

                        Image(systemName: "book.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.indigo)

                        Text("나의 학습 노트")
                            .font(.title)
                            .fontWeight(.bold)

                        Text(
                            "AI가 생성한 학습 자료를 저장해 보세요."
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

                    // MARK: - 학습 자료 제목

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Text("학습 자료 제목")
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

                    // MARK: - 과목 선택

                    VStack(
                        alignment: .leading,
                        spacing: 12
                    ) {

                        Text("과목 선택")
                            .font(.headline)

                        Text(
                            "학습 자료를 저장할 과목을 선택하세요."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                        // 등록된 과목 목록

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

                        // 등록된 과목이 없는 경우

                        if subjects.isEmpty {

                            Text(
                                "등록된 과목이 없습니다. 미분류로 저장한 후 과목을 지정할 수 있습니다."
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }

                    // MARK: - 저장 버튼

                    Button {

                        saveStudy()

                    } label: {

                        HStack(spacing: 10) {

                            if isSaving {

                                ProgressView()
                                    .tint(.white)

                            } else {

                                Image(
                                    systemName: "square.and.arrow.down"
                                )
                            }

                            Text(
                                isSaving
                                    ? "저장 중..."
                                    : "학습 자료 저장하기"
                            )
                            .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .foregroundStyle(.white)
                        .background(
                            title.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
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
                        title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty || isSaving
                    )
                }
                .padding()
            }
            .background(
                Color(uiColor: .systemGroupedBackground)
            )
            .navigationTitle("학습 자료 저장")
            .navigationBarTitleDisplayMode(.inline)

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

                        saveStudy()
                    }
                    .fontWeight(.semibold)
                    .disabled(
                        title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty || isSaving
                    )
                }
            }

            // MARK: - 기본 제목 설정

            .onAppear {

                if title.isEmpty {

                    title = makeDefaultTitle()
                }
            }

            // MARK: - 저장 오류 안내

            .alert(
                "저장 실패",
                isPresented: $showError
            ) {

                Button("확인", role: .cancel) {}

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
                .frame(width: 44, height: 44)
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

    // MARK: - 기본 제목 만들기

    private func makeDefaultTitle() -> String {

        let firstLine = originalText
            .components(separatedBy: .newlines)
            .map {
                $0.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
            }
            .first {
                !$0.isEmpty
            } ?? "새로운 학습 자료"

        return String(firstLine.prefix(30))
    }

    // MARK: - 학습 자료 저장

    private func saveStudy() {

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

        // 새로운 학습 자료 생성

        let note = NoteData(
            title: cleanTitle,
            ocrText: originalText,
            summary: aiResult
        )

        // 선택한 과목 연결

        note.subject = selectedSubject

        // SwiftData에 추가

        modelContext.insert(note)

        do {

            try modelContext.save()

            print("===== 학습 자료 저장 완료 =====")

            print("제목: \(cleanTitle)")

            print(
                "과목: \(selectedSubject?.name ?? "미분류")"
            )

            isSaving = false

            dismiss()

            onSaved()

        } catch {

            modelContext.rollback()

            isSaving = false

            errorMessage = error.localizedDescription

            showError = true
        }
    }
}

