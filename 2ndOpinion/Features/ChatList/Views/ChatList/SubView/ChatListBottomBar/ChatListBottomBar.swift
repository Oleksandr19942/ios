//
//  ChatListBottomBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.06.2026.
//

import SwiftUI

struct ChatListBottomBar: View {
    @Binding var searchText: String
    var onCreateChatTap: () -> Void
    var isSearchFieldFocused: FocusState<Bool>.Binding

    static var reservedBottomInset: CGFloat {
        44 + 4 + (UIApplication.bottomSafeAreaInset > 0 ? 4 : 16)
    }

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(.searchOutline)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.black.opacity(0.4))

                ZStack(alignment: .leading) {
                    if searchText.isEmpty {
                        Text("Search".localized)
                            .foregroundStyle(Color.black.opacity(0.32))
                            .font(.system(size: 16))
                    }
                    TextField("", text: $searchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 16))
                        .foregroundStyle(.black)
                        .focused(isSearchFieldFocused)
                }

                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.black.opacity(0.32))
                    }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .glassCardStyle()

            UniversalCircleButton(action: onCreateChatTap, size: 44, cornerRadius: 22) {
                Image(.sideBarChat)
                    .font(.system(size: 16, weight: .semibold))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, UIApplication.bottomSafeAreaInset > 0 ? 4 : 16)
    }
}
