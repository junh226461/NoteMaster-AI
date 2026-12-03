
import Foundation
import SwiftData

// MARK: - 일일 학습 목표 데이터 모델

@Model
final class StudyGoalData {

    // 고유 식별자
    var id: UUID

    // 하루 목표 퀴즈 횟수
    var dailyQuizGoal: Int

    // 목표 생성 날짜
    var createdAt: Date

    // 마지막 수정 날짜
    var updatedAt: Date

    init(
        dailyQuizGoal: Int = 3
    ) {

        self.id = UUID()
        self.dailyQuizGoal = dailyQuizGoal
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

