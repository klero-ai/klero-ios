# KleroSDK for iOS

iOS SDK for displaying Klero surveys and feedback widgets in your app.

## Requirements

- iOS 13.0+
- Swift 5.7+
- Xcode 14.0+

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/klero-ai/klero-ios.git", from: "0.1.0")
]
```

Or in Xcode:
1. Go to File > Add Package Dependencies
2. Enter: `https://github.com/klero-ai/klero-ios.git`
3. Select version and add to your target

## Usage

### Embed Any Module (KleroEmbedView)

Use `KleroEmbedView` to display any Klero module — feedback, roadmap, changelog, widget, or survey:

```swift
import KleroSDK

let config = KleroConfig(projectSlug: "myproject")

// Feedback board
let feedback = KleroEmbedView(config: config, embedType: .feedback)
view.addSubview(feedback)

// Roadmap
let roadmap = KleroEmbedView(config: config, embedType: .roadmap)

// Changelog
let changelog = KleroEmbedView(config: config, embedType: .changelog)

// Widget (floating button with panel)
let widget = KleroEmbedView(config: config, embedType: .widget)

// With extra config
let survey = KleroEmbedView(
    config: config,
    embedType: .survey,
    embedConfig: ["surveyUlid": "01ABC123..."]
)
```

The widget type automatically handles touch passthrough — when the panel is closed, only the trigger button receives touches.

#### SwiftUI

```swift
struct FeedbackScreen: View {
    var body: some View {
        KleroEmbedSwiftUI(projectSlug: "myproject", embedType: .feedback)
    }
}

struct KleroEmbedSwiftUI: UIViewRepresentable {
    let projectSlug: String
    let embedType: KleroEmbedType
    var customerToken: String?

    func makeUIView(context: Context) -> KleroEmbedView {
        let config = KleroConfig(projectSlug: projectSlug, customerToken: customerToken)
        return KleroEmbedView(config: config, embedType: embedType)
    }

    func updateUIView(_ uiView: KleroEmbedView, context: Context) {}
}
```

### Basic Survey

```swift
import UIKit
import KleroSDK

class ViewController: UIViewController, KleroSurveyDelegate {

    private var survey: KleroSurvey!

    override func viewDidLoad() {
        super.viewDidLoad()

        let config = KleroConfig(projectSlug: "myproject")
        survey = KleroSurvey(config: config, surveyUlid: "01ABC123...")
        survey.delegate = self

        // Add to view hierarchy
        survey.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(survey)

        NSLayoutConstraint.activate([
            survey.topAnchor.constraint(equalTo: view.topAnchor),
            survey.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            survey.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            survey.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - KleroSurveyDelegate

    func kleroSurveyDidComplete(
        surveyUlid: String,
        responseUlid: String,
        answers: [String: Any]
    ) {
        print("Survey completed: \(responseUlid)")
        print("Answers: \(answers)")
    }

    func kleroSurveyDidClose(surveyUlid: String, completed: Bool) {
        print("Survey closed, completed: \(completed)")
    }

    func kleroSurveyDidError(surveyUlid: String, error: String) {
        print("Survey error: \(error)")
    }
}
```

### With Customer Token

```swift
let config = KleroConfig(
    projectSlug: "myproject",
    customerToken: "user-token-123"
)
let survey = KleroSurvey(config: config, surveyUlid: "01ABC123...")
```

### Custom Base URL

For self-hosted or custom domain setups:

```swift
let config = KleroConfig(
    projectSlug: "myproject",
    baseUrl: "https://feedback.mycompany.com"
)
let survey = KleroSurvey(config: config, surveyUlid: "01ABC123...")
```

### Programmatic Control

```swift
// Open the survey
survey.open()

// Open a different survey
survey.open(surveyUlid: "01XYZ789...")

// Close the survey
survey.close()

// Reload the survey
survey.reload()
```

### SwiftUI Integration

```swift
import SwiftUI
import KleroSDK

struct KleroSurveyView: UIViewRepresentable {
    let projectSlug: String
    let surveyUlid: String
    var customerToken: String?

    var onComplete: ((String, String, [String: Any]) -> Void)?
    var onClose: ((String, Bool) -> Void)?
    var onError: ((String, String) -> Void)?

    func makeUIView(context: Context) -> KleroSurvey {
        let config = KleroConfig(
            projectSlug: projectSlug,
            customerToken: customerToken
        )
        let survey = KleroSurvey(config: config, surveyUlid: surveyUlid)
        survey.delegate = context.coordinator
        return survey
    }

    func updateUIView(_ uiView: KleroSurvey, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, KleroSurveyDelegate {
        let parent: KleroSurveyView

        init(_ parent: KleroSurveyView) {
            self.parent = parent
        }

        func kleroSurveyDidComplete(
            surveyUlid: String,
            responseUlid: String,
            answers: [String: Any]
        ) {
            parent.onComplete?(surveyUlid, responseUlid, answers)
        }

        func kleroSurveyDidClose(surveyUlid: String, completed: Bool) {
            parent.onClose?(surveyUlid, completed)
        }

        func kleroSurveyDidError(surveyUlid: String, error: String) {
            parent.onError?(surveyUlid, error)
        }
    }
}

// Usage in SwiftUI
struct ContentView: View {
    var body: some View {
        KleroSurveyView(
            projectSlug: "myproject",
            surveyUlid: "01ABC123...",
            onComplete: { surveyUlid, responseUlid, answers in
                print("Completed: \(responseUlid)")
            }
        )
    }
}
```

## API Reference

### KleroEmbedType

| Case | Description |
|------|-------------|
| `.feedback` | Feedback board |
| `.roadmap` | Product roadmap |
| `.changelog` | Changelog / release notes |
| `.widget` | Floating widget with panel |
| `.survey` | Survey form |

### KleroEmbedView

| Method | Description |
|--------|-------------|
| `init(config:embedType:embedConfig:)` | Create an embed view |
| `reload()` | Reload the embed |

### KleroConfig

| Property | Type | Required | Description |
|----------|------|----------|-------------|
| `projectSlug` | `String` | Yes | Your Klero project slug |
| `baseUrl` | `String?` | No | Custom base URL |
| `customerToken` | `String?` | No | Token to identify the customer |

### KleroSurvey

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `delegate` | `KleroSurveyDelegate?` | Delegate for receiving events |

#### Methods

| Method | Description |
|--------|-------------|
| `open(surveyUlid: String?)` | Open the survey |
| `close()` | Close the survey |
| `reload()` | Reload the survey |

### KleroSurveyDelegate

| Method | Description |
|--------|-------------|
| `kleroSurveyDidComplete(surveyUlid:responseUlid:answers:)` | Called when survey is completed |
| `kleroSurveyDidClose(surveyUlid:completed:)` | Called when survey is closed |
| `kleroSurveyDidError(surveyUlid:error:)` | Called when survey fails to load |

## License

MIT
