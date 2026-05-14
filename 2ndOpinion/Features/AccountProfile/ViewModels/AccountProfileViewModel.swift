//
//  AccountProfileViewModel.swift
//  2ndOpinion
//

import SwiftUI

@MainActor
final class AccountProfileViewModel: ObservableObject {

    init(
        userViewModel: UserViewModel? = nil,
        pushManager: PushService? = nil
    ) {
        self.userViewModel = userViewModel
        self.pushManager = pushManager
        if userViewModel != nil {
            loadNameFromUser()
            refreshDerivedState()
        }
    }

    // MARK: - Published UI State

    @Published var firstName = "" {
        didSet { refreshDerivedState() }
    }
    @Published var lastName = "" {
        didSet { refreshDerivedState() }
    }
    @Published var avatarImage: UIImage?
    @Published var isUploadingAvatar = false
    @Published var isBirthdayPickerVisible = false
    @Published var selectedBirthdayDate = Date()
    @Published var isPhotoPickerPresented = false
    @Published var isCameraPresented = false
    @Published var isAvatarMenuPresented = false
    @Published var isGenderPickerPresented = false
    @Published var showMinAgeAlert = false
    @Published var avatarUploadErrorMessage: String?
    @Published private(set) var birthdayDisplayValue = "please_specify".localized
    @Published private(set) var selectedGenderDisplayValue = "please_specify".localized
    @Published private(set) var incompleteFieldsMessage = ""
    @Published private(set) var isFormIncomplete = true

    // MARK: - Private

    private let fcmTokenVM = FCMTokenService()
    private var isLoaded = false
    private var hasShownMinAgeAlert = false
    private(set) var userViewModel: UserViewModel?
    private var pushManager: PushService?

    // MARK: - Static Formatters (created once, not per render)

