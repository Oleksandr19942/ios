import SwiftUI

struct ProfileHeaderView: View {
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                UniversalCircleButton(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("account_information".localized)
                    .font(.system(size: 32, weight: .semibold))
                    .kerning(0.5)
                    .lineLimit(1)
                    .allowsTightening(true)
                    .layoutPriority(1)
                    .multilineTextAlignment(.leading)
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("verify_information".localized)
                    .font(.system(size: 17))
                    .lineSpacing(7)
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 8)
            .padding(.leading, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
