import SwiftUI

struct ProfileNameCard: View {
    @Binding var firstName: String
    @Binding var lastName: String
    var focusedField: FocusState<ProfileNameField?>.Binding
    /// When `false`, the parent provides card chrome (e.g. `ChildProfileForm` unified card).
    var usesCardStyle: Bool = true
    var maxLength: Int = ProfileNameLimits.accountField

    var body: some View {
        VStack(spacing: 0) {
            ProfileNameInputRow(
                title: "FirstNamePlaceholder".localized,
                placeholder: "please_enter".localized,
                text: $firstName,
                field: .first,
                focusedField: focusedField,
                maxLength: maxLength
            )
            UniversalDivider(leadingPadding: 16, trailingPadding: 16)
            ProfileNameInputRow(
                title: "LastNamePlaceholder".localized,
                placeholder: "please_enter".localized,
                text: $lastName,
                field: .last,
                focusedField: focusedField,
                maxLength: maxLength
            )
        }
        .modifier(ProfileNameCardStyleModifier(usesCardStyle: usesCardStyle))
    }
}

private struct ProfileNameCardStyleModifier: ViewModifier {
    let usesCardStyle: Bool

    func body(content: Content) -> some View {
        if usesCardStyle {
            content.cardStyle()
        } else {
            content
        }
    }
}
