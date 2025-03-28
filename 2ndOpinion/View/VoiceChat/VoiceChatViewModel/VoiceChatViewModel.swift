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
    @Published var isMicrophoneActive = false
    @Published var isSpeakerOn = false
    @Published var hasProcessedRecording = false
    @Published var transcribedText = ""
    @Published var aiResponse = ""
    @Published var isSpeaking = false
    @Published var isResponseActive = false
    @Published var isLoading = false {
        didSet { audioManager.setLoading(isLoading) }
    }
    @Published var currentSpeakingText = ""
    @Published var currentUserSpeech = ""
    
    var audioManager = AudioManager()
    private var audioPlayer: AVAudioPlayer?
    private var webSocketTask: URLSessionWebSocketTask?
    private var webSocketSession: URLSession?
    private let apiKey = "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"
    private let speechDelegate = SpeechPlayerDelegate()
    private var sessionId: String?
    private var audioBuffer = Data()
    
    
    init() {
        speechDelegate.onSpeechFinished = { [weak self] in
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                self?.isSpeaking = false
                self?.currentSpeakingText = ""
                self?.startRecording()
            }
        }
        audioManager.onRecordingFinished = { [weak self] in
            Task { @MainActor in
                self?.stopAndProcessRecording()
            }
        }
        startSession()
    }
    
    func stopAndProcessRecording() {
        print("Зупинка та обробка запису...")
        guard !hasProcessedRecording, !isResponseActive else {
            print("Запис уже оброблено або є активна відповідь")
            return
        }
        hasProcessedRecording = true
        isMicrophoneActive = false
        isSpeakerOn = false
        audioManager.stopMonitoring()
        
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000) 
            sendInputAudioBufferCommit()
            print("Надіслано input_audio_buffer.commit")
            sendResponseCreate()
            print("Надіслано response.create з запитом на аудіо та текст")
        }
    }
    
    private func startSession() {
        guard let url = URL(string: "https://api.openai.com/v1/realtime/sessions") else {
            print("Invalid URL for session creation")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": "gpt-4o-mini-realtime-preview",
            "modalities": ["audio", "text"],
            "instructions": "You are a friendly assistant."
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            print("Failed to serialize request body: \(error)")
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            if let error = error {
                print("Failed to start session with error: \(error.localizedDescription)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid response received")
                return
            }
            print("HTTP Status Code: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("No data received from session request")
                return
            }
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("Raw session response: \(responseString)")
            } else {
                print("Failed to decode response data")
            }
            
            if let jsonResponse = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let sessionId = jsonResponse["id"] as? String {
                print("Session ID received: \(sessionId)")
                DispatchQueue.main.async {
                    self?.sessionId = sessionId
                    self?.connectWebSocket(sessionId: sessionId)
                }
            } else {
                print("Failed to parse session ID from response")
            }
        }
        task.resume()
    }
    
    private func connectWebSocket(sessionId: String) {
        let urlString = "wss://api.openai.com/v1/realtime?model=gpt-4o-realtime-preview"
        guard let url = URL(string: urlString) else {
            print("Невірна URL-адреса WebSocket: \(urlString)")
            return
        }
        
        var request = URLRequest(url: url)
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("realtime=v1", forHTTPHeaderField: "OpenAI-Beta")
        
        if let task = webSocketTask, task.state == .running || task.state == .suspended {
            task.cancel(with: .goingAway, reason: nil)
        }
        
        webSocketSession = URLSession(configuration: .default)
        webSocketTask = webSocketSession?.webSocketTask(with: request)
        webSocketTask?.resume()
        print("Ініційовано підключення WebSocket для сесії: \(sessionId)")
        print("Стан WebSocket: \(webSocketTask?.state.rawValue ?? -1)")

//        sendSessionUpdate()
        listenForMessages()
    }

    private func sendWebSocketMessage(_ message: [String: Any]) {
        guard let task = webSocketTask, task.state == .running else {
            print("WebSocket не підключений, повідомлення не надіслано")
            reconnectWebSocket()
            return
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: message),
              let jsonString = String(data: jsonData, encoding: .utf8) else { return }
        
        let messageTask = URLSessionWebSocketTask.Message.string(jsonString)
        task.send(messageTask) { [weak self] error in
            if let error = error {
                print("Помилка надсилання WebSocket: \(error)")
                self?.reconnectWebSocket()
            }
        }
    }
    
    private func reconnectWebSocket() {
        print("Перепідключення WebSocket...")
        if let task = webSocketTask, task.state == .running {
            task.cancel(with: .goingAway, reason: nil)
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if let sessionId = sessionId, webSocketTask?.state != .running {
                connectWebSocket(sessionId: sessionId)
            }
        }
    }
    
    private func sendSessionUpdate() {
        let sessionUpdate: [String: Any] = [
            "type": "session.update",
            "session": [
                "voice": "alloy",
                "instructions": "You are a helpful assistant.",
                "modalities": ["text", "audio"]
            ]
        ]
        sendWebSocketMessage(sessionUpdate)
    }
    
    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleServerEvent(text)
                case .data(let data):
                    print("Received binary data: \(data)")
                @unknown default:
                    break
                }
                self?.listenForMessages()
            case .failure(let error):
                print("WebSocket receive error: \(error)")
                self?.reconnectWebSocket()
            }
        }
    }
    
    private func handleServerEvent(_ text: String) {
        guard let data = text.data(using: .utf8),
              let event = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = event["type"] as? String else {
            print("Не вдалося розпарсити подію")
            return
        }
        switch type {
        case "session.created":
            if let sessionData = event["session"] as? [String: Any], let id = sessionData["id"] as? String {
                print("Сесію створено з ID: \(id)")
                self.sessionId = id
            }
        case "session.updated":
            print("Сесію оновлено")
        case "input_audio_buffer.speech_started":
            print("Мова почалася")
        case "input_audio_buffer.speech_stopped":
            print("Мова зупинилася")
        case "input_audio_buffer.committed":
            print("Аудіобуфер зафіксовано")
        case "conversation.item.created":
            if let item = event["item"] as? [String: Any], let content = item["content"] as? [[String: Any]] {
                print("Створено елемент розмови: \(content)")
            }
        case "response.created":
            print("Відповідь створена")
            isResponseActive = true
        case "response.text.delta":
            isMicrophoneActive = false
            if let text = event["text"] as? String {
                print("Текстова дельта: \(text)")
                self.aiResponse += text
                self.currentSpeakingText += text
            }
        case "response.audio.delta":
            isMicrophoneActive = false
            if let delta = event["delta"] as? String, let audioData = Data(base64Encoded: delta) {
                print("Аудіо дельта: \(audioData.count) байтів")
                audioBuffer.append(audioData)
                print("Поточний розмір audioBuffer: \(audioBuffer.count) байтів")
            }
        case "response.done":
            print("Відповідь завершена, відтворюємо аудіо")
            playBufferedAudio()
            audioBuffer = Data()
            isResponseActive = false
        case "error":
            if let errorData = event["error"] as? [String: Any], let message = errorData["message"] as? String {
                print("Помилка від сервера: \(message)")
                DispatchQueue.main.async {
                    self.aiResponse = "Сталася помилка: \(message)"
                }
            }
        case "response.audio_transcript.delta":
            if let delta = event["delta"] as? String {
                print("Транскрипт аудіо: \(delta)")
                DispatchQueue.main.async {
                    self.transcribedText += delta
                }
            }
        default:
            print("Необроблений тип події: \(type)")
        }
    }
    
    
    private func playBufferedAudio() {
        guard !audioBuffer.isEmpty else {
            print("No audio data to play")
            return
        }
        print("Audio buffer size: \(audioBuffer.count) bytes")
        
        isMicrophoneActive = false
        audioManager.stopMonitoring()
        
        do {
            let sampleRate = 24000
            let channels = 1
            let bitsPerSample = 16
            let wavData = createWAVData(fromPCM: audioBuffer, sampleRate: sampleRate, channels: channels, bitsPerSample: bitsPerSample)
            
            audioPlayer = try AVAudioPlayer(data: wavData)
            audioPlayer?.delegate = speechDelegate
            audioPlayer?.prepareToPlay()
            isSpeaking = true
            audioPlayer?.play()
            
            audioManager.monitorPlayback(audioPlayer!)
            print("Playing audio with \(wavData.count) bytes")
        } catch {
            print("Error playing audio: \(error)")
            isSpeaking = false
        }
    }
    
    
    private func createWAVData(fromPCM pcmData: Data, sampleRate: Int, channels: Int, bitsPerSample: Int) -> Data {
        var wavData = Data()
        
        let dataSize = pcmData.count
        let byteRate = sampleRate * channels * (bitsPerSample / 8)
        let blockAlign = channels * (bitsPerSample / 8)
        let totalSize = dataSize + 44
    
        wavData.append("RIFF".data(using: .ascii)!)
        wavData.append(withUnsafeBytes(of: UInt32(totalSize - 8)) { Data($0) })
        wavData.append("WAVE".data(using: .ascii)!)
        wavData.append("fmt ".data(using: .ascii)!)
        wavData.append(withUnsafeBytes(of: UInt32(16)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt16(1)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt16(channels)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt32(sampleRate)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt32(byteRate)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt16(blockAlign)) { Data($0) })
        wavData.append(withUnsafeBytes(of: UInt16(bitsPerSample)) { Data($0) })
        wavData.append("data".data(using: .ascii)!)
        wavData.append(withUnsafeBytes(of: UInt32(dataSize)) { Data($0) })
        wavData.append(pcmData)
        
        return wavData
    }
    
    func startRecording() {
        print("Starting recording...")
        isMicrophoneActive = true
        isSpeakerOn = true
        hasProcessedRecording = false
        currentUserSpeech = ""
        audioManager.startMonitoring()
        audioManager.onAudioChunk = { [weak self] chunk in
            print("Audio chunk received: \(chunk.count) bytes")
            self?.sendAudioChunk(chunk)
        }
    }
    
    private func sendAudioChunk(_ chunk: Data) {
        let base64Chunk = chunk.base64EncodedString()
        print("Sending audio chunk: \(base64Chunk.prefix(20))... (size: \(chunk.count) bytes)")
        let event: [String: Any] = ["type": "input_audio_buffer.append", "audio": base64Chunk]
        sendWebSocketMessage(event)
    }
    
    private func sendInputAudioBufferCommit() {
        let event: [String: Any] = ["type": "input_audio_buffer.commit"]
        sendWebSocketMessage(event)
    }
    
    private func sendResponseCreate() {
        let event: [String: Any] = [
            "type": "response.create",
            "response": [
                "modalities": ["audio", "text"],
                "instructions": "Respond with a helpful audio message."
            ]
        ]
        sendWebSocketMessage(event)
        print("Надіслано response.create з запитом на аудіо та текст")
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
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        print("Conversation ended")
    }
    
//    deinit {
//        Task { @MainActor in self.endConversation() }
//    }
}
