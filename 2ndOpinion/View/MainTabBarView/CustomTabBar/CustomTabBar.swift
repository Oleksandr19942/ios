import SwiftUI

struct CustomTabBar: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @Binding var activeTab: MainTab
    @Binding var isMessageInputExpanded: Bool
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    var focusedField: FocusState<ChatFocusField?>.Binding
    var sendMessageAction: () async -> Void
    var isSavedMessagesInput: Bool = false
    var inputPlaceholderText: String? = nil
    var showOptionsFileButton: Bool = true
    var shouldTriggerSelectionForActiveTab: Bool = false

    var onTabSelected: (MainTab) -> Void

    private let tabBarHeight: CGFloat = 64
    private let collapsedInputSize: CGFloat = 64
    private let collapsedHorizontalInset: CGFloat = 16
    private let expandAnimation: Animation = .smooth(duration: 0.25)
    private let collapseAnimation: Animation = .smooth(duration: 0.32)
    private let tabSelectionAnimation: Animation = .smooth(duration: 0.26)
    private let accountMenuCloseAnimationDuration: TimeInterval = 0.4
    @State private var isKeyboardVisible = false
    @State private var tabBarScaleX: CGFloat = 1.0
    @State private var tabBarScaleY: CGFloat = 1.0
    @State private var tabBarGlassHighlightOpacity: Double = 0.0
    @State private var tabBarPulseTask: Task<Void, Never>? = nil
    @Namespace private var morphNamespace

    private var hasSelectedAttachments: Bool {
        !selectedFiles.isEmpty
        || !selectedImages.isEmpty
        || !medicalRecordsViewModel.selectedMedicalRecordIds.isEmpty
    }
    
    var body: some View {
        GeometryReader { geo in
            let isMessageFieldFocused = focusedField.wrappedValue == .message
            let shouldShowLeadingCollapseControl = isMessageInputExpanded
                && !isMessageFieldFocused
                && !hasSelectedAttachments
            let leftReservedWidth = isMessageInputExpanded
                ? (shouldShowLeadingCollapseControl ? collapsedInputSize : 0)
                : collapsedInputSize
            let horizontalGap: CGFloat = isMessageInputExpanded ? 0 : 12
            let expandedInputWidth = max(geo.size.width - leftReservedWidth - horizontalGap, tabBarHeight)
            HStack(spacing: horizontalGap) {
                tabBarMorph(size: geo.size, shouldShowCollapseButton: shouldShowLeadingCollapseControl)
                messageInputCapsule(expandedWidth: expandedInputWidth)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(height: isMessageInputExpanded ? nil : tabBarHeight)
        .padding(.horizontal, isMessageInputExpanded ? 0 : collapsedHorizontalInset)
        .padding(.bottom, 0)
        .animation(tabSelectionAnimation, value: activeTab)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
            isKeyboardVisible = !isKeyboardHiding(notification: notification)
        }
    }

    @ViewBuilder
    private func tabBarMorph(size: CGSize, shouldShowCollapseButton: Bool) -> some View {
        let regularWidth = max(size.width - collapsedInputSize - 12, 0)
        let morphingWidth = isMessageInputExpanded
            ? (shouldShowCollapseButton ? collapsedInputSize : 0)
            : regularWidth

        ZStack {
            if !isMessageInputExpanded {
                MainTabSegmentedControl(
                    size: CGSize(width: regularWidth, height: tabBarHeight),
                    activeTab: $activeTab
                ) { tab in
                    selectTab(tab)
                }
                .glassCardStyle(cornerRadius: tabBarHeight / 2, shadow: .none)
                .overlay(
                    RoundedRectangle(cornerRadius: tabBarHeight / 2, style: .continuous)
                        .fill(Color.white.opacity(tabBarGlassHighlightOpacity))
                        .allowsHitTesting(false)
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .leading)))
            }

            if shouldShowCollapseButton {
                Button {
                    if isSavedMessagesInput {
                        closeAccountMenuIfNeeded {
                            withAnimation(collapseAnimation) {
                                isMessageInputExpanded = false
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                onTabSelected(activeTab)
                            }
                        }
                    } else {
                        closeAccountMenuIfNeeded {
                            withAnimation(collapseAnimation) {
                                isMessageInputExpanded = false
                            }
                        }
                    }
                } label: {
                    Image(activeTab.icon)
                        .renderingMode(.original)
                        .frame(width: 48, height: 48)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .glassCardStyle(cornerRadius: collapsedInputSize / 2, shadow: .none)
                .padding(.leading, 16)
                .allowsHitTesting(!showOptions)
                .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .leading)))
            }
        }
        .frame(width: morphingWidth, height: tabBarHeight, alignment: .center)
        .scaleEffect(x: tabBarScaleX, y: tabBarScaleY, anchor: .center)
        .onChange(of: activeTab) { _, _ in
            guard !isMessageInputExpanded else { return }
            tabBarPulseTask?.cancel()
            tabBarPulseTask = Task { @MainActor in
                withAnimation(.easeOut(duration: 0.10)) {
                    tabBarScaleX = 1.065
                    tabBarScaleY = 1.10
                    tabBarGlassHighlightOpacity = 0.18
                }
                try? await Task.sleep(for: .seconds(0.10))
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.38, dampingFraction: 0.65)) {
                    tabBarScaleX = 1.0
                    tabBarScaleY = 1.0
                }
                withAnimation(.easeIn(duration: 0.24)) {
                    tabBarGlassHighlightOpacity = 0.0
                }
            }
        }
        .animation(isMessageInputExpanded ? expandAnimation : collapseAnimation, value: isMessageInputExpanded)
        .animation(.smooth(duration: 0.2), value: shouldShowCollapseButton)
    }

    @ViewBuilder
    private func messageInputCapsule(expandedWidth: CGFloat) -> some View {
        let isMessageFieldFocused = focusedField.wrappedValue == .message

        ZStack(alignment: .leading) {
            MessageInputView(
                messageText: $messageText,
                showOptions: $showOptions,
                isFilePickerPresented: $isFilePickerPresented,
                showPhotoPicker: $showPhotoPicker,
                selectedFiles: $selectedFiles,
                selectedImages: $selectedImages,
                focusedField: focusedField,
                isSearchActive: false,
                sendMessage: { await sendMessageAction() },
                showOptionsFileButton: showOptionsFileButton,
                trailingAccessoryIcon: nil,
                trailingAccessoryAction: nil,
                showToast: { _, _ in },
                isSavedMessages: isSavedMessagesInput,
                placeholderText: inputPlaceholderText,
                horizontalPadding: isMessageFieldFocused ? 16 : 8,
                trailingPadding: 16,
                fileUploadMenuHorizontalOffset: isMessageFieldFocused ? 0 : -56
            )
            .simultaneousGesture(
                TapGesture().onEnded {
                    closeAccountMenuIfNeeded()
                }
            )
            .padding(.bottom, isKeyboardVisible ? 16 : 0)
            .frame(width: expandedWidth)
            .opacity(isMessageInputExpanded ? 1 : 0)
            .scaleEffect(
                x: isMessageInputExpanded ? 1 : 0.94,
                y: isMessageInputExpanded ? 1 : 0.98,
                anchor: .leading
            )
            .offset(y: isMessageInputExpanded ? 0 : 3)
            .allowsHitTesting(isMessageInputExpanded)
            .zIndex(showOptions ? 100 : 0)
            .animation(isMessageInputExpanded ? expandAnimation : collapseAnimation, value: isMessageInputExpanded)


            Group {
                if #available(iOS 26.0, *) {
                    Button {
                        closeAccountMenuIfNeeded()
                        withAnimation(expandAnimation) {
                            isMessageInputExpanded = true
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color.clear)
                            Image(.sideBarChat)
                                .renderingMode(.original)
                                .matchedGeometryEffect(id: "chatTriggerIcon", in: morphNamespace)
                        }
                        .frame(width: collapsedInputSize, height: collapsedInputSize, alignment: .center)
                        .contentShape(Circle())
                    }
                    .buttonStyle(.glass)
                    .frame(width: collapsedInputSize, height: collapsedInputSize, alignment: .center)
                    .clipShape(Circle())
                } else {
                    Button {
                        closeAccountMenuIfNeeded()
                        withAnimation(expandAnimation) {
                            isMessageInputExpanded = true
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color.clear)
                            Image(.sideBarChat)
                                .renderingMode(.original)
                                .matchedGeometryEffect(id: "chatTriggerIcon", in: morphNamespace)
                        }
                        .frame(width: collapsedInputSize, height: collapsedInputSize, alignment: .center)
                        .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .glassCardStyle(cornerRadius: collapsedInputSize / 2, shadow: .bottom)
                    .frame(width: collapsedInputSize, height: collapsedInputSize, alignment: .center)
                    .fixedSize()
                    .contentShape(Circle())
                }
            }
            .opacity(isMessageInputExpanded ? 0 : 1)
            .scaleEffect(isMessageInputExpanded ? 0.94 : 1, anchor: .leading)
            .allowsHitTesting(!isMessageInputExpanded)
            .animation(isMessageInputExpanded ? .easeOut(duration: 0.2) : collapseAnimation, value: isMessageInputExpanded)
        }
        .frame(width: isMessageInputExpanded ? expandedWidth : collapsedInputSize, alignment: .leading)
        .animation(isMessageInputExpanded ? expandAnimation : collapseAnimation, value: isMessageInputExpanded)
    }

    private func selectTab(_ tab: MainTab) {
        if activeTab == tab && !isMessageInputExpanded {
            if shouldTriggerSelectionForActiveTab {
                closeAccountMenuIfNeeded()
                onTabSelected(tab)
            }
            return
        }

        closeAccountMenuIfNeeded()
        activeTab = tab
        isMessageInputExpanded = false
        onTabSelected(tab)
    }

    private func closeAccountMenuIfNeeded(completion: (() -> Void)? = nil) {
        guard navigationManager.showAccountView else {
            completion?()
            return
        }

        withAnimation(.snappy(duration: accountMenuCloseAnimationDuration, extraBounce: 0.05)) {
            navigationManager.showAccountView = false
        }

        if let completion {
            DispatchQueue.main.asyncAfter(deadline: .now() + accountMenuCloseAnimationDuration) {
                completion()
            }
        }
    }
}

private func isKeyboardHiding(notification: Notification) -> Bool {
    guard let userInfo = notification.userInfo,
          let frameValue = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
        return false
    }

    let keyboardFrame = frameValue.cgRectValue
    return keyboardFrame.origin.y >= UIScreen.main.bounds.height
}
