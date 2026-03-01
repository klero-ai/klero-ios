import UIKit
import WebKit

/// A view that displays a Klero survey using WKWebView
///
/// Example usage:
/// ```swift
/// let config = KleroConfig(projectSlug: "myproject")
/// let survey = KleroSurvey(config: config, surveyUlid: "01ABC123...")
/// survey.delegate = self
/// view.addSubview(survey)
/// ```
public class KleroSurvey: UIView {
    // MARK: - Properties

    private var webView: WKWebView!
    private let config: KleroConfig
    private let surveyUlid: String

    /// Delegate for receiving survey events
    public weak var delegate: KleroSurveyDelegate?

    // MARK: - Initialization

    /// Initialize a Klero survey view
    /// - Parameters:
    ///   - config: The Klero configuration
    ///   - surveyUlid: The survey's unique identifier
    public init(config: KleroConfig, surveyUlid: String) {
        self.config = config
        self.surveyUlid = surveyUlid
        super.init(frame: .zero)
        setupWebView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented. Use init(config:surveyUlid:) instead.")
    }

    // MARK: - Setup

    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        let contentController = WKUserContentController()

        // Add message handler for receiving events from JavaScript
        contentController.add(self, name: "klero")
        configuration.userContentController = contentController

        // Configure preferences
        configuration.preferences.javaScriptEnabled = true

        webView = WKWebView(frame: bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        addSubview(webView)

        loadSurvey()
    }

    private func loadSurvey() {
        var configDict: [String: Any] = [
            "surveyUlid": surveyUlid,
            "projectId": config.projectSlug,
            "baseUrl": config.domain,
        ]

        if let customerToken = config.customerToken {
            configDict["customerToken"] = customerToken
        }

        let configJson: String
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: configDict, options: [])
            configJson = String(data: jsonData, encoding: .utf8) ?? "{}"
        } catch {
            configJson = "{}"
        }

        let escapedConfig = configJson
            .replacingOccurrences(of: "'", with: "\\'")
            .replacingOccurrences(of: "<", with: "\\x3c")
            .replacingOccurrences(of: ">", with: "\\x3e")

        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
            <style>
                html, body { height: 100%; margin: 0; background: transparent; }
                klero-survey { display: block; }
            </style>
            <script src="\(config.domain)/embed/klero.js" async></script>
        </head>
        <body>
            <klero-survey data-config='\(escapedConfig)'></klero-survey>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: URL(string: config.domain))
    }

    // MARK: - Public Methods

    /// Open the survey
    /// - Parameter surveyUlid: Optional survey ULID to open a different survey
    public func open(surveyUlid: String? = nil) {
        let ulid = surveyUlid ?? self.surveyUlid
        webView.evaluateJavaScript("window.Klero.openSurvey('\(ulid)')") { _, error in
            if let error = error {
                print("Klero: Failed to open survey - \(error.localizedDescription)")
            }
        }
    }

    /// Close the survey
    public func close() {
        webView.evaluateJavaScript("window.KleroSurvey.close()") { _, error in
            if let error = error {
                print("Klero: Failed to close survey - \(error.localizedDescription)")
            }
        }
    }

    /// Reload the survey
    public func reload() {
        loadSurvey()
    }
}

// MARK: - WKScriptMessageHandler

extension KleroSurvey: WKScriptMessageHandler {
    public func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard let body = message.body as? String,
              let data = body.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = json["type"] as? String,
              let eventData = json["data"] as? [String: Any]
        else {
            return
        }

        let surveyUlid = eventData["surveyUlid"] as? String ?? ""

        switch type {
        case "klero:survey:completed":
            let responseUlid = eventData["responseUlid"] as? String ?? ""
            let answers = eventData["answers"] as? [String: Any] ?? [:]
            delegate?.kleroSurveyDidComplete(
                surveyUlid: surveyUlid,
                responseUlid: responseUlid,
                answers: answers
            )

        case "klero:survey:closed":
            let completed = eventData["completed"] as? Bool ?? false
            delegate?.kleroSurveyDidClose(
                surveyUlid: surveyUlid,
                completed: completed
            )

        case "klero:survey:error":
            let error = eventData["error"] as? String ?? "Unknown error"
            delegate?.kleroSurveyDidError(
                surveyUlid: surveyUlid,
                error: error
            )

        default:
            break
        }
    }
}
