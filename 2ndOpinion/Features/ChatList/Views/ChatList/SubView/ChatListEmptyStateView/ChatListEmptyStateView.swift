//
//  ChatListEmptyStateView.swift
//  2ndOpinion
//

import SwiftUI

struct ChatListEmptyStateView: View {
    let onStartChat: () -> Void

    private var buttonShape: Capsule {
        Capsule()
    }

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Image(.emptyStateChatList)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                VStack(spacing: 0) {
                    Text("no_conversations_yet".localized)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Constants.ForegroundForegroundPrimary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    Text("ask_anything_to_get_started".localized)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(Constants.ForegroundForegroundSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 12)
            }

            Button(action: onStartChat) {
                Text("start_a_chat".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Constants.ForegroundForegroundPrimary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(buttonShape.fill(Constants.FillsFillsSecondary))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }
}
