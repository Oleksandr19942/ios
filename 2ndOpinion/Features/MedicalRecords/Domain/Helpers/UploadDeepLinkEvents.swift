//
//  UploadDeepLinkEvents.swift
//  2ndOpinion
//

import Foundation

extension Notification.Name {
    static let uploadCompleteDeepLinkTapped = Notification.Name("com.secondopinion.uploadCompleteDeepLink")
    static let uploadReviewDeepLinkTapped = Notification.Name("com.secondopinion.uploadReviewDeepLink")
}

enum UploadDeepLinkEvents {
    static func postComplete() {
        NotificationCenter.default.post(name: .uploadCompleteDeepLinkTapped, object: nil)
    }

    static func postReview() {
        NotificationCenter.default.post(name: .uploadReviewDeepLinkTapped, object: nil)
    }

    static func post(for categoryIdentifier: String) {
        switch categoryIdentifier {
        case UploadLocalNotificationService.uploadReviewCategory:
            postReview()
        case UploadLocalNotificationService.uploadCompleteCategory:
            postComplete()
        default:
            break
        }
    }
}
