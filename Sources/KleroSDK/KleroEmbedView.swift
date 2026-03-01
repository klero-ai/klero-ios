import UIKit
import WebKit

/// Embed types supported by Klero
public enum KleroEmbedType: String {
    case feedback
    case roadmap
    case changelog
    case widget
    case survey
}

/// A generic view that displays any Klero embed (feedback, roadmap, changelog, widget, survey) using WKWebView
public class KleroEmbedView: UIView {
    // MARK: - Properties

    private var webView: WKWebView!
    private let config: KleroConfig
    private let embedType: KleroEmbedType
    private let embedConfig: [String: Any]

    /// Whether the widget panel is currently open (used for touch passthrough)
    private var isWidgetOpen = false

    // MARK: - Initialization

    /// Initialize a Klero embed view
    /// - Parameters:
    ///   - config: The Klero configuration
    ///   - embedType: The type of embed to display
    ///   - embedConfig: Additional configuration for the embed (e.g. surveyUlid, roadmapSlug)
    public init(config: KleroConfig, embedType: KleroEmbedType, embedConfig: [String: Any] = [:]) {
        self.config = config
        self.embedType = embedType
        self.embedConfig = embedConfig
        super.init(frame: .zero)
        setupWebView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented. Use init(config:embedType:embedConfig:) instead.")
    }

    // MARK: - Setup

    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        let contentController = WKUserContentController()
        contentController.add(self, name: "klero")
        configuration.userContentController = contentController
        configuration.preferences.javaScriptEnabled = true

        webView = WKWebView(frame: bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.bounces = false
        addSubview(webView)

        loadEmbed()
    }

    private func loadEmbed() {
        var configDict: [String: Any] = [
            "projectId": config.projectSlug,
            "baseUrl": config.domain,
        ]

        if let customerToken = config.customerToken {
            configDict["customerToken"] = customerToken
        }

        for (key, value) in embedConfig {
            configDict[key] = value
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

        let type = embedType.rawValue

        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
            <style>
                html, body { height: 100%; margin: 0; background: transparent; }
                klero-\(type) { display: block; }
            </style>
            <script src="\(config.domain)/embed/klero.js" async></script>
        </head>
        <body>
            <klero-\(type) data-config='\(escapedConfig)'></klero-\(type)>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: URL(string: config.domain))
    }

    /// Reload the embed
    public func reload() {
        loadEmbed()
    }

    // MARK: - Touch Passthrough

    /// For widget type, pass through touches to views behind when the panel is closed.
    /// Only the trigger button area (bottom-right 80x80pt) remains hittable.
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard embedType == .widget else {
            return super.hitTest(point, with: event)
        }

        // When widget panel is open, capture all touches
        if isWidgetOpen {
            return super.hitTest(point, with: event)
        }

        // When closed, only the trigger button area (bottom-right corner) is hittable
        let triggerSize: CGFloat = 80
        let triggerRect = CGRect(
            x: bounds.width - triggerSize - 16,
            y: bounds.height - triggerSize - 16,
            width: triggerSize,
            height: triggerSize
        )

        if triggerRect.contains(point) {
            return super.hitTest(point, with: event)
        }

        // Pass through to views behind
        return nil
    }
}

// MARK: - WKScriptMessageHandler

extension KleroEmbedView: WKScriptMessageHandler {
    public func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        print("Klero embed message: \(message.body)")

        // Track widget open/close state for touch passthrough
        guard embedType == .widget,
              let body = message.body as? String,
              let data = body.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = json["type"] as? String
        else {
            return
        }

        switch type {
        case "klero:widget:opened":
            isWidgetOpen = true
        case "klero:widget:closed":
            isWidgetOpen = false
        default:
            break
        }
    }
}
