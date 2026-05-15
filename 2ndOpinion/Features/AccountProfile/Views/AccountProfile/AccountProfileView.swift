import SwiftUI
import SwiftData
import Combine

struct AccountProfileView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var pushManager: PushService
    @Environment(NetworkMonitor.self) private var networkMonitor

    var onBack: (() -> Void)?
    var onFinish: ((OnboardingStep) -> Void)?

    @StateObject private var viewModel: AccountProfileViewModel
    @State private var pickedImage: UIImage?
    @FocusState private var focusedField: AccountProfileNameField?
    @State private var showCancelAlert = false
    @State private var isDeletingAccount = false

    init(
        viewModel: AccountProfileViewModel,
        onBack: (() -> Void)? = nil,
        onFinish: ((OnboardingStep) -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onBack = onBack
        self.onFinish = onFinish
    }

    @MainActor
    init(
        onBack: (() -> Void)? = nil,
        onFinish: ((OnboardingStep) -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: AccountProfileViewModel())
        self.onBack = onBack
        self.onFinish = onFinish
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                scrollContent
                ContinueButton(
                    isDisabled: viewModel.isFormIncomplete,
                    action: {
                        focusedField = nil
                        Task {
                            await viewModel.commitName()
                            chatViewModel.showMenu = false
                            onFinish?(.accountProfile)
                        }
                    }
                )
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .background(Color.background)
            .task {
                viewModel.attachDependencies(userViewModel: userViewModel, pushManager: pushManager)
                await viewModel.performInitialSetup()
            }
            .onChange(of: userViewModel.user) { _, _ in
                viewModel.refreshDerivedState()
            }
            .onChange(of: pickedImage) { _, image in
                guard let image else { return }
                pickedImage = nil
                Task { await viewModel.handlePickedImage(image) }
            }
            .sheet(isPresented: $viewModel.isPhotoPickerPresented) {
                PhotoPicker(selectedImage: $pickedImage)
            }
            .sheet(isPresented: $viewModel.isCameraPresented) {
                CameraPickerView(selectedImage: $pickedImage)
            }
            .overlayPreferenceValue(AvatarMenuButtonBoundsKey.self) { buttonBounds in
                avatarMenuOverlay(buttonBounds)
            }
            .overlay { birthdayPickerOverlay }
            .overlay { genderPickerOverlay }
            .alert("cancel_onboarding_alert_title".localized, isPresented: $showCancelAlert) {
                Button("cancel_onboarding_confirm".localized, role: .destructive) {
                    Task { await handleAccountDeletion() }
                }
                Button("cancel_onboarding_dismiss".localized, role: .cancel) {}
            } message: {
                Text("cancel_onboarding_alert_message".localized)
            }
            .overlay {
                if !networkMonitor.isConnected { NetworkErrorLabel() }
            }
            .overlay {
                if isDeletingAccount {
                    ZStack {
                        Color.black.opacity(0.2)
                            .ignoresSafeArea()
                        CustomProgressView()
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isDeletingAccount)
        }
    }

    @MainActor
    private func handleAccountDeletion() async {
        UserDefaults.standard.set(OnboardingStep.accountProfile.rawValue, forKey: "onboardingStep")
        isDeletingAccount = true
        await userViewModel.deleteMainUser()
        isDeletingAccount = false
        onBack?()
    }

    private var isNameFieldFocused: Bool {
        focusedField != nil
    }

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 32) {
                ProfileHeaderView(onBack: {
                    if onBack != nil {
                        showCancelAlert = true
                    } else {
                        dismiss()
                    }
                })

                if !isNameFieldFocused {
                    ProfileAvatarView(viewModel: viewModel)
                        .transition(
                            .opacity
                                .combined(with: .scale(scale: 0.92, anchor: .top))
                                .combined(with: .move(edge: .top))
                        )
                }

                formSection
            }
            .animation(.spring(response: 0.38, dampingFraction: 0.86), value: isNameFieldFocused)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .onTapGesture {
            focusedField = nil
            viewModel.isAvatarMenuPresented = false
        }
        .onChange(of: focusedField) { _, field in
            if field != nil {
                viewModel.isAvatarMenuPresented = false
            }
        }
    }

    private var formSection: some View {
        VStack() {
            ProfileNameCard(
                firstName: $viewModel.firstName,
                lastName: $viewModel.lastName,
                focusedField: $focusedField
            )
            .id("nameCard")
            .padding(.bottom, 16)

            ProfileInfoRow(
                title: "DateOfBirth".localized,
                value: viewModel.birthdayDisplayValue,
                leadingSystemIcon: "dateProfile",
                action: { performProfileInfoRowAction { viewModel.toggleBirthdayPicker() } }
            )
            .cardStyle()
            Text("minimum_age_message".localized)
              .font(.system(size: 12))
              .foregroundColor(Constants.ForegroundForegroundSecondary)
              .frame(maxWidth: .infinity, alignment: .topLeading)
              .padding(.leading, 16)

            ProfileInfoRow(
                title: "sex".localized,
                value: viewModel.selectedGenderDisplayValue,
                leadingSystemIcon: "sexProfile",
                action: { performProfileInfoRowAction { viewModel.isGenderPickerPresented = true } }
            )
            .cardStyle()
            .padding(.top, 16)
        }
    }

    private func performProfileInfoRowAction(_ action: () -> Void) {
        guard focusedField == nil else {
            focusedField = nil
            hideKeyboard()
            return
        }
        action()
    }

    private func avatarMenuOverlay(_ buttonBounds: Anchor<CGRect>?) -> some View {
        GeometryReader { proxy in
            if viewModel.isAvatarMenuPresented, let buttonBounds {
                let buttonFrame = proxy[buttonBounds]
                let menuWidth: CGFloat = 228

                ZStack(alignment: .topLeading) {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .onTapGesture {
                            viewModel.isAvatarMenuPresented = false
                        }

                    AvatarPhotoMenuView(
                        hasPhoto: viewModel.avatarImage != nil,
                        onGallery: {
                            viewModel.isAvatarMenuPresented = false
                            viewModel.isPhotoPickerPresented = true
                        },
                        onCamera: {
                            viewModel.isAvatarMenuPresented = false
                            viewModel.isCameraPresented = true
                        },
                        onRemove: {
                            viewModel.isAvatarMenuPresented = false
                            Task { await viewModel.removeAvatar() }
                        }
                    )
                    .frame(width: menuWidth)
                    .offset(
                        x: buttonFrame.midX - menuWidth / 2,
                        y: buttonFrame.minY - 8
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
                }
                .animation(.easeInOut(duration: 0.2), value: viewModel.isAvatarMenuPresented)
            }
        }
    }

    private var birthdayPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: viewModel.isBirthdayPickerVisible,
            onDismiss: { viewModel.isBirthdayPickerVisible = false }
        ) {
            BirthdayPickerSheet(viewModel: viewModel)
        }
    }

    private var genderPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: viewModel.isGenderPickerPresented,
            onDismiss: { viewModel.isGenderPickerPresented = false }
        ) {
            GenderPickerSheet(
                viewModel: viewModel,
                currentGender: viewModel.selectedGenderRawValue
            )
        }
    }
}

#Preview {
    let container = UserDataModelContainer(inMemory: true).container
    let networkMonitor = NetworkMonitor()
    let chatViewModel = ChatViewModel(modelContext: container.mainContext, networkMonitor: networkMonitor)
    let userViewModel = UserViewModel(
        userRepository: MockUserRepository(),
        chatViewModel: chatViewModel,
        networkMonitor: networkMonitor
    )
    userViewModel.user = UserDataModel(
        id: "preview",
        displayName: "",
        firstName: "",
        lastName: "",
        gender: "",
        birthday: ""
    )

    let pushService = PushService()
    let viewModel = AccountProfileViewModel(
        userViewModel: userViewModel,
        pushManager: pushService
    )

    return AccountProfileView(viewModel: viewModel, onFinish: { _ in })
        .environmentObject(userViewModel)
        .environmentObject(chatViewModel)
        .environmentObject(pushService)
        .environment(networkMonitor)
        .modelContainer(container)
}
