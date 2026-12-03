
import SwiftUI
import SwiftData

// MARK: - 일일 학습 목표 화면

struct StudyGoalView: View {

    // MARK: - SwiftData 연결

    @Environment(\.modelContext)
    private var modelContext

    @Query(
        sort: \StudyGoalData.createdAt,
        order: .forward
    )
    private var savedGoals: [StudyGoalData]

    @Query(
        sort: \QuizHistoryData.completedAt,
        order: .reverse
    )
    private var quizHistories: [QuizHistoryData]

    // MARK: - 목표 설정 상태

    @State private var selectedGoal: Int = 3
    @State private var hasLoadedGoal = false
    @State private var showSaveAlert = false
    @State private var saveErrorMessage: String?

    private let calendar = Calendar.current

    // MARK: - 저장된 학습 목표

    private var currentGoal: StudyGoalData? {
        savedGoals.first
    }

    // MARK: - 현재 목표 횟수

    private var dailyGoal: Int {
        max(1, currentGoal?.dailyQuizGoal ?? 3)
    }

    // MARK: - 오늘 완료한 퀴즈 횟수

    private var todayQuizCount: Int {

        quizHistories.filter { history in

            calendar.isDateInToday(
                history.completedAt
            )
        }
        .count
    }

    // MARK: - 목표 달성률

    private var progressRate: Double {

        guard dailyGoal > 0 else {
            return 0
        }

        return min(
            Double(todayQuizCount)
            / Double(dailyGoal),
            1.0
        )
    }

    // MARK: - 목표 달성 퍼센트

    private var progressPercentage: Int {
        Int(progressRate * 100)
    }

    // MARK: - 남은 퀴즈 횟수

    private var remainingQuizCount: Int {
        max(dailyGoal - todayQuizCount, 0)
    }

    // MARK: - 목표 달성 여부

    private var isGoalCompleted: Bool {
        todayQuizCount >= dailyGoal
    }

    // MARK: - 화면 구성

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                headerSection

                goalSettingSection

                progressSection

