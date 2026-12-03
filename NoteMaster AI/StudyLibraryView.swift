
import SwiftUI
import SwiftData

// MARK: - 학습 자료 보관함

struct StudyLibraryView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    // 최근 저장한 학습 자료부터 불러오기
    @Query(
        sort: \NoteData.createdAt,
        order: .reverse
    )
    private var notes: [NoteData]

    // MARK: - 검색 및 삭제 상태

    @State private var searchText = ""
    @State private var noteToDelete: NoteData?
    @State private var showDeleteAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // MARK: - 검색 결과

    private var filteredNotes: [NoteData] {

        let keyword = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if keyword.isEmpty {
            return notes
        }

        return notes.filter { note in

            note.title.localizedCaseInsensitiveContains(keyword)
            ||
            note.ocrText.localizedCaseInsensitiveContains(keyword)
            ||
            note.summary.localizedCaseInsensitiveContains(keyword)
            ||
            (note.subject?.name ?? "미분류")
                .localizedCaseInsensitiveContains(keyword)
        }
    }

    // MARK: - 화면 구성

    var body: some View {

        List {

            // MARK: - 학습 자료 상단 카드

            Section {

                VStack(alignment: .leading, spacing: 12) {

                    Label(
                        "나의 학습 보관함",
                        systemImage: "books.vertical.fill"
                    )
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.indigo)

                    Text("\(notes.count)개의 학습 자료")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        "저장한 AI 학습 노트를 다시 확인하세요."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(20)
                .background(
                    Color.indigo.opacity(0.08)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 20)
                )
                .listRowInsets(
                    EdgeInsets(
                        top: 8,
                        leading: 16,
                        bottom: 8,
                        trailing: 16
                    )
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            // MARK: - AI 학습 관리 메뉴

            Section("AI 학습 관리") {

                // MARK: - 나의 학습 통계

                NavigationLink {

                    StudyStatisticsView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "chart.xyaxis.line"
                        )
                        .font(.title2)
                        .foregroundStyle(.indigo)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.indigo.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("나의 학습 통계")
                                .font(.headline)

                            Text(
                                "퀴즈 점수 변화와 오답 복습 현황"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 일일 학습 목표

                NavigationLink {

                    StudyGoalView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "target"
                        )
                        .font(.title2)
                        .foregroundStyle(.green)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.green.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("일일 학습 목표")
                                .font(.headline)

                            Text(
                                "하루 퀴즈 목표 설정 및 달성률 확인"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 연속 학습 기록

                NavigationLink {

                    StudyStreakView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "flame.fill"
                        )
                        .font(.title2)
                        .foregroundStyle(.orange)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.orange.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("연속 학습 기록")
                                .font(.headline)

                            Text(
                                "연속 학습 일수와 학습 습관 분석"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 학습 캘린더 (새로 추가)

                NavigationLink {

                    StudyCalendarView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "calendar"
                        )
                        .font(.title2)
                        .foregroundStyle(.indigo)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.indigo.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("학습 캘린더")
                                .font(.headline)

                            Text(
                                "월별 학습 날짜와 퀴즈 기록 확인"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - 퀴즈 학습 기록

                NavigationLink {

                    QuizHistoryView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "chart.bar.doc.horizontal"
                        )
                        .font(.title2)
                        .foregroundStyle(.indigo)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.indigo.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("나의 퀴즈 학습 기록")
                                .font(.headline)

                            Text(
                                "이전 퀴즈 점수와 학습 통계 확인"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - AI 오답노트 메뉴

                NavigationLink {

                    WrongAnswerListView()

                } label: {

                    HStack(spacing: 14) {

                        Image(
                            systemName: "book.closed.fill"
                        )
                        .font(.title2)
                        .foregroundStyle(.orange)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.orange.opacity(0.10)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        VStack(
                            alignment: .leading,
                            spacing: 7
                        ) {

                            Text("AI 오답노트")
                                .font(.headline)

                            Text(
                                "틀린 문제 확인 및 복습 관리"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.vertical, 8)
                }
            }

            // MARK: - 저장된 학습 자료가 없는 경우

            if notes.isEmpty {

                Section {

                    ContentUnavailableView(
                        "저장된 학습 자료가 없습니다",
                        systemImage: "books.vertical",
                        description: Text(
                            "필기를 스캔하고 AI 학습 자료를 생성한 후 저장해주세요."
                        )
                    )
                    .listRowBackground(Color.clear)
                }

            // MARK: - 검색 결과가 없는 경우

            } else if filteredNotes.isEmpty {

                Section {

                    ContentUnavailableView(
                        "검색 결과가 없습니다",
                        systemImage: "magnifyingglass",
                        description: Text(
                            "다른 검색어를 입력해주세요."
                        )
                    )
                    .listRowBackground(Color.clear)
                }

            // MARK: - 학습 자료 목록

            } else {

                Section(
                    searchText.isEmpty
                        ? "최근 저장한 자료"
                        : "검색 결과"
                ) {

                    ForEach(filteredNotes) { note in

                        NavigationLink {

                            StudyResultView(
                                aiResult: note.summary,
                                originalText: note.ocrText,
                                isFromLibrary: true,
                                savedNote: note
                            )

                        } label: {

                            noteRow(note)
                        }
                        .swipeActions(
                            edge: .trailing,
                            allowsFullSwipe: false
                        ) {

                            Button(role: .destructive) {

                                noteToDelete = note
                                showDeleteAlert = true

                            } label: {

                                Label(
                                    "삭제",
                                    systemImage: "trash"
                                )
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("학습 자료")
        .searchable(
            text: $searchText,
            prompt: "학습 자료 검색"
        )

        // MARK: - 학습 자료 삭제 확인창

        .alert(
            "학습 자료 삭제",
            isPresented: $showDeleteAlert
        ) {

            Button("취소", role: .cancel) {
                noteToDelete = nil
            }

            Button("삭제", role: .destructive) {
                deleteNote()
            }

        } message: {

            Text(
                "'\(noteToDelete?.title ?? "")' 자료를 삭제하시겠습니까? 삭제한 자료는 복구할 수 없습니다."
            )
        }

        // MARK: - 오류 안내창

        .alert(
            "오류가 발생했습니다",
            isPresented: $showErrorAlert
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - 학습 자료 목록 디자인

    private func noteRow(
        _ note: NoteData
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: "book.closed.fill")
                .font(.title2)
                .foregroundStyle(.indigo)
                .frame(width: 48, height: 48)
                .background(
                    Color.indigo.opacity(0.10)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

            VStack(
                alignment: .leading,
                spacing: 8
            ) {

                Text(note.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Label(
                    note.subject?.name ?? "미분류",
                    systemImage: note.subject?.icon
                        ?? "tray.fill"
                )
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.indigo)

                Text(note.ocrText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Label(
                    note.createdAt.formatted(
                        date: .abbreviated,
                        time: .shortened
                    ),
                    systemImage: "clock"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - 학습 자료 삭제 함수

    private func deleteNote() {

        guard let note = noteToDelete else {
            return
        }

        modelContext.delete(note)

        do {

            try modelContext.save()

            print("===== 학습 자료 삭제 완료 =====")

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription
            showErrorAlert = true
        }

        noteToDelete = nil
    }
}

// MARK: - 미리보기

#Preview {

    NavigationStack {

        StudyLibraryView()
    }
    .modelContainer(
        for: [
            SubjectData.self,
            NoteData.self,
            QuizHistoryData.self,
            WrongAnswerData.self,
            StudyGoalData.self
        ],
        inMemory: true
    )
}

