import SwiftUI

struct BottomOverlaySheet<SheetContent: View>: View {
    let isPresented: Bool
    let onDismiss: () -> Void
    @ViewBuilder let sheetContent: () -> SheetContent

    private let bottomPadding: CGFloat = 16

    private var sheetBottomPadding: CGFloat {
        max(bottomPadding - UIApplication.bottomSafeAreaInset, 0)
    }

    private var sheetBottomOffset: CGFloat {
        max(UIApplication.bottomSafeAreaInset - bottomPadding, 0)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)
                    .transition(.opacity)

                sheetContent()
                    .padding(.horizontal, 16)
                    .padding(.bottom, sheetBottomPadding)
                    .offset(y: sheetBottomOffset)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
}
