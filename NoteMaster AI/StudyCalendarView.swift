
import SwiftUI
import SwiftData

// MARK: - 학습 캘린더 및 목표 달성 분석

struct StudyCalendarView: View {

    // MARK: - SwiftData 퀴즈 기록

    @Query(
        sort: \QuizHistoryData.completedAt,
        order: .reverse
    )
    private var quizHistories: [QuizHistoryData]

    // MARK: - SwiftData 일일 학습 목표

    @Query(
        sort: \StudyGoalData.createdAt,
        order: .forward
    )
    private var savedGoals: [StudyGoalData]

    // MARK: - 날짜 상태

    @State private var displayedMonth = Date()
    @State private var selectedDate = Date()

    private let calendar = Calendar.current

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 6),
        count: 7
    )

    // MARK: - 현재 설정된 일일 학습 목표

    private var dailyGoal: Int {

        max(
            1,
            savedGoals.first?.dailyQuizGoal ?? 3
        )
    }

    // MARK: - 표시 중인 월의 시작 날짜

    private var monthStart: Date {

        calendar.date(
            from: calendar.dateComponents(
                [.year, .month],
                from: displayedMonth
            )
        ) ?? displayedMonth
    }

    // MARK: - 표시 중인 월의 날짜 수

    private var numberOfDays: Int {

        calendar.range(
            of: .day,
            in: .month,
            for: monthStart
        )?.count ?? 30
    }

    // MARK: - 달력 앞의 빈칸 수

    private var leadingEmptyDays: Int {

        let weekday = calendar.component(
            .weekday,
            from: monthStart
        )

        return (
            weekday - calendar.firstWeekday + 7
        ) % 7
    }

    // MARK: - 요일 이름

    private var weekdaySymbols: [String] {

        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1

        return (0..<7).map { index in
            symbols[(start + index) % 7]
        }
    }

    // MARK: - 날짜별 퀴즈 기록

    private var historiesByDate: [Date: [QuizHistoryData]] {

        Dictionary(
            grouping: quizHistories
        ) { history in

            calendar.startOfDay(
                for: history.completedAt
            )
        }
    }

    // MARK: - 날짜별 퀴즈 완료 횟수

    private func quizCount(
        on date: Date
    ) -> Int {

        let day = calendar.startOfDay(for: date)

        return historiesByDate[day]?.count ?? 0
    }

    // MARK: - 날짜별 목표 달성 여부

    private func isGoalCompleted(
        on date: Date
    ) -> Bool {

        quizCount(on: date) >= dailyGoal
    }

    // MARK: - 선택한 날짜의 퀴즈 기록

    private var selectedHistories: [QuizHistoryData] {

        let day = calendar.startOfDay(
            for: selectedDate
        )

        return historiesByDate[day] ?? []
    }

    // MARK: - 선택한 날짜의 퀴즈 완료 횟수

    private var selectedQuizCount: Int {

        selectedHistories.count
    }

    // MARK: - 선택한 날짜의 목표 달성률

    private var selectedProgress: Double {

        min(
            Double(selectedQuizCount) / Double(dailyGoal),
            1.0
        )
    }

    private var selectedProgressPercentage: Int {

        Int(selectedProgress * 100)
    }

    // MARK: - 목표까지 남은 퀴즈 수

    private var remainingQuizCount: Int {

        max(
            dailyGoal - selectedQuizCount,
            0
        )
    }

    // MARK: - 선택한 월의 퀴즈 기록

    private var monthlyHistories: [QuizHistoryData] {

        quizHistories.filter { history in

            calendar.isDate(
                history.completedAt,
                equalTo: monthStart,
                toGranularity: .month
            )
        }
    }

    // MARK: - 이번 달 학습 일수

    private var monthlyStudyDays: Int {

        Set(
            monthlyHistories.map {
                calendar.startOfDay(
                    for: $0.completedAt
                )
            }
        ).count
    }

    // MARK: - 이번 달 퀴즈 완료 횟수

    private var monthlyQuizCount: Int {

        monthlyHistories.count
    }

    // MARK: - 이번 달 평균 점수

    private var monthlyAverageScore: Int {

        guard !monthlyHistories.isEmpty else {
            return 0
        }

        let total = monthlyHistories.reduce(0) {
            $0 + $1.score
        }

        return Int(
            Double(total) /
            Double(monthlyHistories.count)
        )
    }

    // MARK: - 이번 달 목표 달성 일수

    private var monthlyGoalCompletedDays: Int {

        let studiedDates = Set(
            monthlyHistories.map {
                calendar.startOfDay(
                    for: $0.completedAt
                )
            }
        )

        return studiedDates.filter { date in
            isGoalCompleted(on: date)
        }.count
    }

    // MARK: - 화면 구성

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                headerSection

                monthlySummarySection

                calendarSection

                selectedGoalSection

                selectedDateSection
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("학습 캘린더")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 상단 소개

    private var headerSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "나의 학습 캘린더",
                systemImage: "calendar"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text("매일의 학습 목표를 확인하세요")
                .font(.title2)
                .fontWeight(.bold)

            Text(
                "AI 퀴즈 학습 기록과 일일 목표 달성 현황을 날짜별로 확인할 수 있습니다."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Label(
                "현재 일일 목표: \(dailyGoal)회",
                systemImage: "target"
            )
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.green)
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color.indigo.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 월별 학습 요약

    private var monthlySummarySection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "월별 학습 요약",
                systemImage: "chart.bar.fill"
            )
            .font(.headline)

            HStack(spacing: 10) {

                summaryCard(
                    title: "학습 일수",
                    value: "\(monthlyStudyDays)일",
                    icon: "calendar.badge.checkmark",
                    color: .green
                )

                summaryCard(
                    title: "완료 퀴즈",
                    value: "\(monthlyQuizCount)회",
                    icon: "checkmark.circle.fill",
                    color: .indigo
                )

                summaryCard(
                    title: "평균 점수",
                    value: "\(monthlyAverageScore)점",
                    icon: "star.fill",
                    color: .orange
                )
            }

            HStack {

                Label(
                    "목표 달성 일수",
                    systemImage: "target"
                )
                .foregroundStyle(.green)

                Spacer()

                Text("\(monthlyGoalCompletedDays)일")
                    .fontWeight(.bold)
            }
            .font(.subheadline)
            .padding(16)
            .background(
                Color(uiColor: .secondarySystemGroupedBackground)
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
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
                .font(.headline)
                .fontWeight(.bold)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 캘린더 영역

    private var calendarSection: some View {

        VStack(spacing: 20) {

            // MARK: 월 이동

            HStack {

                Button {
                    changeMonth(by: -1)
                } label: {

                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(.indigo)
                        .frame(width: 36, height: 36)
                }

                Spacer()

                Text(
                    monthStart.formatted(
                        .dateTime.year().month(.wide)
                    )
                )
                .font(.headline)

                Spacer()

                Button {
                    changeMonth(by: 1)
                } label: {

                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .foregroundStyle(.indigo)
                        .frame(width: 36, height: 36)
                }
            }

            // MARK: 요일 표시

            LazyVGrid(
                columns: columns,
                spacing: 12
            ) {

                ForEach(
                    Array(weekdaySymbols.enumerated()),
                    id: \.offset
                ) { _, symbol in

                    Text(symbol)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // MARK: 날짜 표시

            LazyVGrid(
                columns: columns,
                spacing: 10
            ) {

                ForEach(
                    0..<(leadingEmptyDays + numberOfDays),
                    id: \.self
                ) { index in

                    if index < leadingEmptyDays {

                        Color.clear
                            .frame(height: 52)

                    } else {

                        let day = index - leadingEmptyDays + 1

                        if let date = dateForDay(day) {

                            calendarDayCell(date)

                        } else {

                            Color.clear
                                .frame(height: 52)
                        }
                    }
                }
            }

            // MARK: 달력 색상 설명

            VStack(alignment: .leading, spacing: 10) {

                HStack(spacing: 8) {

                    Circle()
                        .fill(.green)
                        .frame(width: 9, height: 9)

                    Text("목표 달성")
                        .font(.caption)

                    Spacer()

                    Circle()
                        .fill(.orange)
                        .frame(width: 9, height: 9)

                    Text("일부 진행")
                        .font(.caption)
                }

                HStack(spacing: 8) {

                    Circle()
                        .fill(.gray.opacity(0.4))
                        .frame(width: 9, height: 9)

                    Text("학습 없음")
                        .font(.caption)
                }
            }
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 날짜 셀

    private func calendarDayCell(
        _ date: Date
    ) -> some View {

        let day = calendar.component(
            .day,
            from: date
        )

        let quizCount = quizCount(on: date)

        let isSelected = calendar.isDate(
            date,
            inSameDayAs: selectedDate
        )

        let isToday = calendar.isDateInToday(date)

        let statusColor: Color = {

            if quizCount >= dailyGoal {
                return .green
            }

            if quizCount > 0 {
                return .orange
            }

            return .gray.opacity(0.4)
        }()

        return Button {

            selectedDate = date

        } label: {

            VStack(spacing: 6) {

                Text("\(day)")
                    .font(.subheadline)
                    .fontWeight(
                        isSelected ? .bold : .regular
                    )
                    .foregroundStyle(
                        isSelected
                            ? Color.indigo
                            : Color.primary
                    )

                Circle()
                    .fill(statusColor)
                    .frame(width: 7, height: 7)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                isSelected
                    ? Color.indigo.opacity(0.12)
                    : Color.clear
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )
            .overlay {

                if isSelected {

                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            Color.indigo,
                            lineWidth: 1.5
                        )

                } else if isToday {

                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            Color.gray.opacity(0.35),
                            lineWidth: 1
                        )
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 선택 날짜 목표 달성 현황

    private var selectedGoalSection: some View {

        VStack(
            alignment: .leading,
            spacing: 16
        ) {

            Label(
                "선택한 날짜의 학습 목표",
                systemImage: "target"
            )
            .font(.headline)

            Text(
                selectedDate.formatted(
                    .dateTime.year().month().day()
                )
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack(alignment: .firstTextBaseline) {

                Text("\(selectedQuizCount) / \(dailyGoal)회")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                Text("\(selectedProgressPercentage)%")
                    .font(.headline)
                    .foregroundStyle(
                        selectedProgress >= 1
                            ? Color.green
                            : Color.orange
                    )
            }

            ProgressView(value: selectedProgress)
                .tint(
                    selectedProgress >= 1
                        ? .green
                        : .orange
                )

            if selectedQuizCount >= dailyGoal {

                Label(
                    "일일 학습 목표를 달성했습니다!",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.green)

            } else if selectedQuizCount > 0 {

                Label(
                    "목표까지 퀴즈 \(remainingQuizCount)회 남았습니다.",
                    systemImage: "flame.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.orange)

            } else {

                Label(
                    "이 날짜에는 완료한 퀴즈가 없습니다.",
                    systemImage: "info.circle"
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Text(
                "현재 설정된 일일 목표를 기준으로 계산됩니다."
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

    // MARK: - 선택 날짜 퀴즈 기록

    private var selectedDateSection: some View {

        VStack(
            alignment: .leading,
            spacing: 16
        ) {

            Label(
                selectedDate.formatted(
                    .dateTime.month().day()
                ) + " 학습 기록",
                systemImage: "list.bullet.rectangle"
            )
            .font(.headline)

            if selectedHistories.isEmpty {

                ContentUnavailableView(
                    "학습 기록이 없습니다",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text(
                        "선택한 날짜에 완료한 AI 퀴즈가 없습니다."
                    )
                )

            } else {

                Text(
                    "총 \(selectedHistories.count)개의 AI 퀴즈를 완료했습니다."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)

                ForEach(selectedHistories) { history in

                    HStack(spacing: 12) {

                        Image(
                            systemName: "checkmark.circle.fill"
                        )
                        .foregroundStyle(.green)
                        .font(.title2)

                        VStack(
                            alignment: .leading,
                            spacing: 6
                        ) {

                            Text(history.title)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .lineLimit(2)

                            Text(
                                history.completedAt.formatted(
                                    date: .omitted,
                                    time: .shortened
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("\(history.score)점")
                            .font(.headline)
                            .foregroundStyle(.indigo)
                    }
                    .padding(14)
                    .background(
                        Color(uiColor: .systemGroupedBackground)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
            }
        }
        .padding(16)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            Color(uiColor: .secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 특정 날짜 생성

    private func dateForDay(
        _ day: Int
    ) -> Date? {

        calendar.date(
            byAdding: .day,
            value: day - 1,
            to: monthStart
        )
    }

    // MARK: - 이전 / 다음 달 이동

    private func changeMonth(
        by offset: Int
    ) {

        guard let newMonth = calendar.date(
            byAdding: .month,
            value: offset,
            to: monthStart
        ) else {
            return
        }

        displayedMonth = newMonth
        selectedDate = newMonth
    }
}

