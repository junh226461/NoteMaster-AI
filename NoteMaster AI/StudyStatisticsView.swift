
import SwiftUI
import SwiftData
import Charts

// MARK: - 학습 통계 기간

private enum StatisticsPeriod: String, CaseIterable {

    case week = "최근 7일"
    case month = "최근 30일"
    case all = "전체"

    var startDate: Date? {

        let calendar = Calendar.current

        switch self {

        case .week:
            return calendar.date(
                byAdding: .day,
                value: -6,
                to: calendar.startOfDay(for: Date())
            )

        case .month:
            return calendar.date(
                byAdding: .day,
                value: -29,
                to: calendar.startOfDay(for: Date())
            )

        case .all:
            return nil
        }
    }
}

// MARK: - 학습 통계 화면

struct StudyStatisticsView: View {

    // MARK: - SwiftData 연결

    @Query(
        sort: \QuizHistoryData.completedAt,
        order: .reverse
    )
    private var quizHistories: [QuizHistoryData]

    @Query(
        sort: \WrongAnswerData.createdAt,
        order: .reverse
    )
    private var wrongAnswers: [WrongAnswerData]

    // MARK: - 선택한 통계 기간

    @State private var selectedPeriod: StatisticsPeriod = .week

    // MARK: - 학습 활동 그래프 기간 연결

    private var activityPeriod: StudyActivityPeriod {

        switch selectedPeriod {

        case .week:
            return .week

        case .month:
            return .month

        case .all:
            return .all
        }
    }

    // MARK: - 기간별 퀴즈 기록

    private var filteredHistories: [QuizHistoryData] {

        guard let startDate = selectedPeriod.startDate else {
            return quizHistories
        }

        let now = Date()

        return quizHistories.filter { history in

            history.completedAt >= startDate
            && history.completedAt <= now
        }
    }

    // MARK: - 퀴즈 통계

    private var totalQuizCount: Int {
        filteredHistories.count
    }

    private var averageScore: Int {

        guard !filteredHistories.isEmpty else {
            return 0
        }

        let total = filteredHistories.reduce(0) {
            $0 + $1.score
        }

        return Int(
            Double(total)
            / Double(filteredHistories.count)
        )
    }

    private var highestScore: Int {
        filteredHistories.map(\.score).max() ?? 0
    }

    // MARK: - 전체 오답 복습 통계

    private var totalWrongCount: Int {
        wrongAnswers.count
    }

    private var reviewedCount: Int {

        wrongAnswers.filter {
            $0.isReviewed
        }.count
    }

    private var needReviewCount: Int {

        wrongAnswers.filter {
            !$0.isReviewed
        }.count
    }

    private var reviewRate: Int {

        guard totalWrongCount > 0 else {
            return 0
        }

        return Int(
            Double(reviewedCount)
            / Double(totalWrongCount)
            * 100
        )
    }

    // MARK: - 최근 퀴즈 기록

    private var recentHistories: [QuizHistoryData] {

        Array(
            filteredHistories.prefix(5)
        )
    }

    // MARK: - 그래프용 퀴즈 기록

    private var chartHistories: [QuizHistoryData] {

        Array(
            filteredHistories.prefix(10).reversed()
        )
    }

    // MARK: - 화면 구성

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                // 상단 소개 카드
                headerCard

                // 분석 기간 선택
                periodSelectionSection

                // 주요 학습 통계
                statisticsSection

                // MARK: - AI 퀴즈 정답률 분석 (새로 추가)
                QuizAccuracyAnalysisView(
                    quizHistories: filteredHistories
                )

                // 퀴즈 점수 변화 그래프
                scoreChartSection

                // 날짜별 학습 활동 그래프
                StudyActivityChartView(
                    quizHistories: quizHistories,
                    selectedPeriod: activityPeriod
                )

                // 전체 오답 복습 현황
                reviewProgressSection

                // 최근 퀴즈 기록
                recentHistorySection
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("학습 통계")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 상단 소개 카드

    private var headerCard: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "AI 학습 분석",
                systemImage: "chart.bar.xaxis"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text("나의 학습 통계")
                .font(.title2)
                .fontWeight(.bold)

            Text(
                "기간별 퀴즈 성과와 오답 복습 진행률을 확인하세요."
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
            Color.indigo.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 기간 선택 영역

    private var periodSelectionSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "분석 기간",
                systemImage: "calendar"
            )
            .font(.headline)

            Picker(
                "분석 기간",
                selection: $selectedPeriod
            ) {

                ForEach(
                    StatisticsPeriod.allCases,
                    id: \.self
                ) { period in

                    Text(period.rawValue)
                        .tag(period)
                }
            }
            .pickerStyle(.segmented)

