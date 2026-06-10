//
//  UserProfileBirthdayViewModel.swift
//  2ndOpinion
//

import SwiftUI

@MainActor
final class UserProfileBirthdayViewModel: ObservableObject {

    @Published var isBirthdayPickerVisible = false
    @Published var selectedBirthdayDate = Date()

    private var userViewModel: UserViewModel?
    private var isHealthDataAuthorized = false
    private var healthKitDateOfBirth: Date?

    static let storageDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        formatter.locale = .current
        return formatter
    }()

    static let displayDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = .current
        return formatter
    }()

    static func displayText(user: UserDataModel?, fallbackBirthday: String?) -> String {
        let isChild = user?.accountType == .child
        let rawBirthday = user?.birthday ?? fallbackBirthday

        guard let rawBirthday,
              !rawBirthday.isEmpty,
              let date = storageDateFormatter.date(from: rawBirthday) else {
            return isChild ? "Not set".localized : "PleaseSpecify".localized
        }

        return displayDateFormatter.string(from: date)
    }

    private var isChildAccount: Bool {
        userViewModel?.user?.accountType == .child
    }

    var birthdayDateRange: ClosedRange<Date> {
        if isChildAccount {
            let start = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
            return start...Date()
        }

        let start = Calendar.current.date(byAdding: .year, value: -120, to: Date()) ?? Date()
        let end = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
        return start...end
    }

    private var defaultBirthdayDate: Date {
        if isChildAccount {
            return Date()
        }
        return birthdayDateRange.upperBound
    }

    func toggleBirthdayPicker(
        userViewModel: UserViewModel,
        isHealthDataAuthorized: Bool,
        healthKitDateOfBirth: Date?
    ) {
        self.userViewModel = userViewModel
        self.isHealthDataAuthorized = isHealthDataAuthorized
        self.healthKitDateOfBirth = healthKitDateOfBirth

        if !isBirthdayPickerVisible {
            syncBirthdayPickerSelection()
        }
        isBirthdayPickerVisible.toggle()
    }

    func syncBirthdayPickerSelection() {
        let clamped = min(
            max(currentBirthdayDate, birthdayDateRange.lowerBound),
            birthdayDateRange.upperBound
        )
        selectedBirthdayDate = clamped
    }

    func saveBirthday() async {
        guard let userViewModel, var user = userViewModel.user else { return }

        let formatted = Self.storageDateFormatter.string(from: selectedBirthdayDate)
        user.birthday = formatted
        userViewModel.user = user
        userViewModel.birthday = formatted
        isBirthdayPickerVisible = false
        await userViewModel.updateUser(user: user)
    }

    private var currentBirthdayDate: Date {
        let rawBirthday = userViewModel?.user?.birthday ?? userViewModel?.birthday

        guard let rawBirthday,
              !rawBirthday.isEmpty,
              let date = Self.storageDateFormatter.date(from: rawBirthday) else {
            if !isChildAccount,
               isHealthDataAuthorized,
               let healthKitDateOfBirth {
                return healthKitDateOfBirth
            }
            return defaultBirthdayDate
        }

        return date
    }
}
