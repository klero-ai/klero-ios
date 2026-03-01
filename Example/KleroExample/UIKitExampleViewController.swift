import UIKit
import KleroSDK

/// UIKit example view controller for developers who prefer UIKit over SwiftUI
///
/// This demonstrates how to integrate Klero surveys using UIKit.
class UIKitExampleViewController: UIViewController {

    // MARK: - Configuration

    private let projectSlug = "demo"
    private let surveyUlid = "01JKXYZ123456789ABCDEFGHIJ" // Replace with your survey ULID

    // MARK: - Properties

    private var survey: KleroSurvey?
    private var events: [String] = []

    // MARK: - UI Elements

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Klero SDK Example"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIKit Integration"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var openButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Open Survey", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(openSurveyTapped), for: .touchUpInside)
        return button
    }()

    private lazy var eventLogLabel: UILabel = {
        let label = UILabel()
        label.text = "Event Log"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var eventLogTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.textColor = .secondaryLabel
        textView.backgroundColor = .systemGray6
        textView.layer.cornerRadius = 8
        textView.text = "No events yet"
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    private lazy var surveyContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Close", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitleColor(.systemRed, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(closeSurveyTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // Add main content
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(openButton)
        view.addSubview(eventLogLabel)
        view.addSubview(eventLogTextView)

        // Add survey container
        view.addSubview(surveyContainerView)
        surveyContainerView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            // Title
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            // Open Button
            openButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            openButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            openButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            openButton.heightAnchor.constraint(equalToConstant: 50),

            // Event Log Label
            eventLogLabel.topAnchor.constraint(equalTo: openButton.bottomAnchor, constant: 24),
            eventLogLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            // Event Log Text View
            eventLogTextView.topAnchor.constraint(equalTo: eventLogLabel.bottomAnchor, constant: 12),
            eventLogTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            eventLogTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            eventLogTextView.heightAnchor.constraint(equalToConstant: 200),

            // Survey Container
            surveyContainerView.topAnchor.constraint(equalTo: view.topAnchor),
            surveyContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            surveyContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            surveyContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // Close Button
            closeButton.topAnchor.constraint(equalTo: surveyContainerView.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: surveyContainerView.trailingAnchor, constant: -16),
        ])
    }

    // MARK: - Actions

    @objc private func openSurveyTapped() {
        showSurvey()
    }

    @objc private func closeSurveyTapped() {
        hideSurvey()
    }

    // MARK: - Survey Management

    private func showSurvey() {
        // Create configuration
        let config = KleroConfig(projectSlug: projectSlug)

        // Create survey view
        survey = KleroSurvey(config: config, surveyUlid: surveyUlid)
        survey?.delegate = self
        survey?.translatesAutoresizingMaskIntoConstraints = false

        // Add to container
        if let survey = survey {
            surveyContainerView.insertSubview(survey, at: 0)
            NSLayoutConstraint.activate([
                survey.topAnchor.constraint(equalTo: closeButton.bottomAnchor, constant: 16),
                survey.leadingAnchor.constraint(equalTo: surveyContainerView.leadingAnchor),
                survey.trailingAnchor.constraint(equalTo: surveyContainerView.trailingAnchor),
                survey.bottomAnchor.constraint(equalTo: surveyContainerView.bottomAnchor),
            ])
        }

        // Show container with animation
        surveyContainerView.alpha = 0
        surveyContainerView.isHidden = false
        UIView.animate(withDuration: 0.3) {
            self.surveyContainerView.alpha = 1
        }

        addEvent("Survey opened")
    }

    private func hideSurvey() {
        UIView.animate(withDuration: 0.3) {
            self.surveyContainerView.alpha = 0
        } completion: { _ in
            self.surveyContainerView.isHidden = true
            self.survey?.removeFromSuperview()
            self.survey = nil
        }
    }

    // MARK: - Event Logging

    private func addEvent(_ event: String) {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        let timestamp = formatter.string(from: Date())

        events.append("\(timestamp): \(event)")
        eventLogTextView.text = events.joined(separator: "\n")
    }
}

// MARK: - KleroSurveyDelegate

extension UIKitExampleViewController: KleroSurveyDelegate {
    func kleroSurveyDidComplete(
        surveyUlid: String,
        responseUlid: String,
        answers: [String: Any]
    ) {
        addEvent("Survey completed: \(responseUlid)")
        print("Survey completed:", responseUlid)
        print("Answers:", answers)

        // Show alert
        let alert = UIAlertController(
            title: "Survey Completed",
            message: "Response ID: \(responseUlid)",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func kleroSurveyDidClose(surveyUlid: String, completed: Bool) {
        addEvent("Survey closed (completed: \(completed))")

        if !completed {
            hideSurvey()
        }
    }

    func kleroSurveyDidError(surveyUlid: String, error: String) {
        addEvent("Error: \(error)")
        print("Survey error:", error)

        // Show alert
        let alert = UIAlertController(
            title: "Survey Error",
            message: error,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
