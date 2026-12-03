import Foundation
import Vision
import UIKit

final class OCRService {

    func recognizeText(
        from image: UIImage
    ) async throws -> String {

        guard let cgImage = image.cgImage else {
            throw NSError(
                domain: "OCRService",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                    "이미지를 불러올 수 없습니다."
                ]
            )
        }

        return try await withCheckedThrowingContinuation {
            continuation in

            let request = VNRecognizeTextRequest { request, error in

                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                let observations =
                    request.results as? [VNRecognizedTextObservation] ?? []

                let recognizedText = observations.compactMap {
                    $0.topCandidates(1).first?.string
                }

                continuation.resume(
                    returning: recognizedText.joined(separator: "\n")
                )
            }

            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["ko-KR", "en-US"]
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(
                cgImage: cgImage
            )

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
