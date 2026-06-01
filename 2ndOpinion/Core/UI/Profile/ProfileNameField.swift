import Foundation

enum ProfileNameField: Hashable {
    case first
    case last
}

enum ProfileNameLimits {
    /// Matches `ProfileNameEditorView` / account name editing.
    static let accountField = 15
    /// Matches legacy `EditNameChildView` child name fields.
    static let childField = 15
}
