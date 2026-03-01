import Foundation

/// Configuration for the Klero SDK
public struct KleroConfig {
    /// The project slug (e.g., "myproject")
    public let projectSlug: String

    /// Override the base URL (defaults to https://{projectSlug}.klero.ai)
    public var baseUrl: String?

    /// Customer token for identifying the user
    public var customerToken: String?

    /// Initialize a Klero configuration
    /// - Parameters:
    ///   - projectSlug: Your Klero project slug
    ///   - baseUrl: Optional custom base URL
    ///   - customerToken: Optional customer token for user identification
    public init(
        projectSlug: String,
        baseUrl: String? = nil,
        customerToken: String? = nil
    ) {
        self.projectSlug = projectSlug
        self.baseUrl = baseUrl
        self.customerToken = customerToken
    }

    /// The domain to use for API calls and embed loading
    var domain: String {
        baseUrl ?? "https://\(projectSlug).klero.ai"
    }
}
