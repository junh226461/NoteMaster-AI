
import SwiftUI
import SwiftData

struct SubjectListView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \SubjectData.createdAt,
        order: .reverse
    )
    private var subjects: [SubjectData]

    @Query(
        sort: \NoteData.createdAt,
        order: .reverse
    )
    private var notes: [NoteData]

    // MARK: - 과목 추가 상태

    @State private var showAddSubject = false

    @State private var subjectName = ""

    @State private var selectedIcon = "book.fill"

    @State private var noteToAssign: NoteData?

    @State private var showError = false

    @State private var errorMessage = ""

    // MARK: - 선택 가능한 과목 아이콘

    private let icons = [
        "book.fill",
        "desktopcomputer",
        "shield.fill",
        "chevron.left.forwardslash.chevron.right",
        "function",
        "flask.fill",
        "globe",
        "pencil"
    ]

    // MARK: - 과목 카드 2열 배치

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    // MARK: - 분류되지 않은 학습 자료

    private var unassignedNotes: [NoteData] {

        notes.filter {
            $0.subject == nil
        }
    }

    // MARK: - 메인 화면

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - 상단 안내

                VStack(alignment: .leading, spacing: 8) {

                    Text("나의 과목")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        "과목별로 학습 자료를 정리해 보세요."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

                // MARK: - 과목 목록

                LazyVGrid(
                    columns: columns,
                    spacing: 14
                ) {

                    // 과목별 상세 화면 이동

                    ForEach(subjects) { subject in

                        NavigationLink {

                            SubjectDetailView(
                                subject: subject
                            )

                        } label: {

                            subjectCard(subject)
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: - 새로운 과목 추가 카드

                    Button {

                        openAddSubject()

                    } label: {

                        VStack(spacing: 12) {

                            Image(systemName: "plus.circle")
                                .font(.system(size: 32))

                            Text("과목 추가")
                                .font(.headline)
                        }
                        .foregroundStyle(.indigo)
                        .frame(maxWidth: .infinity)
                        .frame(height: 140)
                        .background(
                            Color.indigo.opacity(0.06)
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 20
                            )
                        )
                        .overlay {

                            RoundedRectangle(
                                cornerRadius: 20
                            )
                            .strokeBorder(
                                Color.indigo.opacity(0.3),
                                style: StrokeStyle(
                                    lineWidth: 1.5,
                                    dash: [6]
                                )
                            )
                        }
                    }
                    .buttonStyle(.plain)
                }

                // MARK: - 미분류 자료 안내

                VStack(alignment: .leading, spacing: 12) {

                    Label(
                        "분류되지 않은 자료",
                        systemImage: "tray.fill"
                    )
                    .font(.headline)

                    Text(
                        "\(unassignedNotes.count)개의 학습 자료"
                    )
                    .font(.title2)
                    .fontWeight(.bold)

                    Text(
                        "아직 과목이 지정되지 않은 자료입니다."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    // MARK: - 미분류 자료 목록

                    ForEach(unassignedNotes) { note in

                        HStack(spacing: 10) {

                            // 학습 자료 내용 열기

                            NavigationLink {

                                StudyResultView(
                                    aiResult: note.summary,
                                    originalText: note.ocrText,
                                    isFromLibrary: true,
                                    savedNote: note
                                )

                            } label: {

                                HStack(spacing: 10) {

                                    Image(
                                        systemName: "doc.text"
                                    )
                                    .foregroundStyle(.indigo)

                                    Text(note.title)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)

                                    Spacer()

                                    Image(
                                        systemName: "chevron.right"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                            }
                            .buttonStyle(.plain)

                            // MARK: - 과목 지정 버튼

                            Button {

                                noteToAssign = note

                            } label: {

                                Image(
                                    systemName: "folder.badge.plus"
                                )
                                .font(.title3)
                                .foregroundStyle(.indigo)
                                .padding(8)
                                .background(
                                    Color.indigo.opacity(0.1)
                                )
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("과목 지정")
                        }
                        .padding(12)
                        .background(
                            Color(
                                uiColor: .systemGroupedBackground
                            )
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 10
                            )
                        )
                    }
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
                    RoundedRectangle(cornerRadius: 20)
                )
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("과목 관리")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - 상단 과목 추가 버튼

        .toolbar {

            ToolbarItem(
                placement: .topBarTrailing
            ) {

                Button {

                    openAddSubject()

                } label: {

                    Image(
                        systemName: "plus.circle.fill"
                    )
                    .foregroundStyle(.indigo)
                }
                .accessibilityLabel("과목 추가")
            }
        }

        // MARK: - 과목 추가 화면

        .sheet(isPresented: $showAddSubject) {

            addSubjectSheet
        }

        // MARK: - 과목 선택 화면

        .sheet(item: $noteToAssign) { note in

            SubjectPickerView(note: note)
        }

        // MARK: - 오류 메시지

        .alert(
            "과목을 저장할 수 없습니다",
            isPresented: $showError
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 과목 카드 디자인

    private func subjectCard(
        _ subject: SubjectData
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Image(systemName: subject.icon)
                .font(.system(size: 28))
                .foregroundStyle(.indigo)

            Text(subject.name)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text(
                "학습 자료 \(noteCount(for: subject))개"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(18)
        .frame(height: 140)
        .background(
            Color.indigo.opacity(0.09)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 과목별 학습 자료 개수

    private func noteCount(
        for subject: SubjectData
    ) -> Int {

        notes.filter { note in

            note.subject?.persistentModelID
                == subject.persistentModelID

        }.count
    }

    // MARK: - 과목 추가 화면

    private var addSubjectSheet: some View {

        NavigationStack {

            Form {

                // MARK: - 과목 이름 입력

                Section("과목 이름") {

                    TextField(
                        "예: 운영체제",
                        text: $subjectName
                    )
                }

                // MARK: - 아이콘 선택

                Section("아이콘 선택") {

                    LazyVGrid(
                        columns: [
                            GridItem(
                                .adaptive(minimum: 55)
                            )
                        ],
                        spacing: 12
                    ) {

                        ForEach(icons, id: \.self) { icon in

                            Button {

                                selectedIcon = icon

                            } label: {

                                Image(systemName: icon)
                                    .font(.title2)
                                    .frame(
                                        width: 52,
                                        height: 52
                                    )
                                    .foregroundStyle(
                                        selectedIcon == icon
                                            ? Color.white
                                            : Color.indigo
                                    )
                                    .background(
                                        selectedIcon == icon
                                            ? Color.indigo
                                            : Color.indigo.opacity(0.1)
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 12
                                        )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 과목 미리보기

                Section("미리보기") {

                    HStack(spacing: 14) {

                        Image(systemName: selectedIcon)
                            .font(.title2)
                            .foregroundStyle(.indigo)

                        Text(
                            subjectName.isEmpty
                                ? "새로운 과목"
                                : subjectName
                        )
                        .font(.headline)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("과목 추가")
            .navigationBarTitleDisplayMode(.inline)

            // MARK: - 취소 및 추가 버튼

            .toolbar {

                ToolbarItem(
                    placement: .cancellationAction
                ) {

                    Button("취소") {

                        showAddSubject = false
                    }
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {

                    Button("추가") {

                        addSubject()
                    }
                    .disabled(
                        subjectName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
    }

    // MARK: - 과목 추가 화면 열기

    private func openAddSubject() {

        subjectName = ""

        selectedIcon = "book.fill"

        showAddSubject = true
    }

    // MARK: - 새로운 과목 저장

    private func addSubject() {

        let name = subjectName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !name.isEmpty else {

            return
        }

        let subject = SubjectData(
            name: name,
            icon: selectedIcon
        )

        modelContext.insert(subject)

        do {

            try modelContext.save()

            print("===== 과목 저장 완료 =====")

            print("과목 이름: \(name)")

            showAddSubject = false

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription

            showAddSubject = false

            showError = true
        }
    }
}

