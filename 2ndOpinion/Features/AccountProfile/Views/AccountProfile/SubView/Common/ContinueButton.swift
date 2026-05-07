import SwiftUI

struct ContinueButton: View {
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("confirm".localized)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(isDisabled ? Color.black.opacity(0.04) : Color.blue43)
                .clipShape(Capsule())
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
        .disabled(isDisabled)
        .padding(.top, 16)
    }
}
