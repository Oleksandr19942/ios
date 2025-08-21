//
//  SummariesBottomBar.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.08.2025.
//

import SwiftUI

struct SummariesBottomBar: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    let onButtonTap: () -> Void
    
    var isButtonEnabled: Bool {
        chatViewModel.selectedMessageIDs.count >= 3
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if chatViewModel.isSelectingMessages {
                Rectangle()
                    .fill(Color.grey242)
                    .frame(height: 1)
                    .edgesIgnoringSafeArea(.horizontal)
                
                HStack {
                    Spacer()
                    Button(action: onButtonTap) {
                        Text("Generate summary".localized)
                            .customFont(style: TypographyStyle.buttonL)
                            .foregroundColor(isButtonEnabled ? .blue43 : .gray)
                
//                        Image(.icShare)
//                            .renderingMode(.template)
//                            .resizable()
//                            .aspectRatio(contentMode: .fit)
//                            .frame(width: 20, height: 20)
//                            .foregroundColor(isButtonEnabled ? .primary : .gray)
                    }
                    .disabled(!isButtonEnabled)
                    Spacer()
                }
                .frame(height: 40)
                .background(Color.white)
                .edgesIgnoringSafeArea(.bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.easeInOut, value: chatViewModel.isSelectingMessages)
            }
        }
    }
}

#Preview {
    SummariesBottomBar(onButtonTap: {})
}
