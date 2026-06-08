//
//  ChatViewModel+FollowUpNotification.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2026.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    /// Persists the Care Follow-Up notification text as the most recent assistant message
    /// in the thread, so opening the chat from the notification shows the follow-up as the
    /// latest message (per the Care Follow-Up specification).
    ///
    /// The message is created through the standard chat-message mutation so it survives the
    /// network refresh triggered by `switchToChat` and syncs across devices. The identifier is
    /// derived from the notification id to keep the operation idempotent across repeated taps.
    func appendFollowUpNotificationMessage(
        chatId: String,
        subtitle: String,
        notificationId: String?
    ) async {
        let trimmedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedChatId.isEmpty, !trimmedSubtitle.isEmpty else { return }

        let messageId = followUpNotificationMessageId(
            chatId: trimmedChatId,
            notificationId: notificationId
        )

        if messagesData.contains(where: { $0.id == messageId }) { return }

        if let cachedMessages = try? await localCache.fetchMessages(forChatId: trimmedChatId),
           let cachedMessage = cachedMessages.first(where: { $0.id == messageId }) {
            mergeFollowUpMessageIntoDisplay(cachedMessage, chatId: trimmedChatId)
            return
        }

        guard let ownerId = await resolveOwnerId(for: trimmedChatId) else {
            Crashlytics.crashlytics().log(
                "Follow-up message skipped: missing owner for chatId=\(trimmedChatId)"
            )
            return
        }

        let now = Date()
        let message = ChatMessage(
            id: messageId,
            chatId: trimmedChatId,
            content: trimmedSubtitle,
            isUser: false,
            likeStatus: nil,
            isBookmarked: nil,
            createdAt: Temporal.DateTime(now),
            owner: ownerId,
            updatedAt: Temporal.DateTime(now)
        )
        let dataMessage = ChatDataMessage(chatMessage: message)

        let saved = await saveMessageToDatabase(message)
        if saved {
            try? await localCache.saveMessages([dataMessage])
            mergeFollowUpMessageIntoDisplay(dataMessage, chatId: trimmedChatId)
        } else {
            Crashlytics.crashlytics().log(
                "Follow-up message save failed for chatId=\(trimmedChatId) messageId=\(messageId)"
            )
        }
    }

    private func mergeFollowUpMessageIntoDisplay(_ message: ChatDataMessage, chatId: String) {
        guard chat?.id == chatId else { return }
        guard !messagesData.contains(where: { $0.id == message.id }) else { return }
        messagesData.append(message)
        messagesData = messagesData.chronologicallyOrdered()
    }

    private func followUpNotificationMessageId(chatId: String, notificationId: String?) -> String {
        if let notificationId = notificationId?.trimmingCharacters(in: .whitespacesAndNewlines),
           !notificationId.isEmpty {
            return "followup-\(notificationId)"
        }
        return "followup-\(chatId)"
    }
}

@MainActor
extension ChatViewModel {
    /// Manual trigger for backend push verification (dev and prod builds).
    /// Send `/testfollowup` to schedule (1 min) or `/testfollowup cancel` to cancel.
    func runTestFollowUpNotificationSchedule(chatId: String, userId: String, cancel: Bool) async {
        let context = AILocalToolExecutionContext(
            defaultUserId: userId,
            defaultChatId: chatId,
            defaultOwnerId: chat?.owner,
            defaultMessageId: nil,
            defaultChatMessageIDs: messagesData.map { $0.id }
        )

        let chatTitle = chat?.topic?.trimmingCharacters(in: .whitespacesAndNewlines)
        let chatTitleJSON = chatTitle.map { "\"\($0.replacingOccurrences(of: "\"", with: "\\\""))\"" } ?? "null"

        let result: String
        if cancel {
            result = await aiToolExecutor.execute(
                name: "CancelFollowUpNotification",
                argumentsJSONString: #"{"notificationId":null}"#,
                context: context
            )
        } else {
            let arguments = """
            {"scenario":"incomplete_triage","delayMinutes":1,"subtitle":"Test follow-up — just checking in. How are you feeling now?","chatTitle":\(chatTitleJSON)}
            """
            result = await aiToolExecutor.execute(
                name: "ScheduleFollowUpNotification",
                argumentsJSONString: arguments,
                context: context
            )
        }

        let feedback = ChatDataMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: userId,
            content: "[Test] Follow-up \(cancel ? "cancel" : "schedule"): \(result)",
            medicalRecords: nil,
            isUser: false,
            likeStatus: nil,
            isBookmarked: false,
            createdAt: Date(),
            files: nil,
            links: nil,
            originalId: nil,
            owner: chat?.owner,
            actions: nil,
            updatedAt: Date()
        )
        messagesData.append(feedback)
        messagesData = messagesData.chronologicallyOrdered()
    }
}
