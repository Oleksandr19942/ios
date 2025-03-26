//
//  VoiceChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.03.2025.
//

import SwiftUI

struct VoiceChatView: View {
    @EnvironmentObject var voiceChatViewModel: VoiceChatViewModel
    @Environment(\.dismiss) private var dismiss
    @Binding var showVoiceChatHeader: Bool
    @State private var isMuted = false
    @State private var isCallEnded = false
    @State private var showToast = false
    @State private var toastTimer: Timer?

    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                        showVoiceChatHeader = true
                    }) {
                        Image(.icSwapVoice)
                            .frame(width: 40, height: 40)
                            .padding(.leading)
                    }
                    Spacer()
                }
                .overlay(
                    Text("Voice Chat")
                        .customFont(style: TypographyStyle.buttonL)
                        .frame(maxWidth: .infinity, alignment: .center)
                )
                ZStack {
                    if voiceChatViewModel.isMicrophoneActive || voiceChatViewModel.isSpeaking || voiceChatViewModel.isLoading {
                        SoundWaveView(audioManager: voiceChatViewModel.audioManager)
                    }
                    Image(.circle)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

                HStack {
                    Button(action: {
                        isMuted.toggle()
                        if isMuted {
                            startToastTimer()
                        } else {
                            stopToastTimer()
                            showToast = false
                        }
                    }) {
                        Image(isMuted ? .muteVoice : .voice)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                    }

                    Button(action: {
                        isMuted.toggle()
                        voiceChatViewModel.endConversation()
                        dismiss()
                        showVoiceChatHeader = false
                    }) {
                        Image(isCallEnded ? .stopCallBot : .callBot)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                    }
                }
                .padding(.bottom, 50)
            }
            
            if showToast {
                ToastView(toast: Toast(message: "Microphone is muted", type: .mute), isShowing: $showToast)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 120)
            }
        }
        .onAppear {
            voiceChatViewModel.startRecording()
        }
    }

    private func startToastTimer() {
        stopToastTimer()
        toastTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            withAnimation {
                showToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showToast = false
                }
            }
        }
    }
    
    private func stopToastTimer() {
        toastTimer?.invalidate()
        toastTimer = nil
    }
}

#Preview {
    VoiceChatView(showVoiceChatHeader: .constant(true))
}

