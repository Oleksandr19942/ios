//
//  VoiceChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.03.2025.
//

import Foundation
import AVFoundation

@MainActor
class VoiceChatViewModel: ObservableObject {
    @Published var isMicrophoneActive = true 
    @Published var isSpeakerOn = false
    @Published var hasProcessedRecording = false
    @Published var transcribedText = ""
    @Published var aiResponse = ""
    @Published var isSpeaking = false
    @Published var isResponseActive = false
    @Published var isLoading = false
    @Published var soundLevel: Float = -60.0
    @Published var currentSpeakingText = ""
    @Published var currentUserSpeech = ""
    
    private let webSocketManager: WebSocketManager
    private let audioRecorder: AudioRecorder
    private let audioPlayer: AudioPlayer
    private var audioBuffer = Data()
    private var inputAudioChunks: [Data] = []
    
    init() {
        let speechDelegate = SpeechPlayerDelegate()
        webSocketManager = WebSocketManager(apiKey: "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")
        audioRecorder = AudioRecorder()
        audioPlayer = AudioPlayer(delegate: speechDelegate)
        
        speechDelegate.onSpeechFinished = { [weak self] in
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self = self else { return }
                self.isSpeaking = false
                self.currentSpeakingText = ""
                self.audioRecorder.stopRecording()
                self.hasProcessedRecording = false
                self.soundLevel = -60.0
                if self.isMicrophoneActive {
                    self.startRecording()
                }
            }
        }
        setupWebSocketListeners()
    }
    
    func startRecording() {
        guard isMicrophoneActive else {
            print("Запис не запущено: мікрофон вимкнено")
            return
        }
        
        print("Starting recording...")
        isSpeakerOn = true
        hasProcessedRecording = false
        currentUserSpeech = ""
        inputAudioChunks.removeAll()
        
        audioRecorder.startRecording(
            onAudioChunk: { [weak self] chunk in
                self?.inputAudioChunks.append(chunk)
            },
            onLevelUpdate: { [weak self] level in
                DispatchQueue.main.async {
                    self?.soundLevel = level
//                    print("Received level: \(level)")
                    self?.audioRecorder.checkForSilence(level: level) {
                        self?.stopAndProcessRecording()
                    }
                }
            }
        )
    }
    
    func stopAndProcessRecording() {
        print("Зупинка та обробка запису...")
        print("hasProcessedRecording: \(hasProcessedRecording), isResponseActive: \(isResponseActive)")
        guard !hasProcessedRecording, !isResponseActive else {
            print("Запис уже оброблено або є активна відповідь")
            return
        }
        
        hasProcessedRecording = true
        isSpeakerOn = false
        audioRecorder.stopRecording()
        
        Task { @MainActor in
            let combinedAudio = inputAudioChunks.reduce(Data()) { $0 + $1 }
            print("Об’єднано аудіо: \(combinedAudio.count) байтів")
            
            let audioSession = AVAudioSession.sharedInstance()
            let inputSampleRate = audioSession.sampleRate
            let targetSampleRate = 24000.0
            let finalAudio = inputSampleRate != targetSampleRate ? AudioConverter.convert(combinedAudio, fromSampleRate: inputSampleRate, toSampleRate: targetSampleRate) : combinedAudio
            
            let base64Audio = finalAudio.base64EncodedString()
            let itemId = "user-audio-\(Int.random(in: 1000...9999))"
            let createItemEvent: [String: Any] = [
                "type": "conversation.item.create",
                "item": [
                    "id": itemId,
                    "type": "message",
                    "role": "user",
                    "content": [
                        [
                            "type": "input_audio",
                            "audio": base64Audio
                        ]
                    ]
                ]
            ]
            webSocketManager.sendMessage(createItemEvent)
            print("Надіслано conversation.item.create з ID: \(itemId)")
            
            isLoading = true
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            sendResponseCreate()
        }
    }
    
    private func setupWebSocketListeners() {
        webSocketManager.listenForMessages { [weak self] text in
            guard let self = self, let event = self.webSocketManager.handleServerEvent(text),
                  let type = event["type"] as? String else { return }
            
            switch type {
            case "session.created", "session.updated":
                print("Сесію створено або оновлено")
            case "conversation.item.created":
                if let item = event["item"] as? [String: Any],
                   let content = item["content"] as? [[String: Any]],
                   let firstContent = content.first,
                   let transcript = firstContent["transcript"] as? String {
                    DispatchQueue.main.async {
                        self.transcribedText = transcript == "<null>" ? "Транскрипція не вдалася" : transcript
                    }
                }
            case "response.audio.delta":
                if let delta = event["delta"] as? String, let audioData = Data(base64Encoded: delta) {
                    audioBuffer.append(audioData)
                }
            case "response.audio_transcript.delta":
                if let delta = event["delta"] as? String {
                    DispatchQueue.main.async {
                        self.aiResponse += delta
                    }
                }
            case "response.done":
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.isSpeaking = true
                    self.audioPlayer.playAudio(self.audioBuffer, sampleRate: 24000) { level in
                        DispatchQueue.main.async {
                            if self.isSpeaking { 
                                self.soundLevel = level
                            }
                        }
                    }
                    self.audioBuffer = Data()
                    self.isResponseActive = false
                }
            case "error":
                if let errorData = event["error"] as? [String: Any], let message = errorData["message"] as? String {
                    print("Помилка від сервера: \(message)")
                    DispatchQueue.main.async {
                        self.aiResponse = "Сталася помилка: \(message)"
                        self.isLoading = false
                    }
                }
            default:
                break
            }
        }
    }
    
    private func sendResponseCreate() {
        let event: [String: Any] = [
            "type": "response.create",
            "response": [
                "modalities": ["audio", "text"],
                "instructions": "Respond with a helpful audio message based on the user's input."
            ]
        ]
        webSocketManager.sendMessage(event)
        print("Надіслано response.create")
    }
    
    func muteOrUnmuteMicrophone() {
        if isMicrophoneActive {
            audioRecorder.stopRecording()
            isMicrophoneActive = false
            print("Мікрофон вимкнено")
        } else {
            isMicrophoneActive = true
            startRecording()
            print("Мікрофон увімкнено")
        }
    }
    
    func endConversation() {
        isSpeakerOn = false
        isSpeaking = false
        isLoading = false
        currentSpeakingText = ""
        currentUserSpeech = ""
        audioRecorder.stopRecording()
        audioPlayer.stop()
        webSocketManager.terminate()
        print("Conversation ended")
    }
}
