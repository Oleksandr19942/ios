//
//  VoiceChatHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.03.2025.
//

import SwiftUI

struct VoiceChatHeaderView: View {
    @EnvironmentObject var voiceChatViewModel: VoiceChatViewModel
    @Binding var showVoiceChatHeader: Bool
    @State private var isVoiceActive = false
    @State private var isCallBotActive = false
    @State private var isVoiceChatPresented = false
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HStack {
                    Button(action: {
                        isVoiceActive.toggle()
                    }) {
                        Image(isVoiceActive ? .muteVoice : .voice)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        isCallBotActive.toggle()
                        voiceChatViewModel.endConversation()
                        showVoiceChatHeader = false
                    }) {
                        Image(isCallBotActive ? .stopCallBot : .callBot)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                }
                .padding()
                
                VStack(alignment: .center, spacing: 2) {
                    Text("Voice chat")
                        .customFont(style: TypographyStyle.h5Bold)
                        .foregroundColor(.white)
                    Text("Tap here to return to voice chat")
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .onTapGesture {
                isVoiceChatPresented = true
            }
        }
        .frame(height: 60)
        .background(Color.black.opacity(0.72))
        .fullScreenCover(isPresented: $isVoiceChatPresented) {
            VoiceChatView(showVoiceChatHeader: $showVoiceChatHeader)
        }
    }
}

#Preview {
    VoiceChatHeaderView(showVoiceChatHeader: .constant(true))
}
