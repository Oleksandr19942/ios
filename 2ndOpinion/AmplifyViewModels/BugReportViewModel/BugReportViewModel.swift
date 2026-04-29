//
//  BugReportViewModel.swift
//  2ndOpinion
//
//  Created by Codex on 28.04.2026.
//

import Amplify
import FirebaseCrashlytics
import Foundation
import SwiftUI
import UIKit

@MainActor
final class BugReportViewModel: ObservableObject {
    static let maxDescriptionLength = 2_000

    @Published var descriptionText = ""
    @Published var isSubmitting = false
    @Published var errorMessage: String?

    var characterCountText: String {
        "\(descriptionText.count) / \(Self.maxDescriptionLength)"
    }

    var isSendEnabled: Bool {
        !trimmedDescription.isEmpty && !isSubmitting
    }

    func updateDescription(_ newValue: String) {
        errorMessage = nil
        if newValue.count <= Self.maxDescriptionLength {
            descriptionText = newValue
        } else {
            descriptionText = String(newValue.prefix(Self.maxDescriptionLength))
        }
    }

    func submitBugReport(for userId: String) async -> Bool {
        guard isSendEnabled else { return false }
        guard let ownerId = await getOwnerId() else {
            errorMessage = "Failed to send bug report.".localized
            return false
        }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        let bugReport = BugReport(
            userId: userId,
            title: String(trimmedDescription.prefix(80)),
            description: trimmedDescription,
            category: .other,
            status: .open,
            priority: .medium,
            appVersion: appVersion,
            deviceInfo: UIDevice.current.model,
            osVersion: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)",
            steps: trimmedDescription,
            owner: ownerId
        )

        do {
            let result = try await Amplify.API.mutate(request: .create(bugReport))

            switch result {
            case .success(_):
                descriptionText = ""
                return true
            case .failure(let error):
                handleSubmissionError(error, logPrefix: "Bug report create response failed")
                return false
            }
        } catch {
            handleSubmissionError(error, logPrefix: "Bug report mutation failed")
            return false
        }
    }

    private var trimmedDescription: String {
        descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var appVersion: String {
        let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String

        switch (shortVersion, buildNumber) {
        case let (version?, build?) where !version.isEmpty && !build.isEmpty:
            return "\(version) (\(build))"
        case let (version?, _):
            return version
        case let (_, build?):
            return build
        default:
            return "unknown"
        }
    }

    private func handleSubmissionError(_ error: Error, logPrefix: String) {
        let message = "\(logPrefix): \(error.localizedDescription)"
        Crashlytics.crashlytics().log(message)
        Crashlytics.crashlytics().record(error: error)
        errorMessage = "Failed to send bug report.".localized
    }
}
