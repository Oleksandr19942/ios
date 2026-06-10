import SwiftUI

struct BottomOverlaySheet<SheetContent: View>: View {
    let isPresented: Bool
    let onDismiss: () -> Void
    @ViewBuilder let sheetContent: () -> SheetContent

    private let bottomPadding: CGFloat = 24

    private var sheetBottomPadding: CGFloat {
        max(bottomPadding - UIApplication.bottomSafeAreaInset, 0)
    }

    private var sheetBottomOffset: CGFloat {
        max(UIApplication.bottomSafeAreaInset - bottomPadding, 0)
    }

    private var hiddenSheetOffset: CGFloat {
        1000
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)
                    .transition(.opacity)
            }

            sheetContent()
                .padding(.horizontal, 8)
                .padding(.bottom, sheetBottomPadding)
                .offset(y: isPresented ? sheetBottomOffset : hiddenSheetOffset)
                .opacity(isPresented ? 1 : 0)
                .allowsHitTesting(isPresented)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .allowsHitTesting(isPresented)
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
}
