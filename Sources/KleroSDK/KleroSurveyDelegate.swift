import Foundation

/// Protocol for receiving Klero survey events
public protocol KleroSurveyDelegate: AnyObject {
    /// Called when a survey is successfully completed
    /// - Parameters:
    ///   - surveyUlid: The survey's unique identifier
    ///   - responseUlid: The response's unique identifier
    ///   - answers: Dictionary of question IDs to answers
    func kleroSurveyDidComplete(
        surveyUlid: String,
        responseUlid: String,
        answers: [String: Any]
    )

    /// Called when a survey is closed
    /// - Parameters:
    ///   - surveyUlid: The survey's unique identifier
    ///   - completed: Whether the survey was completed before closing
    func kleroSurveyDidClose(
        surveyUlid: String,
        completed: Bool
    )

    /// Called when a survey fails to load
    /// - Parameters:
    ///   - surveyUlid: The survey's unique identifier
    ///   - error: Error message describing the failure
    func kleroSurveyDidError(
        surveyUlid: String,
        error: String
    )
}

/// Default implementations for optional delegate methods
public extension KleroSurveyDelegate {
    func kleroSurveyDidClose(surveyUlid: String, completed: Bool) {}
    func kleroSurveyDidError(surveyUlid: String, error: String) {}
}
