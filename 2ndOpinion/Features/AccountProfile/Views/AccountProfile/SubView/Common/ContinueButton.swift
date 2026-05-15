import SwiftUI

struct ContinueButton: View {
    let isDisabled: Bool
    let action: () -> Void
    
    private var shape: Capsule {
        Capsule()
    }

    var body: some View {
        let button = Button(action: action) {
            Text("Continue".localized)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(isDisabled ? Constants.ForegroundForegroundTertiary : .white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(isDisabled ? Constants.FillsFillsPrimaryButton : Color.blue43)
                .clipShape(shape)
        }
        .disabled(isDisabled)

        Group {
            if isDisabled {
                button.buttonStyle(.plain)
            } else {
                button.buttonStyle(
                    InteractiveGlassStyle(
                        shape: shape,
                        tintOpacity: 1,
                        scale: 1.02,
                        width: nil,
                        height: nil
                    )
                )
            }
        }
        .padding(.top, 16)
        .padding(.horizontal, 16)
    }
}
