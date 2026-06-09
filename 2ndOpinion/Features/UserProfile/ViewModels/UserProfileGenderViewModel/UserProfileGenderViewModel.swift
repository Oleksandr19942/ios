//
//  UserProfileGenderViewModel.swift
//  2ndOpinion
//

import SwiftUI

@MainActor
final class UserProfileGenderViewModel: ObservableObject {

    struct GenderOption: Identifiable {
        var id: String { rawValue }
        let rawValue: String
        let displayName: String
    }

    @Published var isGenderPickerVisible = false

    let genderOptions: [GenderOption] = [
        .init(rawValue: "Male", displayName: "male".localized),
        .init(rawValue: "Female", displayName: "female".localized),
        .init(rawValue: "Other", displayName: "Other".localized)
    ]

    private var userViewModel: UserViewModel?

    static func displayText(for storedValue: String?) -> String {
        guard let option = matchingGenderOption(for: storedValue, in: defaultOptions) else {
            return "title_not_set".localized
        }
        return option.displayName
    }

    private static var defaultOptions: [GenderOption] {
        [
            .init(rawValue: "Male", displayName: "male".localized),
            .init(rawValue: "Female", displayName: "female".localized),
            .init(rawValue: "Other", displayName: "Other".localized)
        ]
    }

    var currentGenderRawValue: String? {
        userViewModel?.user?.gender?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var normalizedCurrentGenderRawValue: String? {
        resolveGenderRawValue(from: currentGenderRawValue)
    }

    func showGenderPicker(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
        isGenderPickerVisible = true
    }

    func isOptionSelected(_ option: GenderOption, selectedRawValue: String?) -> Bool {
        let activeValue = selectedRawValue ?? normalizedCurrentGenderRawValue
        guard let activeValue else { return false }
        return option.rawValue.caseInsensitiveCompare(activeValue) == .orderedSame
    }

    func resolveGenderRawValue(from storedValue: String?) -> String? {
        matchingGenderOption(for: storedValue)?.rawValue
    }

    private func matchingGenderOption(for storedValue: String?) -> GenderOption? {
        Self.matchingGenderOption(for: storedValue, in: genderOptions)
    }

    private static func matchingGenderOption(
        for storedValue: String?,
        in options: [GenderOption]
    ) -> GenderOption? {
        guard let storedValue = storedValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !storedValue.isEmpty,
              storedValue.lowercased() != "not set" else {
            return nil
        }

        if let match = options.first(where: {
            $0.rawValue.caseInsensitiveCompare(storedValue) == .orderedSame
        }) {
            return match
        }

        if let match = options.first(where: {
            $0.displayName.caseInsensitiveCompare(storedValue) == .orderedSame
        }) {
            return match
        }

        if storedValue.caseInsensitiveCompare("Prefer not to say") == .orderedSame {
            return options.first { $0.rawValue == "Other" }
        }

        return nil
    }

    func selectGender(_ option: GenderOption) async {
        await userViewModel?.updateUserProfile(for: .gender, value: option.rawValue)
        isGenderPickerVisible = false
    }
}
