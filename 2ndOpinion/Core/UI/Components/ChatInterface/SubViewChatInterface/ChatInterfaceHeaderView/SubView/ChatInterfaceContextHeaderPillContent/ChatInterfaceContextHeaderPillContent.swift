//
//  ChatInterfaceContextHeaderPillContent.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatInterfaceContextHeaderPillContent: View {
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    var showAvatar: Bool = true
    var titleOverride: String? = nil
    var subtitleOverride: String? = nil
    var leadingImageResource: ImageResource? = nil

    private var title: String {
        if let titleOverride {
            return titleOverride
        }

        if isSavedMessages {
            return "Notes".localized
        }

        let normalizedTopic = chatTopic?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return normalizedTopic.isEmpty ? "new_chat".localized : normalizedTopic
    }

    var body: some View {
        HStack(spacing: 8) {
            if let leadingImageResource {
                Image(leadingImageResource)
                    .frame(width: 32, height: 32)
            } else if showAvatar {
                ChatInterfaceHeaderPillAvatar(avatarImage: avatarImage, initials: initials)
            }

            VStack(alignment: .center) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .truncationMode(.tail)

                if let subtitleOverride {
                    Text(subtitleOverride)
                        .font(.system(size: 12, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.56))
                        .lineLimit(1)
                        .truncationMode(.tail)
                } else if !isSavedMessages {
                    Text(userDisplayName)
                        .font(.system(size: 12, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.56))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}
