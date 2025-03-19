//
//  VoiceChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.03.2025.
//

import SwiftUI
import AVFoundation

struct VoiceChatView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var audioManager = AudioManager()
    @Binding var showVoiceChatHeader: Bool
    @State private var isMicrophoneActive = false
    @State private var isMuted = false
    @State private var isSpeakerOn = false
    @State private var showToast = false
    @State private var toastTimer: Timer? = nil
    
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
                    if isMicrophoneActive {
                        SoundWaveView(soundLevel: audioManager.soundLevel)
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
                        isMicrophoneActive = false
                        audioManager.stopMonitoring()
                        dismiss()
                    }) {
                        Image(isSpeakerOn ? .stopCallBot : .callBot)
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
        .onDisappear {
            stopToastTimer()
        }
        .onAppear {
            isMicrophoneActive = true
            audioManager.startMonitoring()
            print("Microphone monitoring started automatically")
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

import AVFoundation

class AudioManager: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    private var audioFilePath: URL?
    @Published var soundLevel: Float = -160.0
    
    func startMonitoring() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16
            ]
            
            audioFilePath = FileManager.default.temporaryDirectory.appendingPathComponent("recording.wav")
            audioRecorder = try AVAudioRecorder(url: audioFilePath!, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.audioRecorder?.updateMeters()
                let level = self?.audioRecorder?.averagePower(forChannel: 0) ?? -160.0
                DispatchQueue.main.async {
                    self?.soundLevel = level
                }
            }
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
        }
    }
    
    func stopMonitoring() {
        audioRecorder?.stop()
        audioRecorder = nil
    }
    
    func getAudioFilePath() -> URL? {
        return audioFilePath
    }
}
