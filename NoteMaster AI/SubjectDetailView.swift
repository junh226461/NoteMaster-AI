
import SwiftUI
import SwiftData

struct SubjectDetailView: View {

    // MARK: - 선택한 과목

    let subject: SubjectData

    // MARK: - 저장된 학습 자료 불러오기

    @Query(
        sort: \NoteData.createdAt,
        order: .reverse
    )
    private var notes: [NoteData]

    // MARK: - 현재 과목에 해당하는 자료

    private var subjectNotes: [NoteData] {

        notes.filter { note in

            note.subject?.persistentModelID
                == subject.persistentModelID
        }
    }

    // MARK: - 메인 화면

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - 과목 정보 카드

                VStack(alignment: .leading, spacing: 14) {

                    Image(systemName: subject.icon)
                        .font(.system(size: 36))
                        .foregroundStyle(.indigo)

                    Text(subject.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(
                        "\(subjectNotes.count)개의 학습 자료"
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
                    RoundedRectangle(cornerRadius: 24)
                )

                // MARK: - 학습 자료 제목

                Text("학습 자료")
                    .font(.title2)
                    .fontWeight(.bold)

                // MARK: - 저장된 자료가 없는 경우

                if subjectNotes.isEmpty {

                    VStack(spacing: 16) {

                        Image(systemName: "books.vertical")
                            .font(.system(size: 44))
                            .foregroundStyle(.indigo)

                        Text("아직 학습 자료가 없습니다")
                            .font(.headline)

                        Text(
                            "필기를 스캔하고 AI 학습 자료를\n이 과목에 추가해 보세요."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(
                        Color(
                            uiColor: .secondarySystemGroupedBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                } else {

                    // MARK: - 과목별 학습 자료 목록

                    ForEach(subjectNotes) { note in

                        NavigationLink {

                            StudyResultView(

                                aiResult: note.summary,

                                originalText: note.ocrText,

                                isFromLibrary: true,

                                savedNote: note
                            )

                        } label: {

                            noteCard(note)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle(subject.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 학습 자료 카드 디자인

    private func noteCard(
        _ note: NoteData
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: "book.closed.fill")
                .font(.title2)
                .foregroundStyle(.indigo)
                .frame(width: 48, height: 48)
                .background(
                    Color.indigo.opacity(0.1)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 8) {

                Text(note.title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(note.ocrText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Label {

                    Text(
                        note.createdAt,
                        format: .dateTime
                            .year()
                            .month()
                            .day()
                    )

                } icon: {

                    Image(systemName: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }
}

