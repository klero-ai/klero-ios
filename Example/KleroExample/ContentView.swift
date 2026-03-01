import SwiftUI
import KleroSDK

/// Configuration
private enum Config {
    static let projectSlug = "feedback"
    static let baseUrl = "https://feedback.klero.ai"
    static let surveyUlid = "01KHRJEJDBP6T3PZZ7XFS5935Y"
}

/// Main content view — tab-based navigation for all embed examples
struct ContentView: View {
    @State private var showWidget = false

    var body: some View {
        ZStack {
            TabView {
                FeedbackExampleView()
                    .tabItem {
                        Image(systemName: "bubble.left.and.bubble.right")
                        Text("Feedback")
                    }

                RoadmapExampleView()
                    .tabItem {
                        Image(systemName: "map")
                        Text("Roadmap")
                    }

                ChangelogExampleView()
                    .tabItem {
                        Image(systemName: "newspaper")
                        Text("Changelog")
                    }

                WidgetExampleView(showWidget: $showWidget)
                    .tabItem {
                        Image(systemName: "square.grid.2x2")
                        Text("Widget")
                    }

                SurveyExampleView()
                    .tabItem {
                        Image(systemName: "list.bullet.clipboard")
                        Text("Survey")
                    }
            }

            if showWidget {
                KleroEmbedSwiftUIView(embedType: .widget)
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Feedback Example

struct FeedbackExampleView: View {
    @State private var showEmbed = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if showEmbed {
                    KleroEmbedSwiftUIView(
                        embedType: .feedback
                    )
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.blue)
                        Text("Feedback Board")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Collect and manage user feedback with voting and comments.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Button("Open Feedback Board") {
                            showEmbed = true
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showEmbed {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Close") { showEmbed = false }
                    }
                }
            }
        }
    }
}

// MARK: - Roadmap Example

struct RoadmapExampleView: View {
    @State private var showEmbed = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if showEmbed {
                    KleroEmbedSwiftUIView(
                        embedType: .roadmap
                    )
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "map.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.green)
                        Text("Product Roadmap")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Share your product roadmap with users and let them see what's planned.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Button("Open Roadmap") {
                            showEmbed = true
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle("Roadmap")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showEmbed {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Close") { showEmbed = false }
                    }
                }
            }
        }
    }
}

// MARK: - Changelog Example

struct ChangelogExampleView: View {
    @State private var showEmbed = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if showEmbed {
                    KleroEmbedSwiftUIView(
                        embedType: .changelog
                    )
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "newspaper.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.orange)
                        Text("Changelog")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Keep users informed about new features, improvements, and fixes.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Button("Open Changelog") {
                            showEmbed = true
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle("Changelog")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showEmbed {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Close") { showEmbed = false }
                    }
                }
            }
        }
    }
}

// MARK: - Widget Example

struct WidgetExampleView: View {
    @Binding var showWidget: Bool

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.purple)
                Text("In-App Widget")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("All-in-one widget with feedback, changelog, and roadmap tabs.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button(showWidget ? "Remove Widget" : "Show Widget") {
                    showWidget.toggle()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .frame(maxHeight: .infinity)
            .navigationTitle("Widget")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Survey Example

struct SurveyExampleView: View {
    @State private var showSurvey = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Image(systemName: "list.bullet.clipboard.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.red)
                Text("Surveys")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Collect structured responses from users with customizable surveys.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button("Open Survey") {
                    showSurvey = true
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .frame(maxHeight: .infinity)
            .navigationTitle("Survey")
            .navigationBarTitleDisplayMode(.inline)
        }
        .overlay {
            if showSurvey {
                KleroSurveySwiftUIView(
                    onComplete: { surveyUlid, responseUlid, answers in
                        print("Survey completed:", responseUlid)
                    },
                    onClose: { surveyUlid, completed in
                        showSurvey = false
                    },
                    onError: { surveyUlid, error in
                        print("Survey error:", error)
                    }
                )
                .ignoresSafeArea()
            }
        }
    }
}

// MARK: - SwiftUI Wrappers

/// SwiftUI wrapper for KleroEmbedView (feedback, roadmap, changelog, widget)
struct KleroEmbedSwiftUIView: UIViewRepresentable {
    let embedType: KleroEmbedType
    var embedConfig: [String: Any] = [:]

    func makeUIView(context: Context) -> KleroEmbedView {
        let config = KleroConfig(
            projectSlug: Config.projectSlug,
            baseUrl: Config.baseUrl
        )
        return KleroEmbedView(config: config, embedType: embedType, embedConfig: embedConfig)
    }

    func updateUIView(_ uiView: KleroEmbedView, context: Context) {}
}

/// SwiftUI wrapper for KleroSurvey
struct KleroSurveySwiftUIView: UIViewRepresentable {
    var onComplete: ((String, String, [String: Any]) -> Void)?
    var onClose: ((String, Bool) -> Void)?
    var onError: ((String, String) -> Void)?

    func makeUIView(context: Context) -> KleroSurvey {
        let config = KleroConfig(
            projectSlug: Config.projectSlug,
            baseUrl: Config.baseUrl
        )
        let survey = KleroSurvey(config: config, surveyUlid: Config.surveyUlid)
        survey.delegate = context.coordinator
        return survey
    }

    func updateUIView(_ uiView: KleroSurvey, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, KleroSurveyDelegate {
        let parent: KleroSurveySwiftUIView

        init(_ parent: KleroSurveySwiftUIView) {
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

// MARK: - Styles

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
            .foregroundColor(.white)
            .cornerRadius(10)
            .padding(.horizontal, 32)
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
