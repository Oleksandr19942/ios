//
//  ChildProfileViewModel.swift
//  2ndOpinion
//

import SwiftUI

@MainActor
final class ChildProfileViewModel: ObservableObject {

    enum Destination: Hashable, Identifiable {
        case editName

        var id: Self { self }
    }

    enum ActiveSheet: Hashable, Identifiable {
        case birthday
        case gender

        var id: Self { self }
    }

    // MARK: - Published Form State

    @Published var firstName = ""
    @Published var lastName = ""
    @Published var middleName = ""
    @Published var gender = ""
    @Published var birthday: String?

    // MARK: - Published UI State

    @Published var isLoading = false
    @Published var destination: Destination?
    @Published var activeSheet: ActiveSheet?
    @Published var selectedBirthdayDate = Date()

    // MARK: - Private Dependencies

    private let userViewModel: UserViewModel
    private let chatViewModel: ChatViewModel
    private let languageManager: LanguageService
    private let navigationManager: NavigationService
    private let summaryViewModel: SummaryViewModel

    // MARK: - Static Formatters

    static let storageDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = .current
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
        .init(rawValue: "Male",              displayName: "Male".localized),
        .init(rawValue: "Female",            displayName: "Female".localized),
        .init(rawValue: "Other",             displayName: "Other".localized)
    ]

    // MARK: - Init

    init(
        userViewModel: UserViewModel,
        chatViewModel: ChatViewModel,
        languageManager: LanguageService,
        navigationManager: NavigationService,
        summaryViewModel: SummaryViewModel
    ) {
        self.userViewModel = userViewModel
        self.chatViewModel = chatViewModel
        self.languageManager = languageManager
        self.navigationManager = navigationManager
        self.summaryViewModel = summaryViewModel
    }

    // MARK: - Computed Helpers

    /// Children are 0–16 years old.
    var birthdayDateRange: ClosedRange<Date> {
        let start = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
        return start...Date()
    }

    var isFormValid: Bool {
        !trimmedFirstName.isEmpty &&
        !trimmedLastName.isEmpty &&
        !gender.isEmpty &&
        birthday != nil
    }

    var fullName: String {
        "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }

    var genderDisplayValue: String {
        gender.isEmpty ? "please_specify".localized : gender
    }

    private var trimmedFirstName: String {
        firstName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedLastName: String {
        lastName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Actions

    func showEditName() {
        destination = .editName
    }

    func toggleBirthdayPicker() {
        if activeSheet != .birthday {
            if let birthday, let date = Self.storageDateFormatter.date(from: birthday) {
                selectedBirthdayDate = date
            }
        }
        activeSheet = activeSheet == .birthday ? nil : .birthday
    }

    func showGenderPicker() {
        activeSheet = .gender
    }

    func dismissSheet() {
        activeSheet = nil
    }

    func saveBirthday() {
        birthday = Self.storageDateFormatter.string(from: selectedBirthdayDate)
        dismissSheet()
    }

    func selectGender(_ option: GenderOption) {
        gender = option.displayName
        dismissSheet()
    }

    func save() async {
        isLoading = true
        defer { isLoading = false }

        let parentLocation = userViewModel.activeAccount?.location ?? Location()
        let ownerId = await getOwnerId()

        let newAccount = User(
            firstName: trimmedFirstName,
            lastName: trimmedLastName,
            email: userViewModel.user?.email,
            gender: gender,
            birthday: birthday,
            language: languageManager.backendLanguageValue(languageManager.currentLanguage),
            accountType: .child,
            location: parentLocation,
            owner: ownerId
        )

        let isSuccess = await userViewModel.addAssociatedAccount(account: newAccount)
        guard isSuccess, let createdUserID = userViewModel.activeAccount?.id else {
            print("Failed to add associated account")
            return
        }

        await chatViewModel.createChat(for: createdUserID)
        guard let newChat = chatViewModel.chat, newChat.userId == createdUserID else {
            print("Failed to associate chat. Chat: \(String(describing: chatViewModel.chat)), Expected userID: \(createdUserID)")
            return
        }

        userViewModel.switchAccount(selectedAccount: newAccount)
        await userViewModel.fetchUserByID(createdUserID)

        navigationManager.showAccountView = false
        navigationManager.showChildProfile = false
        HealthKitService.shared.reset()
        chatViewModel.clearChatData()
        chatViewModel.stopListening()
        summaryViewModel.stopListening()
        userViewModel.stopUserSubscription()
    }
}
