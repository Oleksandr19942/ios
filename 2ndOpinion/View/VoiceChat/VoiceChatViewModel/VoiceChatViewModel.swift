//
//  VoiceChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.03.2025.
//

import AVFoundation
import WhisperKit

class VoiceChatViewModel: ObservableObject {
    @Published var isMicrophoneActive = false
    @Published var isSpeakerOn = false
    @Published var hasProcessedRecording = false
    @Published var transcribedText = ""
    @Published var aiResponse = ""
    @Published var isSpeaking = false
    @Published var isLoading = false
    @Published var currentSpeakingText = ""
    @Published var currentUserSpeech = ""
    let audioManager = AudioManager()
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var whisperKit: WhisperKit?

    init() {
        let delegate = SpeechSynthesizerDelegate.shared
        speechSynthesizer.delegate = delegate
        delegate.onSpeechFinished = { [weak self] in
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000) 
                self?.startRecording()
                self?.currentSpeakingText = ""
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
        setupAudioManager()
    }
    
    private func setupAudioManager() {
        audioManager.onRecordingFinished = { [weak self] in
            self?.stopAndProcessRecording()
        }
    }

    func startRecording() {
        isMicrophoneActive = true
        isSpeakerOn = true
        hasProcessedRecording = false
        audioManager.startMonitoring()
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
            self?.isLoading = false
            self?.currentSpeakingText = ""
            self?.currentUserSpeech = ""
        }
        audioManager.stopMonitoring()
        speechSynthesizer.stopSpeaking(at: .immediate)
        print("Діалог завершено")
    }

    func speakText(_ text: String) {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            if audioSession.category != .playAndRecord {
                try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                try audioSession.setActive(true)
                print("Аудіосесія налаштована на playAndRecord з defaultToSpeaker")
            } else {
                try audioSession.setActive(true)
                print("Аудіосесія вже налаштована на playAndRecord, активовано")
            }
            print("Починаємо відтворення: \(text)")
        } catch {
            print("Помилка налаштування аудіосесії: \(error)")
        }
        
        DispatchQueue.main.async { [weak self] in
            self?.isSpeaking = true
            self?.currentSpeakingText = text
        }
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
                guard let audioPath = audioManager.getAudioFilePath(), FileManager.default.fileExists(atPath: audioPath.path) else {
                    print("Аудіофайл не знайдено")
                    speakText("No audio recorded. Please try again.")
                    return
                }
                
                guard let whisperKit = whisperKit else {
                    print("WhisperKit ще не ініціалізовано")
                    transcribedText = "Помилка: WhisperKit не готовий"
                    speakText("Sorry, I'm not ready yet. Please try again.")
                    return
                }
                
                let transcription = try await whisperKit.transcribe(audioPath: audioPath.path)?.text ?? "Не вдалося транскрибувати"
                DispatchQueue.main.async { [weak self] in
                    self?.transcribedText = transcription
                    self?.currentUserSpeech = transcription
                }
                print("Транскрибований текст: \(transcription)")
                
                if transcription.count > 5 && transcription != "Не вдалося транскрибувати" {
                    DispatchQueue.main.async { [weak self] in
                        self?.isLoading = true
                    }
                    await getAIResponse(for: transcription)
                    DispatchQueue.main.async { [weak self] in
                        self?.isLoading = false
                    }
                } else {
                    speakText("I didn't hear anything meaningful. Please try again.")
                    DispatchQueue.main.async { [weak self] in
                        self?.currentUserSpeech = ""
                    }
                }
            } catch {
                print("Помилка транскрибування: \(error)")
                transcribedText = "Помилка транскрибування"
                speakText("Error processing your voice. Please try again.")
                DispatchQueue.main.async { [weak self] in
                    self?.currentUserSpeech = ""
                }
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
            "max_tokens": 500
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let message = choices.first?["message"] as? [String: Any],
               let text = message["content"] as? String {
                DispatchQueue.main.async { [weak self] in
                    self?.aiResponse = text
                }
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
    
    deinit {
        endConversation()
    }
}
