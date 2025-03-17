//
//  VoiceChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.03.2025.
//

import SwiftUI
import AVFoundation

struct VoiceChatHeaderView: View {
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HStack {
                    Button(action: {

                    }) {
                        Image(systemName: "phone.down.fill")
                            .foregroundColor(.red)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        
                    }) {
                        Image(systemName: "phone.down.fill")
                            .foregroundColor(.red)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                }
                .padding()

                
                VStack(alignment: .center, spacing: 2) {
                    Text("Voice chat")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Text("Tap here to return to voice chat")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .background(Color.black.opacity(0.72))
        .frame(height: 60)
    }
}

#Preview {
    VoiceChatHeaderView()
}


struct VoiceChatView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var audioManager = AudioManager()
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
                
                HStack(spacing: 40) {
                    Button(action: {
                        isMuted.toggle()
                    }) {
                        Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.gray))
                    }
                    
                    Button(action: {
                        isMicrophoneActive = false
                        audioManager.stopMonitoring()
                        dismiss()
                    }) {
                        Image(systemName: "phone.down.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.red))
                    }
                    
                    Button(action: {
                        isSpeakerOn.toggle()
                    }) {
                        Image(systemName: isSpeakerOn ? "speaker.wave.2.fill" : "speaker.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.gray))
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .overlay(
            Button(action: {
                isMicrophoneActive = false
                audioManager.stopMonitoring()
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
        .onDisappear {
            audioManager.stopMonitoring()
            print("Microphone monitoring stopped on disappear")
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
            ForEach(0..<3) { i in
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
