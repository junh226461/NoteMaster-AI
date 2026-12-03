
import Foundation
import SwiftData

// MARK: - AI 퀴즈 학습 기록 모델

@Model
final class QuizHistoryData {

    // MARK: - 기본 정보

    // 학습 기록 고유 식별자
    var id: UUID

    // 퀴즈 제목
    var title: String

    // 문제 난이도 (easy, normal, hard)
    var difficulty: String

    // 퀴즈를 완료한 날짜
    var completedAt: Date

    // MARK: - 퀴즈 결과

    // 전체 문제 개수
    var totalCount: Int

    // 맞힌 문제 개수
    var correctCount: Int

    // 틀린 문제 개수
    var wrongCount: Int

    // 최종 점수 (100점 만점)
    var score: Int

    // MARK: - 문제 및 답안 저장

    // 퀴즈 문제 전체를 JSON 문자열로 저장
    var questionsJSON: String

    // 사용자의 답안 전체를 JSON 문자열로 저장
    var answersJSON: String

    // MARK: - 초기화

    init(
        title: String,
        difficulty: String,
        totalCount: Int,
        correctCount: Int,
        wrongCount: Int,
        score: Int,
        questionsJSON: String,
        answersJSON: String
    ) {

        self.id = UUID()

        self.title = title

        self.difficulty = difficulty

        self.completedAt = Date()

        self.totalCount = totalCount

        self.correctCount = correctCount

        self.wrongCount = wrongCount

        self.score = score

        self.questionsJSON = questionsJSON

        self.answersJSON = answersJSON
    }
}