            Text(
                "\(selectedPeriod.rawValue) 동안의 퀴즈 기록을 분석합니다."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 주요 학습 통계

    private var statisticsSection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Text("학습 성과 요약")
                .font(.headline)

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {

                statisticCard(
                    title: "퀴즈 횟수",
                    value: "\(totalQuizCount)회",
                    icon: "list.clipboard.fill",
                    color: .indigo
                )

                statisticCard(
                    title: "평균 점수",
                    value: "\(averageScore)점",
                    icon: "chart.bar.fill",
                    color: .blue
                )

                statisticCard(
                    title: "최고 점수",
                    value: "\(highestScore)점",
                    icon: "trophy.fill",
                    color: .orange
                )

                statisticCard(
                    title: "전체 복습 완료율",
                    value: "\(reviewRate)%",
                    icon: "checkmark.seal.fill",
                    color: .green
                )
            }
        }
    }

    // MARK: - 통계 카드

    private func statisticCard(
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
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Image(systemName: icon)
                    .foregroundStyle(color)
            }

            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }

    // MARK: - 퀴즈 점수 변화 그래프

    private var scoreChartSection: some View {

        VStack(
            alignment: .leading,
            spacing: 16
        ) {

            Label(
                "퀴즈 점수 변화",
                systemImage: "chart.xyaxis.line"
            )
            .font(.headline)

            if chartHistories.isEmpty {

                ContentUnavailableView(
                    "선택한 기간의 퀴즈 기록이 없습니다",
                    systemImage: "chart.line.uptrend.xyaxis",
                    description: Text(
                        "다른 기간을 선택하거나 AI 퀴즈를 풀어보세요."
                    )
                )

            } else {

                Chart {

                    ForEach(
                        Array(chartHistories.enumerated()),
                        id: \.element.id
                    ) { index, history in

                        LineMark(
                            x: .value(
                                "퀴즈 순서",
                                index + 1
                            ),
                            y: .value(
                                "점수",
                                history.score
                            )
                        )
                        .foregroundStyle(.indigo)
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value(
                                "퀴즈 순서",
                                index + 1
                            ),
                            y: .value(
                                "점수",
                                history.score
                            )
                        )
                        .foregroundStyle(.indigo)
                        .symbolSize(70)
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis {

                    AxisMarks(
                        position: .leading,
                        values: [0, 25, 50, 75, 100]
                    )
                }
                .frame(height: 240)

                Text(
                    "선택한 기간의 최근 최대 10개 퀴즈 점수를 표시합니다."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 오답 복습 현황

    private var reviewProgressSection: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "전체 오답 복습 현황",
                systemImage: "book.closed.fill"
            )
            .font(.headline)

            HStack {

                Text("복습 완료율")
                    .font(.subheadline)

                Spacer()

                Text("\(reviewRate)%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.green)
            }

            ProgressView(
                value: Double(reviewedCount),
                total: Double(max(totalWrongCount, 1))
            )
            .tint(.green)

            HStack(spacing: 12) {

                reviewCountCard(
                    title: "복습 완료",
                    value: reviewedCount,
                    icon: "checkmark.circle.fill",
                    color: .green
                )

                reviewCountCard(
                    title: "복습 필요",
                    value: needReviewCount,
                    icon: "clock.fill",
                    color: .orange
                )
            }

            Text(
                "전체 오답 \(totalWrongCount)개 중 \(reviewedCount)개를 복습 완료했습니다."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(
                "오답 복습 통계는 선택한 기간과 관계없이 전체 누적 기록을 기준으로 표시됩니다."
            )
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 복습 통계 카드

    private func reviewCountCard(
        title: String,
        value: Int,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text("\(value)개")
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

    // MARK: - 최근 퀴즈 기록

    private var recentHistorySection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "최근 퀴즈 기록",
                systemImage: "clock.fill"
            )
            .font(.headline)

            if recentHistories.isEmpty {

                Text(
                    "선택한 기간에 저장된 퀴즈 기록이 없습니다."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(
                    maxWidth: .infinity,
                    alignment: .center
                )
                .padding(24)

            } else {

                ForEach(recentHistories) { history in

                    NavigationLink {

                        QuizHistoryDetailView(
                            history: history
                        )

                    } label: {

                        HStack(spacing: 12) {

                            Image(
                                systemName: "doc.text.fill"
                            )
                            .font(.title3)
                            .foregroundStyle(.indigo)
                            .frame(width: 40, height: 40)
                            .background(
                                Color.indigo.opacity(0.1)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 10)
                            )

                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {

                                Text(history.title)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)

                                Text(
                                    history.completedAt,
                                    format: .dateTime
                                        .year()
                                        .month()
                                        .day()
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(history.score)점")
                                .font(.headline)
                                .foregroundStyle(
                                    scoreColor(history.score)
                                )

                            Image(
                                systemName: "chevron.right"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)

                    if history.id != recentHistories.last?.id {
                        Divider()
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            Color(
                uiColor: .secondarySystemGroupedBackground
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - 점수별 색상

    private func scoreColor(
        _ score: Int
    ) -> Color {

        if score >= 80 {
            return .green
        }

        if score >= 60 {
            return .orange
        }

        return .red
    }
}

