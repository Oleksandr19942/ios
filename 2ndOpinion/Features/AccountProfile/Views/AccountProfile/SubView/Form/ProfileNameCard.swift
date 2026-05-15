import SwiftUI

struct ProfileNameCard: View {
    @Binding var firstName: String
    @Binding var lastName: String
    var focusedField: FocusState<AccountProfileNameField?>.Binding

    var body: some View {
        VStack(spacing: 0) {
            ProfileNameInputRow(
                title: "FirstNamePlaceholder".localized,
                placeholder: "please_enter".localized,
                text: $firstName,
                field: .first,
                focusedField: focusedField
            )
            UniversalDivider(leadingPadding: 16, trailingPadding: 16)
            ProfileNameInputRow(
                title: "LastNamePlaceholder".localized,
                placeholder: "please_enter".localized,
                text: $lastName,
                field: .last,
                focusedField: focusedField
            )
        }
        .cardStyle()
    }
}
