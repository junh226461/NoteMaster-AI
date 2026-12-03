
import SwiftUI
import SwiftData

struct SubjectPickerView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Environment(\.dismiss)
    private var dismiss

    @Query(
        sort: \SubjectData.createdAt,
        order: .reverse
    )
    private var subjects: [SubjectData]

    // 과목을 지정할 학습 자료

    let note: NoteData

    // 선택한 과목

    @State private var selectedSubject: SubjectData?

    // 오류 메시지

    @State private var showError = false

    @State private var errorMessage = ""

    var body: some View {

        NavigationStack {

            List {

                // MARK: - 선택한 학습 자료

                Section("선택한 학습 자료") {

                    HStack(spacing: 14) {

                        Image(systemName: "doc.text.fill")
                            .font(.title2)
                            .foregroundStyle(.indigo)

                        VStack(
                            alignment: .leading,
                            spacing: 6
                        ) {

                            Text(note.title)
                                .font(.headline)

                            Text(note.ocrText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 과목 목록

                Section("저장할 과목을 선택하세요") {

                    ForEach(subjects) { subject in

                        Button {

                            selectedSubject = subject

                        } label: {

                            HStack(spacing: 14) {

                                Image(systemName: subject.icon)
                                    .font(.title2)
                                    .foregroundStyle(.indigo)
                                    .frame(width: 32)

                                Text(subject.name)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if selectedSubject?
                                    .persistentModelID
                                    == subject.persistentModelID {

                                    Image(
                                        systemName: "checkmark.circle.fill"
                                    )
                                    .foregroundStyle(.indigo)

                                } else {

                                    Image(systemName: "circle")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }

                    // 미분류 상태로 변경

                    Button {

                        selectedSubject = nil

                    } label: {

                        HStack(spacing: 14) {

                            Image(systemName: "tray.fill")
                                .font(.title2)
                                .foregroundStyle(.gray)
                                .frame(width: 32)

                            Text("미분류")
                                .foregroundStyle(.primary)

                            Spacer()

                            if selectedSubject == nil {

                                Image(
                                    systemName: "checkmark.circle.fill"
                                )
                                .foregroundStyle(.indigo)

                            } else {

                                Image(systemName: "circle")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }

                if subjects.isEmpty {

                    Section {

                        Text(
                            "먼저 과목 관리 화면에서 과목을 추가해주세요."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("과목 선택")
            .navigationBarTitleDisplayMode(.inline)

            // MARK: - 취소 및 저장 버튼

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

                        saveSubject()
                    }
                    .fontWeight(.semibold)
                }
            }

            // 기존에 연결된 과목 표시

            .onAppear {

                selectedSubject = note.subject
            }

            // 오류 안내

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

    // MARK: - 과목 연결 저장

    private func saveSubject() {

        let previousSubject = note.subject

        note.subject = selectedSubject

        do {

            try modelContext.save()

            print("===== 과목 연결 완료 =====")

            print("학습 자료: \(note.title)")

            print(
                "연결된 과목: \(selectedSubject?.name ?? "미분류")"
            )

            dismiss()

        } catch {

            note.subject = previousSubject

            errorMessage = error.localizedDescription

            showError = true
        }
    }
}

