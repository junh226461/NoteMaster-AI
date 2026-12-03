
import SwiftUI
import Charts

// MARK: - 정답률 그래프 데이터

private struct AccuracyChartData: Identifiable {

    let id: String
    let count: Int
}

// MARK: - AI 퀴즈 정답률 분석

struct QuizAccuracyAnalysisView: View {

    // MARK: - 전달받는 퀴즈 기록

    let quizHistories: [QuizHistoryData]

    // MARK: - 전체 문제 수

    private var totalQuestions: Int {

        quizHistories.reduce(0) {
            $0 + $1.totalCount
        }
    }

    // MARK: - 정답 수

    private var correctQuestions: Int {

        quizHistories.reduce(0) {
            $0 + $1.correctCount
        }
    }

    // MARK: - 오답 수

    private var wrongQuestions: Int {

        quizHistories.reduce(0) {
            $0 + $1.wrongCount
        }
    }

    // MARK: - 전체 정답률

    private var accuracyRate: Double {

        guard totalQuestions > 0 else {
            return 0
        }

        return Double(correctQuestions)
            / Double(totalQuestions)
            * 100
    }

    // MARK: - 그래프 데이터

    private var chartData: [AccuracyChartData] {

        [
            AccuracyChartData(
                id: "정답",
                count: correctQuestions
            ),
            AccuracyChartData(
                id: "오답",
                count: wrongQuestions
            )
        ]
    }

    // MARK: - 학습 성과 메시지

    private var performanceMessage: String {

        guard totalQuestions > 0 else {
            return "AI 퀴즈를 풀면 정답률과 학습 성과를 분석할 수 있습니다."
        }

        if accuracyRate >= 90 {

            return "매우 우수한 학습 성과입니다! 높은 정답률을 유지하고 있습니다. 어려운 문제에도 도전해 보세요."

        } else if accuracyRate >= 80 {

            return "좋은 학습 성과를 보이고 있습니다. 틀린 문제를 다시 복습하면 더욱 높은 정답률을 달성할 수 있습니다."

        } else if accuracyRate >= 60 {

            return "학습 내용에 대한 이해도가 점차 높아지고 있습니다. 오답노트를 활용해 부족한 부분을 복습해 보세요."

        } else {

            return "기초 개념부터 다시 복습해 보세요. AI 요약 내용을 확인한 후 퀴즈에 재도전하면 도움이 됩니다."
        }
    }

    // MARK: - 화면 구성

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: 20
        ) {

            Label(
                "AI 퀴즈 정답률 분석",
                systemImage: "target"
            )
            .font(.headline)

            Text(
                "선택한 기간에 완료한 퀴즈의 정답과 오답을 분석합니다."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            accuracySummarySection

            if totalQuestions > 0 {

                accuracyChartSection

            } else {

                ContentUnavailableView(
                    "분석할 퀴즈 기록이 없습니다",
                    systemImage: "chart.pie",
                    description: Text(
                        "AI 퀴즈를 완료하면 정답률 그래프가 표시됩니다."
                    )
                )
            }

            Divider()

            performanceSummarySection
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

    // MARK: - 정답률 통계 카드

    private var accuracySummarySection: some View {

        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {

            accuracyCard(
                title: "전체 문제",
                value: "\(totalQuestions)문제",
                icon: "list.clipboard",
                color: .indigo
            )

            accuracyCard(
                title: "정답",
                value: "\(correctQuestions)문제",
                icon: "checkmark.circle.fill",
                color: .green
            )

            accuracyCard(
                title: "오답",
                value: "\(wrongQuestions)문제",
                icon: "xmark.circle.fill",
                color: .orange
            )

            accuracyCard(
                title: "전체 정답률",
                value: String(
                    format: "%.1f%%",
                    accuracyRate
                ),
                icon: "target",
                color: .blue
            )
        }
    }

    // MARK: - 통계 카드 디자인

    private func accuracyCard(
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
                .font(.title3)
                .fontWeight(.bold)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - 정답률 도넛 그래프

    private var accuracyChartSection: some View {

        VStack(spacing: 18) {

            Chart(chartData) { item in

                SectorMark(
                    angle: .value(
                        "문제 수",
                        item.count
                    ),
                    innerRadius: .ratio(0.65),
                    angularInset: 2
                )
                .foregroundStyle(
                    by: .value(
                        "정답 여부",
                        item.id
                    )
                )
                .cornerRadius(5)
            }
            .chartForegroundStyleScale(
                domain: ["정답", "오답"],
                range: [
                    Color.green,
                    Color.orange
                ]
            )
            .chartLegend(
                position: .bottom,
                alignment: .center
            )
            .frame(height: 240)

            Text(
                String(
                    format: "전체 정답률 %.1f%%",
                    accuracyRate
                )
            )
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(.indigo)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 학습 성과 요약

    private var performanceSummarySection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "학습 성과 요약",
                systemImage: "sparkles"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text(performanceMessage)
                .font(.subheadline)
                .foregroundStyle(.primary)

            if totalQuestions > 0 {

                Text(
                    "총 \(totalQuestions)문제 중 \(correctQuestions)문제를 맞혔습니다."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.indigo.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }
}

