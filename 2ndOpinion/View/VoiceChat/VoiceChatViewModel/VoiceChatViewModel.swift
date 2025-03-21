//
//  VoiceChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.03.2025.
//

import AVFoundation
import WhisperKit

@MainActor
class VoiceChatViewModel: ObservableObject {
    @Published var isMicrophoneActive = false
    @Published var isSpeakerOn = false
    @Published var hasProcessedRecording = false
    @Published var transcribedText = ""
    @Published var aiResponse = ""
    @Published var isSpeaking = false
    @Published var isLoading = false {
        didSet {
            audioManager.setLoading(isLoading) 
        }
    }
    @Published var currentSpeakingText = ""
    @Published var currentUserSpeech = ""
    var audioManager = AudioManager()
    private var audioPlayer: AVAudioPlayer?
    private var whisperKit: WhisperKit?
    private let speechDelegate = SpeechPlayerDelegate()
    
    init() {
        speechDelegate.onSpeechFinished = { [weak self] in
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
            Task { @MainActor in
                self?.stopAndProcessRecording()
            }
        }
    }
    
    func startRecording() {
        isMicrophoneActive = true
        isSpeakerOn = true
        hasProcessedRecording = false
        currentUserSpeech = ""
        audioManager.startMonitoring()
        print("Початок запису")
    }
    
    func stopAndProcessRecording() {
        guard !hasProcessedRecording else { return }
        hasProcessedRecording = true
        isMicrophoneActive = false
        isSpeakerOn = false
        isLoading = true
        audioManager.stopMonitoring()
        print("Зупинка запису")
        transcribeAndRespond()
    }
    
    func endConversation() {
        isMicrophoneActive = false
        isSpeakerOn = false
        isSpeaking = false
        isLoading = false
        currentSpeakingText = ""
        currentUserSpeech = ""
        audioManager.stopMonitoring()
        audioPlayer?.stop()
        print("Діалог завершено")
    }
    
    func speakText(_ text: String) async {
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
            let apiKey = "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"
            let url = URL(string: "https://api.openai.com/v1/audio/speech")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            
            let body: [String: Any] = [
                "model": "tts-1",
                "input": text,
                "voice": "alloy"
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, _) = try await URLSession.shared.data(for: request)
            
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.delegate = speechDelegate
            isSpeaking = true
            currentSpeakingText = text
            audioPlayer?.play()
            audioManager.monitorPlayback(audioPlayer!)
            print("Починаємо відтворення: \(text)")
        } catch {
            print("Помилка синтезу або відтворення: \(error)")
            isSpeaking = false
            currentSpeakingText = ""
        }
    }
    
    private func transcribeAndRespond() {
        Task {
            do {
                guard let audioPath = audioManager.getAudioFilePath(), FileManager.default.fileExists(atPath: audioPath.path) else {
                    print("Аудіофайл не знайдено")
                    await speakText("No audio recorded. Please try again.")
                    currentUserSpeech = ""
                    return
                }
                
                guard let whisperKit = whisperKit else {
                    print("WhisperKit ще не ініціалізовано")
                    transcribedText = "Помилка: WhisperKit не готовий"
                    await speakText("Sorry, I'm not ready yet. Please try again.")
                    currentUserSpeech = ""
                    return
                }
                
                currentUserSpeech = "Processing..."
                let transcription = try await whisperKit.transcribe(audioPath: audioPath.path)?.text ?? "Не вдалося транскрибувати"
                transcribedText = transcription
                currentUserSpeech = transcription
                print("Транскрибований текст: \(transcription)")
                
                if transcription.count > 5 && transcription != "Не вдалося транскрибувати" {
                    isLoading = true
                    await getAIResponse(for: transcription)
                    isLoading = false
                } else {
                    print("Текст порожній або короткий")
                    await speakText("I didn't hear anything meaningful. Please try again.")
                    currentUserSpeech = ""
                }
            } catch {
                print("Помилка транскрибування: \(error)")
                transcribedText = "Помилка транскрибування"
                await speakText("Error processing your voice. Please try again.")
                currentUserSpeech = ""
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
                aiResponse = text
                print("Відповідь AI: \(text)")
                await speakText(text)
            } else {
                print("Помилка парсингу відповіді")
                await speakText("Sorry, I couldn't process the response. Please try again.")
            }
        } catch {
            print("Помилка запиту до API: \(error)")
            await speakText("Error connecting to the AI. Please try again.")
        }
    }
    
    deinit {
        Task { @MainActor in
            self.endConversation()
        }
    }
}
