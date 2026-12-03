
import Foundation
import SwiftData

// MARK: - AI 오답노트 데이터 모델

@Model
final class WrongAnswerData {

    // MARK: - 기본 정보

    // 오답 기록의 고유 ID
    var id: UUID

    // 오답이 발생한 퀴즈 기록의 ID
    var quizHistoryID: UUID

    // 퀴즈 제목
    var quizTitle: String

    // 문제 난이도
    var difficulty: String

    // 원래 문제 번호
    var questionID: Int

    // MARK: - 문제 정보

    // 문제 내용
    var question: String

    // 4지선다 보기(JSON 문자열)
    var optionsJSON: String

    // 정답 번호 (0~3)
    var correctAnswer: Int

    // 사용자가 선택한 오답 번호
    var selectedAnswer: Int

    // AI 정답 해설
    var explanation: String

    // MARK: - 복습 관리

    // 오답이 저장된 날짜
    var createdAt: Date

    // 복습 완료 여부
    var isReviewed: Bool

    // 마지막 복습 날짜
    var reviewedAt: Date?

    // MARK: - 초기화

    init(
        quizHistoryID: UUID,
        quizTitle: String,
        difficulty: String,
        questionID: Int,
        question: String,
        optionsJSON: String,
        correctAnswer: Int,
        selectedAnswer: Int,
        explanation: String
    ) {

        self.id = UUID()

        self.quizHistoryID = quizHistoryID

        self.quizTitle = quizTitle

        self.difficulty = difficulty

        self.questionID = questionID

        self.question = question

        self.optionsJSON = optionsJSON

        self.correctAnswer = correctAnswer

        self.selectedAnswer = selectedAnswer

        self.explanation = explanation

        self.createdAt = Date()

        self.isReviewed = false

        self.reviewedAt = nil
    }
}
