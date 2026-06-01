import SwiftUI

struct ProfileNameInputRow: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let field: ProfileNameField
    var focusedField: FocusState<ProfileNameField?>.Binding
    var maxLength: Int

    var body: some View {
        HStack(spacing: 0) {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(Constants.ForegroundForegroundPrimary)

            Spacer(minLength: 12)

            TextField(
                "",
                text: $text,
                prompt: Text(placeholder)
                    .foregroundColor(Constants.ForegroundForegroundTertiary)
            )
                .font(.system(size: 16))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
                .multilineTextAlignment(.trailing)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled(true)
                .focused(focusedField, equals: field)
                .onChange(of: text) {
                    text = text.limit(maxLength)
                }

            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(.deleteNameProfile)
                        .frame(width: 20, height: 20)
                }
                .contentShape(Rectangle())
                .padding(.leading, 4)
            }
        }
        .animation(nil, value: text.isEmpty)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 52)
    }
}
