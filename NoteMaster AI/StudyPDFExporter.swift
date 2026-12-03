
import Foundation
import UIKit

// MARK: - AI 학습 자료 PDF 생성기

enum StudyPDFExporter {

    // MARK: - PDF 생성

    static func generatePDF(
        title: String,
        subject: String,
        summary: String,
        originalText: String,
        createdAt: Date
    ) throws -> URL {

        // A4 용지 크기 (72 DPI 기준)
        let pageWidth: CGFloat = 595.2
        let pageHeight: CGFloat = 841.8

        let pageRect = CGRect(
            x: 0,
            y: 0,
            width: pageWidth,
            height: pageHeight
        )

        let margin: CGFloat = 44
        let contentWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(
            bounds: pageRect
        )

        // MARK: - 파일 저장 위치

        let safeTitle = title
            .replacingOccurrences(
                of: #"[/\\:*?"<>|]"#,
                with: "_",
                options: .regularExpression
            )
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let fileName = safeTitle.isEmpty
            ? "NoteMaster_AI.pdf"
            : "\(String(safeTitle.prefix(80))).pdf"

        let folder = FileManager.default.temporaryDirectory

        let fileURL = folder.appendingPathComponent(
            UUID().uuidString + "_" + fileName
        )

        // MARK: - PDF 데이터 생성

        let pdfData = renderer.pdfData { context in

            var currentY: CGFloat = margin

            let bottomLimit = pageHeight - margin

            // MARK: - 새 페이지 시작

            func beginPage() {

                context.beginPage()

                currentY = margin
            }

            // MARK: - 텍스트 출력 함수

            func drawText(
                _ text: String,
                font: UIFont,
                color: UIColor = .black,
                spacingAfter: CGFloat = 12
            ) {

                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.lineSpacing = 5
                paragraphStyle.lineBreakMode = .byWordWrapping

                let attributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color,
                    .paragraphStyle: paragraphStyle
                ]

                let attributedText = NSAttributedString(
                    string: text,
                    attributes: attributes
                )

                // 긴 텍스트를 줄 단위로 분리
                let lines = text.components(
                    separatedBy: .newlines
                )

                for line in lines {

                    let lineText = line.isEmpty ? " " : line

                    let attributedLine = NSAttributedString(
                        string: lineText,
                        attributes: attributes
                    )

                    let boundingRect = attributedLine.boundingRect(
                        with: CGSize(
                            width: contentWidth,
                            height: .greatestFiniteMagnitude
                        ),
                        options: [
                            .usesLineFragmentOrigin,
                            .usesFontLeading
                        ],
                        context: nil
                    )

                    let lineHeight = max(
                        ceil(boundingRect.height),
                        font.lineHeight + 5
                    )

                    if currentY + lineHeight > bottomLimit {
                        beginPage()
                    }

                    attributedLine.draw(
                        with: CGRect(
                            x: margin,
                            y: currentY,
                            width: contentWidth,
                            height: lineHeight
                        ),
                        options: [
                            .usesLineFragmentOrigin,
                            .usesFontLeading
                        ],
                        context: nil
                    )

                    currentY += lineHeight + 4
                }

                currentY += spacingAfter
            }

            // MARK: - 구분선

            func drawDivider() {

                if currentY + 20 > bottomLimit {
                    beginPage()
                }

                let path = UIBezierPath()

                path.move(
                    to: CGPoint(
                        x: margin,
                        y: currentY
                    )
                )

                path.addLine(
                    to: CGPoint(
                        x: pageWidth - margin,
                        y: currentY
                    )
                )

                UIColor.systemGray4.setStroke()
                path.lineWidth = 1
                path.stroke()

                currentY += 22
            }

            // MARK: - 첫 페이지

            beginPage()

            // 문서 상단 브랜드
            drawText(
                "NOTEMASTER AI",
                font: .boldSystemFont(ofSize: 13),
                color: .systemIndigo,
                spacingAfter: 18
            )

            // 학습 자료 제목
            drawText(
                title,
                font: .boldSystemFont(ofSize: 25),
                spacingAfter: 14
            )

            // 과목
            drawText(
                "과목: \(subject)",
                font: .systemFont(ofSize: 11),
                color: .darkGray,
                spacingAfter: 6
            )

            // 저장 날짜
            let dateText = createdAt.formatted(
                date: .abbreviated,
                time: .shortened
            )

            drawText(
                "저장일: \(dateText)",
                font: .systemFont(ofSize: 11),
                color: .darkGray,
                spacingAfter: 18
            )

            drawDivider()

            // MARK: - AI 학습 요약

            drawText(
                "AI 학습 요약",
                font: .boldSystemFont(ofSize: 17),
                color: .systemIndigo,
                spacingAfter: 14
            )

            drawText(
                summary,
                font: .systemFont(ofSize: 12),
                spacingAfter: 24
            )

            // MARK: - 원본 필기 내용

            if !originalText.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty {

                drawDivider()

                drawText(
                    "원본 필기 내용",
                    font: .boldSystemFont(ofSize: 17),
                    color: .systemIndigo,
                    spacingAfter: 14
                )

                drawText(
                    originalText,
                    font: .systemFont(ofSize: 12),
                    spacingAfter: 18
                )
            }
        }

        // MARK: - PDF 파일 저장

        try pdfData.write(
            to: fileURL,
            options: .atomic
        )

        return fileURL
    }
}

