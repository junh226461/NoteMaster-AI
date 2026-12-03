
import SwiftUI
import SwiftData

// MARK: - 날짜별 학습 데이터

private struct StreakDayData: Identifiable {

    let date: Date
    let hasStudied: Bool

    var id: Date {
        date
    }
}

// MARK: - 연속 학습 일수 분석 화면

struct StudyStreakView: View {

    // MARK: - SwiftData 퀴즈 기록 연결

    @Query(
        sort: \QuizHistoryData.completedAt,
        order: .reverse
    )
    private var quizHistories: [QuizHistoryData]

    // MARK: - 날짜 계산

    private let calendar = Calendar.current

    // MARK: - 학습한 날짜 목록

    private var studiedDates: Set<Date> {

        Set(
            quizHistories.map { history in

                calendar.startOfDay(
                    for: history.completedAt
                )
            }
        )
    }

    // MARK: - 총 학습 일수

    private var totalStudyDays: Int {
        studiedDates.count
    }

    // MARK: - 오늘 학습 여부

    private var studiedToday: Bool {

        studiedDates.contains(
            calendar.startOfDay(for: Date())
        )
    }

    // MARK: - 현재 연속 학습 일수

    private var currentStreak: Int {

        let today = calendar.startOfDay(for: Date())

        // 오늘 학습했으면 오늘부터 계산
        // 아직 학습하지 않았으면 어제부터 계산

        let startingDate: Date

        if studiedDates.contains(today) {

            startingDate = today

        } else {

            guard let yesterday = calendar.date(
                byAdding: .day,
                value: -1,
                to: today
            ) else {
                return 0
            }

            startingDate = yesterday
        }

        var streak = 0
        var currentDate = startingDate

        while studiedDates.contains(currentDate) {

            streak += 1

            guard let previousDate = calendar.date(
                byAdding: .day,
                value: -1,
                to: currentDate
            ) else {
                break
            }

            currentDate = previousDate
        }

        return streak
    }

    // MARK: - 최장 연속 학습 일수

    private var longestStreak: Int {

        let sortedDates = studiedDates.sorted()

        guard !sortedDates.isEmpty else {
            return 0
        }

        var longest = 1
        var current = 1

        for index in 1..<sortedDates.count {

            let previousDate = sortedDates[index - 1]
            let currentDate = sortedDates[index]

            // 이전 날짜의 다음 날인지 확인
            let nextDay = calendar.date(
                byAdding: .day,
                value: 1,
                to: previousDate
            )

            if nextDay == currentDate {

                current += 1

            } else {

                current = 1
            }

            longest = max(longest, current)
        }

        return longest
    }

    // MARK: - 최근 7일 학습 기록

    private var recentSevenDays: [StreakDayData] {

        let today = calendar.startOfDay(for: Date())

        var result: [StreakDayData] = []

        for offset in (0..<7).reversed() {

            guard let date = calendar.date(
                byAdding: .day,
                value: -offset,
                to: today
            ) else {
                continue
            }

            result.append(
                StreakDayData(
                    date: date,
                    hasStudied: studiedDates.contains(date)
                )
            )
        }

        return result
    }

    // MARK: - 최근 7일 학습 일수

    private var recentStudyDays: Int {

        recentSevenDays.filter {
            $0.hasStudied
        }
        .count
    }

    // MARK: - 학습 습관 메시지

    private var streakMessage: String {

        if currentStreak >= 30 {

            return "대단해요! 30일 이상 꾸준히 학습하고 있습니다. 훌륭한 학습 습관을 유지하고 있어요."

        } else if currentStreak >= 14 {

            return "2주 이상 연속 학습 중입니다! 지금처럼 꾸준히 공부해 보세요."

        } else if currentStreak >= 7 {

            return "일주일 이상 연속 학습 중입니다! 좋은 학습 습관이 만들어지고 있어요."

        } else if currentStreak >= 3 {

            return "꾸준히 학습하고 있네요! 연속 학습 기록을 계속 늘려보세요."

        } else if currentStreak >= 1 {

            return "좋은 시작이에요! 내일도 AI 퀴즈를 완료해 연속 학습 기록을 이어가 보세요."

        } else {

            return "AI 퀴즈를 완료하고 새로운 연속 학습 기록을 시작해 보세요."
        }
    }

    // MARK: - 화면 구성

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                headerSection

                streakStatisticsSection

                weeklyActivitySection

                motivationSection
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("연속 학습 기록")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 상단 소개 카드

    private var headerSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "연속 학습 챌린지",
                systemImage: "flame.fill"
            )
            .font(.headline)
            .foregroundStyle(.orange)

            Text("매일 조금씩, 꾸준하게!")
                .font(.title2)
                .fontWeight(.bold)

            Text(
                "AI 퀴즈 학습 기록을 분석해 연속 학습 일수와 학습 습관을 확인하세요."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color.orange.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 연속 학습 통계

    private var streakStatisticsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "나의 연속 학습 기록",
                systemImage: "chart.bar.fill"
            )
            .font(.headline)

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {

                streakCard(
                    title: "현재 연속 학습",
                    value: "\(currentStreak)일",
                    icon: "flame.fill",
                    color: .orange
                )

                streakCard(
                    title: "최장 연속 학습",
                    value: "\(longestStreak)일",
                    icon: "trophy.fill",
                    color: .yellow
                )

                streakCard(
                    title: "총 학습 일수",
                    value: "\(totalStudyDays)일",
                    icon: "calendar",
                    color: .indigo
                )

                streakCard(
                    title: "최근 7일 학습",
                    value: "\(recentStudyDays)일",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
            }
        }
    }

    // MARK: - 연속 학습 통계 카드

    private func streakCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            HStack {

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Image(systemName: icon)
                    .foregroundStyle(color)
            }

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - 최근 7일 학습 현황

    private var weeklyActivitySection: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "최근 7일 학습 현황",
                systemImage: "calendar"
            )
            .font(.headline)

            HStack(spacing: 8) {

                ForEach(recentSevenDays) { day in

                    VStack(spacing: 10) {

                        Text(
                            day.date,
                            format: .dateTime.weekday(.abbreviated)
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        Image(
                            systemName: day.hasStudied
                                ? "checkmark.circle.fill"
                                : "circle"
                        )
                        .font(.title2)
                        .foregroundStyle(
                            day.hasStudied
                                ? Color.green
                                : Color.gray
                        )

                        Text(
                            day.date,
                            format: .dateTime.day()
                        )
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            Divider()

            HStack {

                Label(
                    "학습 완료",
                    systemImage: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)

                Spacer()

                Text("\(recentStudyDays) / 7일")
                    .fontWeight(.semibold)
            }
            .font(.subheadline)

            Text(
                "하루에 AI 퀴즈를 1회 이상 완료하면 학습한 날짜로 기록됩니다."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 학습 동기부여 메시지

    private var motivationSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "학습 습관 분석",
                systemImage: "sparkles"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text(streakMessage)
                .font(.subheadline)

            if studiedToday {

                Label(
                    "오늘의 학습을 완료했습니다!",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.green)

            } else {

                Label(
                    "오늘 AI 퀴즈를 완료해 보세요.",
                    systemImage: "lightbulb.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.orange)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color.indigo.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }
}

