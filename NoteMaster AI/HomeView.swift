
import SwiftUI
import SwiftData

struct HomeView: View {

    // MainTabView의 탭 선택 상태
    @Binding var selectedTab: Int

    // SwiftData에서 학습 자료 불러오기
    @Query(
        sort: \NoteData.createdAt,
        order: .reverse
    )
    private var notes: [NoteData]

    // 오늘 저장한 학습 자료 개수
    private var todayCount: Int {

        notes.filter { note in

            Calendar.current.isDateInToday(
                note.createdAt
            )

        }.count
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - 인사말

                VStack(alignment: .leading, spacing: 8) {

                    Text("오늘도 함께 공부해요!")
                        .font(.title)
                        .fontWeight(.bold)

                    Text(
                        "필기부터 복습까지, AI와 함께 시작하세요."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

                // MARK: - AI 학습 시작 카드

                VStack(alignment: .leading, spacing: 16) {

                    Label(
                        "AI 스마트 학습",
                        systemImage: "sparkles"
                    )
                    .font(.subheadline)
                    .fontWeight(.semibold)

                    Text(
                        "필기 한 장으로\n나만의 학습 자료 만들기"
                    )
                    .font(.title2)
                    .fontWeight(.bold)

                    Text(
                        "필기 사진을 촬영하면 AI가 핵심 내용을 정리해 드려요."
                    )
                    .font(.subheadline)
                    .foregroundStyle(
                        .white.opacity(0.85)
                    )

                    Button {

                        // 필기 스캔 탭으로 이동
                        selectedTab = 1

                    } label: {

                        Label(
                            "필기 스캔 시작하기",
                            systemImage: "doc.viewfinder"
                        )
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundStyle(.indigo)
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 12
                            )
                        )
                    }
                }
                .foregroundStyle(.white)
                .padding(22)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .background(

                    LinearGradient(
                        colors: [
                            Color.indigo,
                            Color.purple
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 22)
                )

                // MARK: - 학습 현황

                HStack(spacing: 12) {

                    statCard(
                        title: "저장한 학습 자료",
                        value: "\(notes.count)개",
                        icon: "books.vertical.fill",
                        color: .indigo
                    )

                    statCard(
                        title: "오늘 생성한 자료",
                        value: "\(todayCount)개",
                        icon: "calendar",
                        color: .green
                    )
                }
                
                
                // MARK: - 과목 관리 버튼

                NavigationLink {

                    SubjectListView()

                } label: {

                    HStack(spacing: 14) {

                        Image(systemName: "folder.fill")
                            .font(.title2)
                            .foregroundStyle(.indigo)
                            .frame(width: 50, height: 50)
                            .background(
                                Color.indigo.opacity(0.1)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )

                        VStack(alignment: .leading, spacing: 5) {

                            Text("나의 과목")
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Text("과목별 학습 자료 관리하기")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.subheadline)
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
                .buttonStyle(.plain)


                // MARK: - 최근 학습 자료 제목

                HStack {

                    Text("최근 학습 자료")
                        .font(.title2)
                        .fontWeight(.bold)

                    Spacer()

                    Button("전체 보기") {

                        // 학습 자료 탭으로 이동
                        selectedTab = 2
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.indigo)
                }

                // MARK: - 최근 학습 자료 목록

                if notes.isEmpty {

                    VStack(spacing: 12) {

                        Image(
                            systemName: "books.vertical"
                        )
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)

                        Text("아직 저장된 자료가 없어요")
                            .font(.headline)

                        Text(
                            "필기를 스캔하고 첫 번째 AI 학습 자료를 만들어보세요."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(
                        Color(
                            uiColor: .secondarySystemGroupedBackground
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                } else {

                    ForEach(
                        Array(notes.prefix(3))
                    ) { note in

                        NavigationLink {

                            StudyResultView(
                                aiResult: note.summary,
                                originalText: note.ocrText,
                                isFromLibrary: true
                            )

                        } label: {

                            recentNoteRow(note)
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
        .navigationTitle("NoteMaster AI")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - 학습 현황 카드

    private func statCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.title)
                .fontWeight(.bold)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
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

    // MARK: - 최근 학습 자료 디자인

    private func recentNoteRow(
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

            VStack(alignment: .leading, spacing: 6) {

                Text(note.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(note.ocrText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text(
                    note.createdAt.formatted(
                        date: .abbreviated,
                        time: .omitted
                    )
                )
                .font(.caption2)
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
            RoundedRectangle(cornerRadius: 16)
        )
    }
}

