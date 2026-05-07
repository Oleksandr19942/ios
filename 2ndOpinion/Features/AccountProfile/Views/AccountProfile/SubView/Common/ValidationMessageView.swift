import SwiftUI

struct ValidationMessageView: View {
    let message: String

    var body: some View {
        HStack {
            Text(message)
                .customFont(style: .bodySRegular)
                .foregroundColor(Color(hex: "#FF3B2F"))
                .font(.footnote)
            Spacer()
        }
    }
}
