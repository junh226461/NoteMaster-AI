
import Foundation

// MARK: - AI 퀴즈 서비스 오류

enum QuizServiceError: LocalizedError {

    case invalidURL
    case invalidResponse
    case serverError(String)
    case invalidQuiz
    case networkError(String)

    var errorDescription: String? {

        switch self {

        case .invalidURL:
            return "서버 주소가 올바르지 않습니다."

        case .invalidResponse:
            return "서버 응답을 확인할 수 없습니다."

        case .serverError(let message):
            return message

        case .invalidQuiz:
            return "AI 퀴즈 데이터를 읽을 수 없습니다."

        case .networkError(let message):
            return "네트워크 오류: \(message)"
        }
    }
}

// MARK: - 퀴즈 난이도

enum QuizDifficulty: String, CaseIterable, Identifiable {

    case easy
    case normal
    case hard

    var id: String {
        rawValue
    }

    var title: String {

        switch self {

        case .easy:
            return "쉬움"

        case .normal:
            return "보통"

        case .hard:
            return "어려움"
        }
    }

    var description: String {

        switch self {

        case .easy:
            return "기본 개념과 핵심 용어 중심"

        case .normal:
            return "개념 이해와 간단한 응용"

        case .hard:
            return "심화 개념과 상황 분석"
        }
    }

    var icon: String {

        switch self {

        case .easy:
            return "leaf.fill"

        case .normal:
            return "book.fill"

        case .hard:
            return "flame.fill"
        }
    }
}

// MARK: - 퀴즈 생성 요청 데이터

private struct QuizRequest: Encodable {

    let text: String
    let count: Int
    let difficulty: String
}

// MARK: - 서버 응답 데이터

private struct QuizAPIResponse: Decodable {

    let success: Bool
    let quiz: QuizResponse?
}

// MARK: - 서버 오류 응답

private struct QuizErrorResponse: Decodable {

    let success: Bool?
    let error: String?
}

// MARK: - Gemini AI 퀴즈 서비스

struct QuizService {

    // MARK: - 서버 주소

    // iOS 시뮬레이터에서 Mac 서버에 접속
    private let baseURL = "http://localhost:3000"

    // MARK: - AI 퀴즈 생성

    func generateQuiz(
        text: String,
        count: Int = 5,
        difficulty: QuizDifficulty = .normal
    ) async throws -> QuizResponse {

        // MARK: - 학습 자료 확인

        let cleanText = text.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanText.isEmpty else {

            throw QuizServiceError.serverError(
                "퀴즈를 생성할 학습 자료가 없습니다."
            )
        }

        // MARK: - 문제 개수 확인

        guard (1...10).contains(count) else {

            throw QuizServiceError.serverError(
                "문제 개수는 1~10개 사이여야 합니다."
            )
        }

        // MARK: - API 주소 생성

        guard let url = URL(
            string: "\(baseURL)/api/quiz"
        ) else {

            throw QuizServiceError.invalidURL
        }

        // MARK: - HTTP 요청 생성

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.timeoutInterval = 120

        // MARK: - 요청 데이터 생성

        let requestBody = QuizRequest(
            text: cleanText,
            count: count,
            difficulty: difficulty.rawValue
        )

        request.httpBody = try JSONEncoder().encode(
            requestBody
        )

        print("===== AI 퀴즈 생성 요청 =====")
        print("문제 개수: \(count)")
        print("선택 난이도: \(difficulty.title)")

        // MARK: - 서버에 요청 전송

        let data: Data
        let response: URLResponse

        do {

            (data, response) = try await URLSession.shared.data(
                for: request
            )

        } catch {

            print("===== AI 퀴즈 네트워크 오류 =====")
            print(error.localizedDescription)

            throw QuizServiceError.networkError(
                error.localizedDescription
            )
        }

        // MARK: - HTTP 응답 확인

        guard let httpResponse = response as? HTTPURLResponse else {

            throw QuizServiceError.invalidResponse
        }

        print(
            "서버 응답 코드: \(httpResponse.statusCode)"
        )

        // MARK: - 서버 오류 처리

        guard (200...299).contains(
            httpResponse.statusCode
        ) else {

            let errorResponse = try? JSONDecoder().decode(
                QuizErrorResponse.self,
                from: data
            )

            throw QuizServiceError.serverError(
                errorResponse?.error
                    ?? "서버 오류가 발생했습니다. HTTP \(httpResponse.statusCode)"
            )
        }

        // MARK: - JSON 응답 변환

        let apiResponse: QuizAPIResponse

        do {

            apiResponse = try JSONDecoder().decode(
                QuizAPIResponse.self,
                from: data
            )

        } catch {

            print("===== 퀴즈 JSON 변환 오류 =====")
            print(error.localizedDescription)

            throw QuizServiceError.invalidQuiz
        }

        // MARK: - 퀴즈 생성 결과 확인

        guard apiResponse.success,
              let quiz = apiResponse.quiz,
              !quiz.questions.isEmpty,
              quiz.questions.count == count
        else {

            throw QuizServiceError.invalidQuiz
        }

        // MARK: - 문제 형식 검증

        let isValid = quiz.questions.allSatisfy { question in

            question.options.count == 4 &&

            (0...3).contains(question.correctAnswer)
        }

        guard isValid else {

            throw QuizServiceError.invalidQuiz
        }

        print("===== AI 퀴즈 생성 성공 =====")
        print("퀴즈 제목: \(quiz.title)")
        print("생성된 문제: \(quiz.questions.count)개")
        print("난이도: \(difficulty.title)")

        return quiz
    }
}
