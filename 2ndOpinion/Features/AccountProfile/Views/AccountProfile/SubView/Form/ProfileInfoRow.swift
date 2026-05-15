import SwiftUI

struct ProfileInfoRow: View {
    let title: String
    let value: String
    var leadingSystemIcon: String? = nil
    let action: () -> Void

    private var valueColor: Color {
        value == "please_specify".localized ? Constants.ForegroundForegroundTertiary : Constants.ForegroundForegroundSecondary
    }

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
                        .foregroundColor(Constants.ForegroundForegroundTertiary)
                        .foregroundColor(Constants.ForegroundForegroundSecondary)
                    HStack(spacing: 4) {
                        Text(value)
                            .font(.system(size: 16))
                            .foregroundColor(valueColor)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Image(.arrowRightGray)
                            .frame(width: 20, height: 20)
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
