//
//  VoiceChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.03.2025.
//

import SwiftUI
import AVFoundation

struct VoiceChatHeaderView: View {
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
                showVoiceChatHeader = false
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


struct VoiceChatView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var audioManager = AudioManager()
    @Binding var showVoiceChatHeader: Bool
    @State private var isMicrophoneActive = false
    @State private var isMuted = false
    @State private var isSpeakerOn = false
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                Spacer()
                ZStack {
                    if isMicrophoneActive {
                        SoundWaveView(soundLevel: audioManager.soundLevel)
                    }
                    Button(action: {
                        isMicrophoneActive.toggle()
                        if isMicrophoneActive {
                            audioManager.startMonitoring()
                            print("Microphone activated manually")
                        } else {
                            audioManager.stopMonitoring()
                            print("Microphone deactivated manually")
                        }
                    }) {
                        Circle()
                            .fill(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.5)]), startPoint: .top, endPoint: .bottom))
                            .frame(width: 120, height: 120)
                    }
                }
                Spacer()
                
                HStack() {
                    Button(action: {
                        isMuted.toggle()
                    }) {
                        Image(isMuted ? .muteVoice : .voice)
                            .frame(width: 44, height: 44)
                            .foregroundColor(.white)
                    }
                    
                    Button(action: {
                        isMicrophoneActive = false
                        audioManager.stopMonitoring()
                        dismiss()
                    }) {
                        Image(isSpeakerOn ? .stopCallBot : .callBot)
                            .frame(width: 44, height: 44)
                            .foregroundColor(.white)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .overlay(
            Button(action: {
                showVoiceChatHeader = true
                dismiss()
            }) {
                Image(.icSwapVoice)
                    .frame(width: 40, height: 40)
            }
            .position(x: 30, y: 20) 
            , alignment: .topLeading
        )
        .onAppear {
            isMicrophoneActive = true
            audioManager.startMonitoring()
            print("Microphone monitoring started automatically")
        }
    }
}

import AVFoundation
class AudioManager: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    private var timer: Timer?
    
    @Published var soundLevel: Float = -160.0
    
    func startMonitoring() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            
            let url = URL(fileURLWithPath: "/dev/null")
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatAppleLossless,
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.min.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: url, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            print("Audio recorder started")
            
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.audioRecorder?.updateMeters()
                let level = self?.audioRecorder?.averagePower(forChannel: 0) ?? -160.0
                DispatchQueue.main.async {
                    self?.soundLevel = level
                }
            }
        } catch {
            print("Error setting up audio session: \(error)")
        }
    }
    
    func stopMonitoring() {
        audioRecorder?.stop()
        timer?.invalidate()
        timer = nil
        soundLevel = -160.0
        do {
            try AVAudioSession.sharedInstance().setActive(false)
            print("Audio session deactivated")
        } catch {
            print("Error deactivating audio session: \(error)")
        }
    }
}

struct SoundWaveView: View {
    let soundLevel: Float
    
    private var normalizedLevel: CGFloat {
        let level = max(0, min(1, (soundLevel + 80) / 40))
        return CGFloat(level)
    }
    
    var body: some View {
        ZStack {
            ForEach(0..<4) { i in
                Circle()
                    .stroke(Color.blue.opacity(0.5 - Double(i) * 0.15), lineWidth: 2)
                    .frame(width: 120 + CGFloat(i * 20), height: 120 + CGFloat(i * 20))
                    .scaleEffect(1.0 + normalizedLevel * 0.5)
                    .blur(radius: CGFloat(i) * 1 + 1)
                    .animation(.easeInOut(duration: 0.2), value: soundLevel)
            }
        }
    }
}
