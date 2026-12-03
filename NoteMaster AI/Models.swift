
import Foundation
import SwiftData

// MARK: - 과목 데이터

@Model
final class SubjectData {

    // 과목 이름
    var name: String

    // 과목 아이콘
    var icon: String

    // 과목 생성 날짜
    var createdAt: Date

    init(
        name: String,
        icon: String = "book"
    ) {

        self.name = name
        self.icon = icon
        self.createdAt = Date()
    }
}

// MARK: - 학습 자료 데이터

@Model
final class NoteData {

    // 학습 자료 제목
    var title: String

    // OCR로 인식한 원본 필기
    var ocrText: String

    // Gemini AI 분석 결과
    var summary: String

    // 학습 자료 저장 날짜
    var createdAt: Date

    // 소속 과목
    var subject: SubjectData?

    init(
        title: String,
        ocrText: String = "",
        summary: String = "",
        subject: SubjectData? = nil
    ) {

        self.title = title
        self.ocrText = ocrText
        self.summary = summary
        self.createdAt = Date()
        self.subject = subject
    }
}

