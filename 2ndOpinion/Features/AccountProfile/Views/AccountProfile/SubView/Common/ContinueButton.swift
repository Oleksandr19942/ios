import SwiftUI

struct ContinueButton: View {
    let isDisabled: Bool
    let action: () -> Void
    
    private var shape: Capsule {
        Capsule()
    }

    var body: some View {
        Button(action: action) {
            Text("confirm".localized)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(isDisabled ? Color.black.opacity(0.04) : Color.blue43)
                .clipShape(shape)
        }
        .buttonStyle(
            InteractiveGlassStyle(
                shape: shape,
                tintOpacity: 1,
                scale: 1.02,
                width: nil,
                height: nil
            )
        )
        .disabled(isDisabled)
        .padding(.top, 16)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
