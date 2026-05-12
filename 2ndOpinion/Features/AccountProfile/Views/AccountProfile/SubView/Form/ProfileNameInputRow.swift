import SwiftUI

struct ProfileNameInputRow: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let field: AccountProfileNameField
    var focusedField: FocusState<AccountProfileNameField?>.Binding

    var body: some View {
        HStack(spacing: 0) {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(Constants.ForegroundForegroundPrimary)

            Spacer(minLength: 12)

            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
                .multilineTextAlignment(.trailing)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled(true)
                .focused(focusedField, equals: field)
            
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(.deleteNameProfile)
                        .frame(width: 20, height: 20)
                }
                .contentShape(Rectangle())
                .transition(.move(edge: .leading).combined(with: .opacity))
                .padding(.leading, 4)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: text.isEmpty)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 52)
    }
}
