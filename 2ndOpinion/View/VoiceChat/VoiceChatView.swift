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
                    if voiceChatViewModel.isMicrophoneActive {
                        SoundWaveView(soundLevel: voiceChatViewModel.audioManager.soundLevel)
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

import AVFoundation

class AudioManager: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    @Published var soundLevel: Float = -160.0
    @Published var isRecording = false
    private var audioFilePath: URL?
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    var onRecordingFinished: (() -> Void)?

    func startMonitoring() {
        guard !isRecording else { return }
        isRecording = true
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            switch audioSession.recordPermission {
            case .granted:
                print("Дозвіл на мікрофон отримано")
            case .denied:
                print("Дозвіл на мікрофон відхилено")
                isRecording = false
                return
            case .undetermined:
                audioSession.requestRecordPermission { [weak self] granted in
                    if granted {
                        DispatchQueue.main.async {
                            self?.startMonitoring()
                        }
                    } else {
                        self?.isRecording = false
                    }
                }
                return
            @unknown default:
                isRecording = false
                return
            }
            
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16
            ]
            
            audioFilePath = FileManager.default.temporaryDirectory.appendingPathComponent("recording.wav")
            if FileManager.default.fileExists(atPath: audioFilePath!.path) {
                try FileManager.default.removeItem(at: audioFilePath!)
                print("Старий аудіофайл видалено: \(audioFilePath!.path)")
            }
            
            audioRecorder = try AVAudioRecorder(url: audioFilePath!, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            print("Шлях до аудіофайлу: \(audioFilePath!.path)")
            
            monitoringTimer?.invalidate()
            monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                self.audioRecorder?.updateMeters()
                let level = self.audioRecorder?.averagePower(forChannel: 0) ?? -160.0
                DispatchQueue.main.async {
                    self.soundLevel = level
                    self.checkForSilence(level: level)
                }
            }
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
            isRecording = false
        }
    }
    
    func stopMonitoring() {
        guard isRecording else { return }
        isRecording = false
        
        audioRecorder?.stop()
        silenceTimer?.invalidate()
        monitoringTimer?.invalidate()
        silenceTimer = nil
        monitoringTimer = nil
        audioRecorder = nil
        
        if let path = audioFilePath, FileManager.default.fileExists(atPath: path.path) {
            print("Зупинено запис, файл збережено за шляхом: \(path.path)")
        }
    }
    
    func getAudioFilePath() -> URL? {
        return audioFilePath
    }
    
    private func checkForSilence(level: Float) {
        let silenceThreshold: Float = -30.0
        let silenceDuration: TimeInterval = 2.0
        
        if level < silenceThreshold {
            if silenceTimer == nil {
                silenceTimer = Timer.scheduledTimer(withTimeInterval: silenceDuration, repeats: false) { [weak self] _ in
                    guard let self = self else { return }
                    self.stopMonitoring()
                    self.onRecordingFinished?()
                }
            }
        } else {
            silenceTimer?.invalidate()
            silenceTimer = nil
        }
    }
    
    deinit {
        stopMonitoring()
        if let path = audioFilePath, FileManager.default.fileExists(atPath: path.path) {
            try? FileManager.default.removeItem(at: path)
            print("Тимчасовий файл видалено при знищенні AudioManager")
        }
    }
}
