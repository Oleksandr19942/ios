//
//  ChatListHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct ChatListHeaderView: View {
    @Binding var searchText: String
    var isShowingFiles: Bool = false
    var onLeadingButtonTap: () -> Void
    var onTrailingButtonTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack(spacing: 12) {
                UniversalCircleButton(action: onLeadingButtonTap) {
                    if isShowingFiles {
                        Image(.closeAccount)
                            .font(.system(size: 16, weight: .semibold))
                    } else {
                        Image(.sideBarLibrary)
                            .font(.system(size: 16, weight: .semibold))
                    }
                }

                if !isShowingFiles {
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
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                } else {
                    Spacer(minLength: 0)
                        .transition(.opacity)
                }

                UniversalCircleButton(action: onTrailingButtonTap) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.78))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: isShowingFiles)
            .padding(.bottom, 10)
            .padding(.horizontal, 16)
        }
        .padding(.top, UIApplication.topSafeAreaInset)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
