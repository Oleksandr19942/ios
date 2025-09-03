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
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 24)
                            .background(isButtonEnabled ? Color.blue43 : Color.gray)
                            .cornerRadius(12)
                            .opacity(1)
                    }
                    .disabled(!isButtonEnabled)
                    Spacer()
                }
                .frame(height: 68)
                .background(Color.white)
                .edgesIgnoringSafeArea(.bottom)
                .animation(.easeInOut, value: chatViewModel.isSelectingMessages)
            }
        }
    }
}

#Preview {
    SummariesBottomBar(onButtonTap: {})
}
