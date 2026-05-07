import SwiftUI

struct ProfileInfoRow: View {
    let title: String
    let value: String
    var leadingSystemIcon: String? = nil
    var trailingIcon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack() {
                    if let icon = leadingSystemIcon {
                        Image(icon)
                            .font(.system(size: 16))
                            .foregroundColor(.black)
                            .frame(width: 20, height: 20)
                    }

                    Text(title)
                        .font(.system(size: 16))
                        .foregroundColor(.black)

                    Spacer()

                    Text(value)
                        .font(.system(size: 16))
                        .foregroundColor(Constants.ForegroundForegroundSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    if let icon = trailingIcon {
                        Image(systemName: icon)
                            .font(.system(size: 14))
                            .foregroundColor(Color.black.opacity(0.32))
                            .frame(width: 20, height: 20)
                            .padding(.leading, 4)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .cornerRadius(Constants.RadiusRadius24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
