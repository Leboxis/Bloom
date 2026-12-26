import Foundation

struct InfoContent: Equatable, Sendable {
    let title: String
    let summary: String
    let sourceTitle: String?
    let sourceURL: URL?

    init(title: String, summary: String, sourceTitle: String? = nil, sourceURL: URL? = nil) {
        self.title = title
        self.summary = summary
        self.sourceTitle = sourceTitle
        self.sourceURL = sourceURL
    }
}
