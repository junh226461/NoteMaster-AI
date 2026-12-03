
import Foundation

// MARK: - AI 퀴즈 문제

struct QuizQuestion: Codable, Identifiable {

    let id: Int

    let question: String

    let options: [String]

    let correctAnswer: Int

    let explanation: String
}

// MARK: - AI 퀴즈 전체 응답

struct QuizResponse: Codable {

    let title: String

    let questions: [QuizQuestion]
}

// MARK: - 사용자가 선택한 답안

struct QuizAnswer: Codable, Identifiable {

    let id: Int

    let selectedAnswer: Int

    let isCorrect: Bool
}

// MARK: - 퀴즈 채점 결과

struct QuizResult {

    let questions: [QuizQuestion]

    let answers: [QuizAnswer]

    var totalCount: Int {
        questions.count
    }

    var correctCount: Int {
        answers.filter { $0.isCorrect }.count
    }

    var wrongCount: Int {
        answers.filter { !$0.isCorrect }.count
    }

    var score: Int {

        guard totalCount > 0 else {
            return 0
        }

        return Int(
            Double(correctCount)
            / Double(totalCount)
            * 100
        )
    }
}

