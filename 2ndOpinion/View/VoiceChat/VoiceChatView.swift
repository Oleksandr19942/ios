//
//  VoiceChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.03.2025.
//

import SwiftUI
import AVFoundation
import WhisperKit

class VoiceChatManager: ObservableObject {
    @Published var isMicrophoneActive = false
    @Published var isSpeakerOn = false
    @Published var hasProcessedRecording = false
    @Published var transcribedText = ""
    @Published var aiResponse = ""
    @Published var isSpeaking = false
     let audioManager = AudioManager()
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var whisperKit: WhisperKit?

    init() {
        let delegate = SpeechSynthesizerDelegate.shared
        speechSynthesizer.delegate = delegate
        delegate.onSpeechFinished = { [weak self] in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.startRecording()
            }
        }
        Task {
            do {
                whisperKit = try await WhisperKit()
                print("WhisperKit успішно ініціалізовано")
            } catch {
                print("Помилка ініціалізації WhisperKit: \(error)")
            }
        }
    }

    func startRecording() {
        isMicrophoneActive = true
        isSpeakerOn = true
        hasProcessedRecording = false
        audioManager.startMonitoring()
        audioManager.onRecordingFinished = { [weak self] in
            self?.stopAndProcessRecording()
        }
        print("Початок запису")
    }

    func stopAndProcessRecording() {
        guard !hasProcessedRecording else { return }
        hasProcessedRecording = true
        isMicrophoneActive = false
        isSpeakerOn = false
        audioManager.stopMonitoring()
        print("Зупинка запису")
        transcribeAndRespond()
    }
    
    func endConversation() {
        DispatchQueue.main.async { [weak self] in
            self?.isMicrophoneActive = false
            self?.isSpeakerOn = false
            self?.isSpeaking = false
        }
        audioManager.stopMonitoring()
        speechSynthesizer.stopSpeaking(at: .immediate)
        print("Діалог завершено")
    }

    func speakText(_ text: String) {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
            print("Починаємо відтворення: \(text)")
        } catch {
            print("Помилка налаштування аудіосесії: \(error)")
        }
        
        isSpeaking = true
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        speechSynthesizer.speak(utterance)
    }

    private func transcribeAndRespond() {
        Task {
            do {
                if let audioPath = audioManager.getAudioFilePath() {
                    let fileExists = FileManager.default.fileExists(atPath: audioPath.path)
                    let fileSize = try? FileManager.default.attributesOfItem(atPath: audioPath.path)[.size] as? Int
                    print("Файл існує: \(fileExists), розмір: \(fileSize ?? 0) байт")
                    
                    if let whisperKit = whisperKit {
                        let transcription = try await whisperKit.transcribe(audioPath: audioPath.path)?.text
                        transcribedText = transcription ?? "Не вдалося транскрибувати"
                        print("Транскрибований текст: \(transcribedText)")
                        if !transcribedText.isEmpty && transcribedText != "Не вдалося транскрибувати" && transcribedText.count > 5 {
                            await getAIResponse(for: transcribedText)
                        } else {
                            print("Текст порожній або короткий")
                            speakText("I didn't hear anything meaningful. Please try again.")
                        }
                    } else {
                        print("WhisperKit ще не ініціалізовано")
                        transcribedText = "Помилка: WhisperKit не готовий"
                        speakText("Sorry, I'm not ready yet. Please try again.")
                    }
                }
            } catch {
                print("Помилка транскрибування: \(error)")
                transcribedText = "Помилка транскрибування"
                speakText("Error processing your voice. Please try again.")
            }
        }
    }

    private func getAIResponse(for input: String) async {
        let apiKey = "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"
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [["role": "user", "content": input]],
            "max_tokens": 100
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let message = choices.first?["message"] as? [String: Any],
               let text = message["content"] as? String {
                aiResponse = text
                print("Відповідь AI: \(text)")
                speakText(text)
            } else {
                print("Помилка парсингу відповіді")
                speakText("Sorry, I couldn't process the response. Please try again.")
            }
        } catch {
            print("Помилка запиту до API: \(error)")
            speakText("Error connecting to the AI. Please try again.")
        }
    }
}

struct VoiceChatView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var manager = VoiceChatManager()
    @Binding var showVoiceChatHeader: Bool
    @State private var isMuted = false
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
                    if manager.isMicrophoneActive {
                        SoundWaveView(soundLevel: manager.audioManager.soundLevel)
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
                        manager.endConversation()
                        dismiss()
                        showVoiceChatHeader = false
                    }) {
                        Image(manager.isMicrophoneActive ? .stopCallBot : .callBot)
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
            manager.startRecording()
        }
        .onDisappear {
            stopToastTimer()
            manager.audioManager.stopMonitoring()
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

class SpeechSynthesizerDelegate: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechSynthesizerDelegate()
    var onSpeechFinished: (() -> Void)?

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        print("Почалося відтворення")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        print("Відтворення завершено")
        onSpeechFinished?()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        print("Відтворення скасовано")
        onSpeechFinished?()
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
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    var isRecording = false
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
                audioSession.requestRecordPermission { granted in
                    if granted {
                        DispatchQueue.main.async {
                            self.startMonitoring()
                        }
                    } else {
                        self.isRecording = false
                    }
                }
                return
            @unknown default:
                isRecording = false
                return
            }
            
            try audioSession.setCategory(.playAndRecord, mode: .default)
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
            monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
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
        if let path = audioFilePath {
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
}