                todaySummarySection
            }
            .padding()
        }
        .background(
            Color(uiColor: .systemGroupedBackground)
        )
        .navigationTitle("일일 학습 목표")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadSavedGoal()
        }
        .onChange(of: dailyGoal) { _, newValue in

            // 저장된 목표가 바뀌면 설정 화면에도 반영
            selectedGoal = min(max(newValue, 1), 20)
        }
        .alert(
            "학습 목표 저장",
            isPresented: $showSaveAlert
        ) {

            Button("확인", role: .cancel) {}

        } message: {

            Text("하루 학습 목표가 저장되었습니다.")
        }
        .alert(
            "저장 오류",
            isPresented: Binding(
                get: { saveErrorMessage != nil },
                set: { if !$0 { saveErrorMessage = nil } }
            )
        ) {

            Button("확인", role: .cancel) {
                saveErrorMessage = nil
            }

        } message: {

            Text(saveErrorMessage ?? "")
        }
    }

    // MARK: - 상단 소개 카드

    private var headerSection: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Label(
                "오늘의 학습 목표",
                systemImage: "target"
            )
            .font(.headline)
            .foregroundStyle(.indigo)

            Text("꾸준한 학습 습관 만들기")
                .font(.title2)
                .fontWeight(.bold)

            Text(
                "하루에 완료할 AI 퀴즈 횟수를 설정하고 학습 진행 상황을 확인하세요."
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

    // MARK: - 목표 설정 영역

    private var goalSettingSection: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "하루 목표 설정",
                systemImage: "slider.horizontal.3"
            )
            .font(.headline)

            Text(
                "하루에 몇 번의 AI 퀴즈를 완료할지 선택하세요."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            HStack(spacing: 20) {

                Button {

                    if selectedGoal > 1 {
                        selectedGoal -= 1
                    }

                } label: {

                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(
                            selectedGoal > 1
                            ? Color.indigo
                            : Color.gray
                        )
                }
                .disabled(selectedGoal <= 1)

                Spacer()

                VStack(spacing: 8) {

                    Text("\(selectedGoal)회")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(.indigo)

                    Text("하루 목표 퀴즈 횟수")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {

                    if selectedGoal < 20 {
                        selectedGoal += 1
                    }

                } label: {

                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(
                            selectedGoal < 20
                            ? Color.indigo
                            : Color.gray
                        )
                }
                .disabled(selectedGoal >= 20)
            }
            .padding(.vertical, 12)

            Button {
                saveGoal()
            } label: {

                HStack {

                    Image(systemName: "checkmark.circle.fill")

                    Text("학습 목표 저장하기")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.indigo)
            .disabled(
                selectedGoal == dailyGoal
                && currentGoal != nil
            )

            Text("목표는 1회부터 20회까지 설정할 수 있습니다.")
                .font(.caption2)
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

    // MARK: - 오늘의 달성률

    private var progressSection: some View {

        VStack(
            alignment: .leading,
            spacing: 18
        ) {

            Label(
                "오늘의 학습 달성률",
                systemImage: "chart.bar.fill"
            )
            .font(.headline)

            HStack {

                VStack(
                    alignment: .leading,
                    spacing: 6
                ) {

                    Text("\(progressPercentage)%")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(
                            isGoalCompleted
                            ? Color.green
                            : Color.indigo
                        )

                    Text("현재 달성률")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(
                    alignment: .trailing,
                    spacing: 6
                ) {

                    Text("\(todayQuizCount) / \(dailyGoal)회")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text("완료 / 목표")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: progressRate)
                .tint(
                    isGoalCompleted
                    ? .green
                    : .indigo
                )
                .scaleEffect(
                    x: 1,
                    y: 2,
                    anchor: .center
                )

            if isGoalCompleted {

                Label(
                    "오늘의 학습 목표를 달성했습니다!",
                    systemImage: "checkmark.seal.fill"
                )
                .foregroundStyle(.green)
                .font(.subheadline)
                .fontWeight(.semibold)

            } else {

                Label(
                    "목표까지 \(remainingQuizCount)회 남았습니다.",
                    systemImage: "lightbulb.fill"
                )
                .foregroundStyle(.orange)
                .font(.subheadline)
            }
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

    // MARK: - 오늘의 학습 요약

    private var todaySummarySection: some View {

        VStack(
            alignment: .leading,
            spacing: 14
        ) {

            Label(
                "오늘의 학습 요약",
                systemImage: "calendar.badge.clock"
            )
            .font(.headline)

            HStack(spacing: 12) {

                summaryCard(
                    title: "완료한 퀴즈",
                    value: "\(todayQuizCount)회",
                    icon: "checkmark.circle.fill",
                    color: .blue
                )

                summaryCard(
                    title: "남은 목표",
                    value: "\(remainingQuizCount)회",
                    icon: "flag.fill",
                    color: .orange
                )
            }

            Text(
                "퀴즈를 완료하면 오늘의 학습 횟수가 자동으로 반영됩니다."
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

    // MARK: - 요약 카드

    private func summaryCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: icon)
                .font(.title2)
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

    // MARK: - 저장된 목표 불러오기

    private func loadSavedGoal() {

        guard !hasLoadedGoal else {
            return
        }

        selectedGoal = min(max(dailyGoal, 1), 20)
        hasLoadedGoal = true
    }

    // MARK: - 학습 목표 저장

    private func saveGoal() {

        let newGoal = min(max(selectedGoal, 1), 20)

        if let goal = currentGoal {

            goal.dailyQuizGoal = newGoal
            goal.updatedAt = Date()

        } else {

            let newGoalData = StudyGoalData(
                dailyQuizGoal: newGoal
            )

            modelContext.insert(newGoalData)
        }

        do {

            try modelContext.save()
            showSaveAlert = true

        } catch {

            saveErrorMessage = "학습 목표 저장에 실패했습니다: \(error.localizedDescription)"
        }
    }
}

