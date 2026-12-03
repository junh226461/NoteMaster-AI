
import SwiftUI
import SwiftData

@main
struct NoteMasterAIApp: App {

    var body: some Scene {

        WindowGroup {

            MainTabView()
        }

        .modelContainer(
            for: [
                NoteData.self,
                SubjectData.self,
                QuizHistoryData.self,
                WrongAnswerData.self,
                StudyGoalData.self
            ]
        )
    }
}

