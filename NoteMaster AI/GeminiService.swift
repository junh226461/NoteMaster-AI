import Foundation

struct GeminiResponse: Codable {
    let success: Bool
    let summary: String?
    let error: String?
}

class GeminiService {

    private let serverURL = URL(
        string: "http://127.0.0.1:3000/api/summarize"
    )!

    func summarize(text: String) async throws -> String {

        // 1. 서버 요청 설정
        var request = URLRequest(url: serverURL)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        // 2. 요청 시간 제한 설정
        request.timeoutInterval = 120

        // 3. 서버에 보낼 데이터
        let body = ["text": text]

        request.httpBody = try JSONEncoder().encode(body)

        // 4. 요청 시작 로그
        print("===== AI 요청 시작 =====")
        print("요청 주소: \(serverURL)")
        print("전송 내용: \(text)")

        // 5. 서버 요청
        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        // 6. 서버 응답 확인
        print("===== 서버 응답 도착 =====")

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(
                domain: "GeminiService",
                code: -1,
                userInfo: [
                    NSLocalizedDescriptionKey: "서버 응답이 올바르지 않습니다."
                ]
            )
        }

        print("HTTP 상태 코드: \(httpResponse.statusCode)")

        print(
            "서버 응답 내용: \(String(data: data, encoding: .utf8) ?? "")"
        )

        // 7. JSON 응답 분석
        let result = try JSONDecoder().decode(
            GeminiResponse.self,
            from: data
        )

        guard (200...299).contains(httpResponse.statusCode),
              result.success else {

            throw NSError(
                domain: "GeminiService",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        result.error ?? "AI 분석에 실패했습니다."
                ]
            )
        }

        // 8. 요약 결과 반환
        return result.summary ?? "요약 결과가 없습니다."
    }
}
