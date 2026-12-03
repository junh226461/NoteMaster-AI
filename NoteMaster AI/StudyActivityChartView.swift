
import SwiftUI
import Charts

// MARK: - 학습 활동 그래프 기간

enum StudyActivityPeriod: String, CaseIterable {

    case week = "최근 7일"
    case month = "최근 30일"
    case all = "전체"
}

// MARK: - 날짜별 학습 활동 데이터

struct StudyActivityData: Identifiable {

    let date: Date
    let count: Int

    var id: Date {
        date
    }
}

// MARK: - 날짜별 학습 활동 그래프

struct StudyActivityChartView: View {

    // MARK: - 외부에서 전달받는 퀴즈 기록

    let quizHistories: [QuizHistoryData]

    // MARK: - 선택 기간

    let selectedPeriod: StudyActivityPeriod

    // MARK: - 날짜 계산

    private let calendar = Calendar.current

    // MARK: - 기간별 학습 활동 데이터

    private var activityData: [StudyActivityData] {

        switch selectedPeriod {

        case .week:
            return dailyActivity(days: 7)

        case .month:
            return dailyActivity(days: 30)

        case .all:
            return monthlyActivity()
        }
    }

    // MARK: - 선택 기간 총 퀴즈 횟수

    private var totalActivityCount: Int {

        activityData.reduce(0) {
            $0 + $1.count
        }
    }

    // MARK: - 하루 평균 학습 횟수

    private var averageActivity: Double {

        switch selectedPeriod {

        case .week:
            return Double(totalActivityCount) / 7.0

        case .month:
            return Double(totalActivityCount) / 30.0

        case .all:

            guard let firstDate = activityData.first?.date else {
                return 0
            }

            let startDate = calendar.startOfDay(
                for: firstDate
            )

            let endDate = calendar.startOfDay(
                for: Date()
            )

            let days = (
                calendar.dateComponents(
                    [.day],
                    from: startDate,
                    to: endDate
                ).day ?? 0
            ) + 1

            return Double(totalActivityCount)
                / Double(max(days, 1))
        }
    }

    // MARK: - 화면 구성

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "날짜별 학습 활동",
                systemImage: "chart.bar.fill"
            )
            .font(.headline)

            Text(
                selectedPeriod == .all
                    ? "월별 AI 퀴즈 풀이 횟수를 확인하세요."
                    : "날짜별 AI 퀴즈 풀이 횟수를 확인하세요."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            if activityData.isEmpty {

                ContentUnavailableView(
                    "학습 활동 기록이 없습니다",
                    systemImage: "chart.bar.xaxis",
                    description: Text(
                        "AI 퀴즈를 풀면 학습 활동이 표시됩니다."
                    )
                )

            } else {

                activityChart
            }

            Divider()

            activitySummary
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 막대그래프

    private var activityChart: some View {

        Chart(activityData) { activity in

            BarMark(
                x: .value(
                    "날짜",
                    activity.date,
                    unit: selectedPeriod == .all
                        ? .month
                        : .day
                ),
                y: .value(
                    "퀴즈 횟수",
                    activity.count
                )
            )
            .foregroundStyle(.indigo)
            .cornerRadius(4)
        }
        .chartYScale(
            domain: 0...max(
                (activityData.map(\.count).max() ?? 0) + 1,
                3
            )
        )
        .chartYAxis {

            AxisMarks(
                position: .leading,
                values: .automatic(
                    desiredCount: 4
                )
            ) { value in

                AxisGridLine()

                AxisValueLabel()
            }
        }
        .chartXAxis {

            AxisMarks(
                values: .automatic(
                    desiredCount:
                        selectedPeriod == .week ? 7 : 6
                )
            ) { value in

                AxisValueLabel(
                    format: selectedPeriod == .all
                        ? .dateTime.year().month()
                        : .dateTime.month().day()
                )
            }
        }
        .frame(height: 250)
    }

    // MARK: - 학습 활동 요약

    private var activitySummary: some View {

        HStack(spacing: 12) {

            summaryCard(
                title: "총 학습 횟수",
                value: "\(totalActivityCount)회",
                icon: "checklist",
                color: .indigo
            )

            summaryCard(
                title: "하루 평균",
                value: String(
                    format: "%.1f회",
                    averageActivity
                ),
                icon: "calendar",
                color: .blue
            )
        }
    }

    // MARK: - 요약 카드

    private func summaryCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 최근 N일 학습 데이터 생성

    private func dailyActivity(
        days: Int
    ) -> [StudyActivityData] {

        let today = calendar.startOfDay(
            for: Date()
        )

        var result: [StudyActivityData] = []

        for offset in (0..<days).reversed() {

            guard let date = calendar.date(
                byAdding: .day,
                value: -offset,
                to: today
            ) else {
                continue
            }

            let count = quizHistories.filter { history in

                calendar.isDate(
                    history.completedAt,
                    inSameDayAs: date
                )
            }.count

            result.append(
                StudyActivityData(
                    date: date,
                    count: count
                )
            )
        }

        return result
    }

    // MARK: - 전체 월별 학습 데이터 생성

    private func monthlyActivity() -> [StudyActivityData] {

        guard let firstHistory = quizHistories.min(
            by: {
                $0.completedAt < $1.completedAt
            }
        ) else {
            return []
        }

        let firstDate = calendar.date(
            from: calendar.dateComponents(
                [.year, .month],
                from: firstHistory.completedAt
            )
        ) ?? firstHistory.completedAt

        let currentMonth = calendar.date(
            from: calendar.dateComponents(
                [.year, .month],
                from: Date()
            )
        ) ?? Date()

        var result: [StudyActivityData] = []

        var currentDate = firstDate

        while currentDate <= currentMonth {

            let count = quizHistories.filter { history in

                calendar.isDate(
                    history.completedAt,
                    equalTo: currentDate,
                    toGranularity: .month
                )
            }.count

            result.append(
                StudyActivityData(
                    date: currentDate,
                    count: count
                )
            )

            guard let nextMonth = calendar.date(
                byAdding: .month,
                value: 1,
                to: currentDate
            ) else {
                break
            }

            currentDate = nextMonth
        }

        return result
    }
}