    static let storageDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = .current
        f.locale = .current
        return f
    }()

    static let displayDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .long
        f.locale = .current
        return f
    }()

    // MARK: - Gender Domain Model

    struct GenderOption: Identifiable {
        var id: String { rawValue }
        let rawValue: String
        let displayName: String
    }

    let genderOptions: [GenderOption] = [
        .init(rawValue: "Male",              displayName: "male".localized),
        .init(rawValue: "Female",            displayName: "female".localized),
        .init(rawValue: "Other",             displayName: "Other".localized)
    ]

    // MARK: - Computed Helpers

    var user: UserDataModel? { userViewModel?.user }

    var userInitials: String {
        let parts = [firstName, lastName].filter { !$0.isEmpty }
        let initials = parts.compactMap(\.first).map { String($0).uppercased() }.joined()
        return initials.isEmpty ? "?" : initials
    }

    var birthdayDateRange: ClosedRange<Date> {
        let start = Calendar.current.date(byAdding: .year, value: -120, to: Date()) ?? Date()
        let end   = Calendar.current.date(byAdding: .year, value: -16,  to: Date()) ?? Date()
        return start...end
    }

    var currentBirthdayDate: Date {
        guard let birthday = user?.birthday,
              let date = Self.storageDateFormatter.date(from: birthday) else {
            return Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
        }
        return date
    }

    var selectedGenderRawValue: String? {
        user?.gender
    }

    private var trimmedFirstName: String {
        firstName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedLastName: String {
        lastName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedGenderRawValue: String {
        userViewModel?.user?.gender?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private var selectedGenderOption: GenderOption? {
        let rawValue = normalizedGenderRawValue
        guard !rawValue.isEmpty else { return nil }
        return genderOptions.first { $0.rawValue.caseInsensitiveCompare(rawValue) == .orderedSame }
    }

    // MARK: - Setup

    /// Injects dependencies once; safe to call multiple times.
    func attachDependencies(userViewModel: UserViewModel, pushManager: PushService) {
        guard self.userViewModel == nil else { return }
        self.userViewModel = userViewModel
        self.pushManager = pushManager
        loadNameFromUser()
        refreshDerivedState()
    }

    /// Backward-compatible wrapper.
    func configure(userViewModel: UserViewModel, pushManager: PushService) {
        attachDependencies(userViewModel: userViewModel, pushManager: pushManager)
    }

    // MARK: - Lifecycle (async)

    /// Called from `.task` — idempotent, expensive work runs only once.
    func performInitialSetup() async {
        guard !isLoaded else { return }
        isLoaded = true
        guard let userViewModel else { return }

        await loadAvatar()
        await userViewModel.updateLanguage(LanguageService.shared.currentLanguage)

        if let userId = user?.id, let pm = pushManager {
            fcmTokenVM.observeDeviceToken(pushManager: pm, userId: userId)
        }
        refreshDerivedState()
    }

    /// Backward-compatible wrapper.
    func onTask() async {
        await performInitialSetup()
    }

    // MARK: - Name

    private func loadNameFromUser() {
        guard let user else { return }
        let storedFirst = user.firstName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let storedLast  = user.lastName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if !storedFirst.isEmpty || !storedLast.isEmpty {
            firstName = storedFirst
            lastName  = storedLast
        } else if let displayName = user.displayName?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !displayName.isEmpty, displayName.lowercased() != "unknown" {
            let parts = displayName.split(separator: " ").map(String.init)
            firstName = parts.first ?? ""
            lastName  = parts.dropFirst().joined(separator: " ")
        }
    }

    func commitName() async {
        guard let userViewModel, let user else { return }
        let trimmedFirst = trimmedFirstName
        let trimmedLast = trimmedLastName

        user.firstName   = trimmedFirst
        user.lastName    = trimmedLast
        user.displayName = [trimmedFirst, trimmedLast].filter { !$0.isEmpty }.joined(separator: " ")

        userViewModel.firstName = trimmedFirst
        userViewModel.lastName  = trimmedLast

        await userViewModel.updateUser(user: user)
        refreshDerivedState()
    }

    // MARK: - Birthday

    func toggleBirthdayPicker() {
        if !isBirthdayPickerVisible {
            selectedBirthdayDate = currentBirthdayDate
        }
        isBirthdayPickerVisible.toggle()
    }

    func saveBirthday() async {
        guard let userViewModel, let user else { return }
        user.birthday = Self.storageDateFormatter.string(from: selectedBirthdayDate)
        isBirthdayPickerVisible = false
        await userViewModel.updateUser(user: user)
        refreshDerivedState()
    }

    // MARK: - Gender

    func selectGender(_ option: GenderOption) async {
        await userViewModel?.updateUserProfile(for: .gender, value: option.rawValue)
        refreshDerivedState()
    }

    // MARK: - User Change Handling

    /// Shows the min-age alert only once per ViewModel lifetime.
    func handleUserChange(_ user: UserDataModel?) {
        guard !hasShownMinAgeAlert, user?.birthday == nil else { return }
        hasShownMinAgeAlert = true
        showMinAgeAlert = true
        refreshDerivedState()
    }

    // MARK: - Avatar

    func removeAvatar() async {
        guard let userViewModel, let user else { return }
        avatarImage = nil
        user.avatar = nil
        await userViewModel.updateUser(user: user)
        await AvatarStorageService.remove(userID: user.id)
    }

    func handlePickedImage(_ image: UIImage) async {
        guard let userViewModel, let user else { return }
        avatarUploadErrorMessage = nil
        isUploadingAvatar = true
        avatarImage = image             // optimistic local update
        defer { isUploadingAvatar = false }
        do {
            let path = try await AvatarStorageService.upload(image, userID: user.id)
            user.avatar = path
            await userViewModel.updateUser(user: user)
        } catch {
            avatarUploadErrorMessage = "avatar_upload_failed".localized
            print("Avatar upload failed: \(error)")
        }
    }

    private func loadAvatar() async {
        guard avatarImage == nil, let user, let avatar = user.avatar else { return }
        avatarImage = await AvatarStorageService.loadImage(from: avatar, userID: user.id)
    }

    func refreshDerivedState() {
        guard let userViewModel else { return }

        if let birthday = userViewModel.user?.birthday,
           !birthday.isEmpty,
           let date = Self.storageDateFormatter.date(from: birthday) {
            birthdayDisplayValue = Self.displayDateFormatter.string(from: date)
        } else {
            birthdayDisplayValue = "please_specify".localized
        }

        selectedGenderDisplayValue = selectedGenderOption?.displayName ?? "please_specify".localized

        let isNameMissing = trimmedFirstName.isEmpty || trimmedLastName.isEmpty
        let isGenderMissing = selectedGenderOption == nil
        let isBirthdayMissing = userViewModel.user?.birthday == nil

        var missingFields: [String] = []
        if isNameMissing { missingFields.append("name".localized) }
        if isGenderMissing { missingFields.append("gender".localized) }
        if isBirthdayMissing { missingFields.append("date of birth".localized) }

        switch missingFields.count {
        case 0:
            incompleteFieldsMessage = ""
        case 1:
            incompleteFieldsMessage = String(format: "one_field_missing".localized, missingFields[0])
        case 2:
            incompleteFieldsMessage = String(format: "two_fields_missing".localized, missingFields[0], missingFields[1])
        case 3:
            incompleteFieldsMessage = "three_fields_missing".localized
        default:
            incompleteFieldsMessage = "all_fields_missing".localized
        }

        isFormIncomplete = isNameMissing || isGenderMissing || isBirthdayMissing
    }
}
