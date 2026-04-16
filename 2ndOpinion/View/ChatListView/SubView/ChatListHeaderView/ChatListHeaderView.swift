//
//  ChatListHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct ChatListHeaderView: View {
    @Binding var searchText: String
    var onLeadingButtonTap: () -> Void
    var onTrailingButtonTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack(spacing: 12) {
                UniversalCircleButton(action: onLeadingButtonTap) {
                    Image(.sideBarLibrary)
                        .font(.system(size: 16, weight: .semibold))
                }

                HStack(spacing: 8) {
                    Image(.searchOutline)
                        .font(.system(size: 16, weight: .medium))

                    ZStack(alignment: .leading) {
                        if searchText.isEmpty {
                            Text("Search")
                                .foregroundStyle(Color.black.opacity(0.32))
                                .font(.system(size: 16))
                        }

                        TextField("", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .font(.system(size: 16))
                            .foregroundStyle(.black)
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .glassCardStyle()

                UniversalCircleButton(action: onTrailingButtonTap) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.78))
                }
            }
            .padding(.bottom, 10)
            .padding(.horizontal, 16)
        }
        .padding(.top, UIApplication.topSafeAreaInset)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
