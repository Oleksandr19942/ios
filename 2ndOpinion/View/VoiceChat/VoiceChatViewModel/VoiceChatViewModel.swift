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
    @Published var isLoading = false
    @Published var soundLevel: Float = -160.0
    
    @Published var currentSpeakingText = ""
    @Published var currentUserSpeech = ""
    
    private var audioPlayer: AVAudioPlayer?
    private var audioEngine: AVAudioEngine?
    private var webSocketTask: URLSessionWebSocketTask?
    private var webSocketSession: URLSession?
    private let apiKey = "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"
    private let speechDelegate = SpeechPlayerDelegate()
    private var audioBuffer = Data()
    private var inputAudioChunks: [Data] = []
    private var isWebSocketConnected = false
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    private var isTerminated = false
    
    init() {
        speechDelegate.onSpeechFinished = { [weak self] in
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                self?.isSpeaking = false
                self?.currentSpeakingText = ""
                self?.startRecording()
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
        stopMonitoring()
        
        Task { @MainActor in
            try? await waitForWebSocketConnection()
            
            let combinedAudio = inputAudioChunks.reduce(Data()) { $0 + $1 }
            print("Об’єднано аудіо: \(combinedAudio.count) байтів")
            
            let audioSession = AVAudioSession.sharedInstance()
            let inputSampleRate = audioSession.sampleRate
            let targetSampleRate = 24000.0
            let finalAudio = inputSampleRate != targetSampleRate ? convertAudio(combinedAudio, fromSampleRate: inputSampleRate, toSampleRate: targetSampleRate) : combinedAudio
            
            let base64Audio = finalAudio.base64EncodedString()
            print("Закодовано в base64: \(base64Audio.count) символів")
            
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
            sendWebSocketMessage(createItemEvent)
            print("Надіслано conversation.item.create з ID: \(itemId)")
            
            isLoading = true
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            sendResponseCreate()
            print("Надіслано response.create з запитом на аудіо та текст")
        }
    }
    
    private func startSession() {
        guard let url = URL(string: "wss://api.openai.com/v1/realtime?model=gpt-4o-realtime-preview") else {
            print("Invalid URL for WebSocket")
            return
        }
        
        var request = URLRequest(url: url)
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("realtime=v1", forHTTPHeaderField: "OpenAI-Beta")
        
        webSocketSession = URLSession(configuration: .default)
        webSocketTask = webSocketSession?.webSocketTask(with: request)
        webSocketTask?.resume()
        print("Ініційовано підключення WebSocket")
        isWebSocketConnected = false
        listenForMessages()
        sendSessionUpdate()
    }
    
    private func sendSessionUpdate() {
        let sessionUpdate: [String: Any] = [
            "type": "session.update",
            "session": [
                "modalities": ["text", "audio"],
                "instructions": "You are a helpful assistant. Listen to the user's audio input, transcribe it, and provide a relevant response based on what they say."
            ]
        ]
        sendWebSocketMessage(sessionUpdate)
        print("Надіслано session.update")
    }
    
    private func sendWebSocketMessage(_ message: [String: Any]) {
        guard !isTerminated else {
            print("WebSocket message not sent: conversation terminated")
            return
        }
        guard let task = webSocketTask, task.state == .running else {
            print("WebSocket не підключений, повідомлення не надіслано: \(message["type"] ?? "невідомо")")
            reconnectWebSocket()
            return
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: message),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("Не вдалося серіалізувати повідомлення")
            return
        }
        
        let messageTask = URLSessionWebSocketTask.Message.string(jsonString)
        task.send(messageTask) { [weak self] error in
            if let error = error {
                print("Помилка надсилання WebSocket: \(error)")
                self?.reconnectWebSocket()
            } else {
                print("Повідомлення успішно надіслано: \(message["type"] ?? "невідомо")")
            }
        }
    }
    
    private func waitForWebSocketConnection() async throws {
        guard let task = webSocketTask else {
            reconnectWebSocket()
            return
        }
        if task.state != .running {
            print("Чекаємо підключення WebSocket...")
            for _ in 0..<10 {
                try await Task.sleep(nanoseconds: 500_000_000)
                if task.state == .running {
                    isWebSocketConnected = true
                    print("WebSocket підключено")
                    return
                }
            }
            print("Не вдалося підключити WebSocket вчасно")
            reconnectWebSocket()
        }
    }
    
    private func reconnectWebSocket() {
        guard !isTerminated else {
            print("WebSocket not reconnected: conversation fully terminated")
            return
        }
        print("Перепідключення WebSocket...")
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        isWebSocketConnected = false
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            startSession()
        }
    }
    
    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self, !self.isTerminated else {
                print("Stopped listening: conversation terminated")
                return
            }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self.handleServerEvent(text)
                case .data(let data):
                    print("Received binary data: \(data)")
                @unknown default:
                    break
                }
                self.listenForMessages()
            case .failure(let error):
                print("WebSocket receive error: \(error)")
                self.reconnectWebSocket()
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
            print("Сесію створено")
            isWebSocketConnected = true
        case "session.updated":
            print("Сесію оновлено")
            isWebSocketConnected = true
        case "conversation.item.created":
            if let item = event["item"] as? [String: Any],
               let content = item["content"] as? [[String: Any]],
               let firstContent = content.first,
               let transcript = firstContent["transcript"] as? String {
                DispatchQueue.main.async { [weak self] in
                    self?.transcribedText = transcript == "<null>" ? "Транскрипція не вдалася" : transcript
                }
            }
        case "response.created":
            DispatchQueue.main.async { [weak self] in
                self?.isResponseActive = true
            }
        case "response.audio.delta":
            if let delta = event["delta"] as? String, let audioData = Data(base64Encoded: delta) {
                audioBuffer.append(audioData)
            }
        case "response.audio_transcript.delta":
            if let delta = event["delta"] as? String {
                DispatchQueue.main.async { [weak self] in
                    self?.aiResponse += delta
                }
            }
        case "response.done":
            DispatchQueue.main.async {
                self.isLoading = false
            }
            playBufferedAudio()
            audioBuffer = Data()
            DispatchQueue.main.async { [weak self] in
                self?.isResponseActive = false
            }
        case "error":
            if let errorData = event["error"] as? [String: Any], let message = errorData["message"] as? String {
                print("Помилка від сервера: \(message)")
                DispatchQueue.main.async { [weak self] in
                    self?.aiResponse = "Сталася помилка: \(message)"
                    self?.isLoading = false
                }
            }
        default:
            print("")
            //            Необроблений тип події: \(type)
        }
    }
    
    private func playBufferedAudio() {
        guard !audioBuffer.isEmpty else {
            print("No audio data to play")
            return
        }
        print("Audio buffer size: \(audioBuffer.count) bytes")
        DispatchQueue.main.async {
            self.isMicrophoneActive = false
        }
        stopMonitoring()
        
        
        do {
            let sampleRate = 24000
            let channels = 1
            let bitsPerSample = 16
            let wavData = createWAVData(fromPCM: audioBuffer, sampleRate: sampleRate, channels: channels, bitsPerSample: bitsPerSample)
            print("WAV data created: \(wavData.count) bytes")
            
            audioPlayer = try AVAudioPlayer(data: wavData)
            audioPlayer?.delegate = speechDelegate
            audioPlayer?.isMeteringEnabled = true
            audioPlayer?.prepareToPlay()
            DispatchQueue.main.async { [weak self] in
                self?.isSpeaking = true
                print("Preparing playback, isMeteringEnabled: \(self?.audioPlayer?.isMeteringEnabled ?? false)")
            }
            let didPlay = audioPlayer?.play() ?? false
            if didPlay {
                print("Playback started successfully with \(wavData.count) bytes")
                startPlaybackMonitoring()
            } else {
                print("Failed to start playback")
                DispatchQueue.main.async { [weak self] in
                    self?.isSpeaking = false
                }
            }
        } catch {
            print("Error playing audio: \(error)")
            DispatchQueue.main.async { [weak self] in
                self?.isSpeaking = false
            }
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
        DispatchQueue.main.async { [weak self] in
            self?.isMicrophoneActive = true
            self?.isSpeakerOn = true
            self?.hasProcessedRecording = false
            self?.currentUserSpeech = ""
        }
        inputAudioChunks.removeAll()
        startMonitoring()
    }
    
    private func startMonitoring() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            switch audioSession.recordPermission {
            case .granted:
                print("Microphone permission received")
            case .denied:
                print("Microphone permission denied")
                return
            case .undetermined:
                audioSession.requestRecordPermission { [weak self] granted in
                    if granted {
                        DispatchQueue.main.async {
                            self?.startRecording()
                        }
                    }
                }
                return
            @unknown default:
                return
            }
            
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setPreferredSampleRate(24000)
            try audioSession.setActive(true)
            
            let actualSampleRate = audioSession.sampleRate
            print("Actual sample rate after setting: \(actualSampleRate)")
            
            audioEngine = AVAudioEngine()
            let inputNode = audioEngine!.inputNode
            let hardwareFormat = inputNode.outputFormat(forBus: 0)
            print("Hardware sample rate: \(hardwareFormat.sampleRate), channel count: \(hardwareFormat.channelCount)")
            
            let recordingFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: hardwareFormat.sampleRate, channels: 1, interleaved: false)!
            
            inputNode.installTap(onBus: 0, bufferSize: 4800, format: recordingFormat) { [weak self] (buffer, time) in
                guard let self = self else { return }
                let data = self.audioBufferToData(buffer)
                self.sendAudioChunk(data)
            }
            
            audioEngine!.prepare()
            try audioEngine!.start()
            startLevelMonitoring()
            print("Audio monitoring started")
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
            DispatchQueue.main.async { [weak self] in
                self?.isMicrophoneActive = false
            }
        }
    }
    
    private func stopMonitoring() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        silenceTimer?.invalidate()
        silenceTimer = nil
        monitoringTimer?.invalidate()
        monitoringTimer = nil
    }
    
    private func audioBufferToData(_ buffer: AVAudioPCMBuffer) -> Data {
        let channelCount = Int(buffer.format.channelCount)
        let frameLength = Int(buffer.frameLength)
        let data = NSMutableData()
        
        if let int16ChannelData = buffer.int16ChannelData {
            for i in 0..<channelCount {
                let channelData = int16ChannelData[i]
                var maxSample: Int = 0
                for j in 0..<frameLength {
                    var sample = channelData[j]
                    data.append(&sample, length: MemoryLayout<Int16>.size)
                    maxSample = max(maxSample, abs(Int(sample)))
                }
                let sampleLevel = Float(maxSample) / 32768.0 * 160.0 - 160.0
                DispatchQueue.main.async { [weak self] in
                    self?.soundLevel = sampleLevel
                    print("Recording sound level: \(self?.soundLevel ?? -160.0), maxSample: \(maxSample)")
                }
            }
        } else {
            print("int16ChannelData is nil")
        }
        return data as Data
    }
    
    private func sendAudioChunk(_ chunk: Data) {
        inputAudioChunks.append(chunk)
    }
    
    private func sendResponseCreate() {
        let event: [String: Any] = [
            "type": "response.create",
            "response": [
                "modalities": ["audio", "text"],
                "instructions": "Respond with a helpful audio message based on the user's input."
            ]
        ]
        sendWebSocketMessage(event)
        print("Надіслано response.create з запитом на аудіо та текст")
    }
    
    private func startLevelMonitoring() {
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if self.isMicrophoneActive {
                    self.checkForSilence(level: self.soundLevel)
                } else if self.isLoading {
                    self.soundLevel = -50.0 + Float(sin(Date().timeIntervalSince1970 * 2)) * 10.0
                    print("Loading sound level: \(self.soundLevel)")
                } else if !self.isSpeaking {
                    self.soundLevel = -160.0
                    print("Reset sound level: \(self.soundLevel)")
                }
            }
        }
    }
    
    private func startPlaybackMonitoring() {
        monitoringTimer?.invalidate()
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.audioPlayer else {
                print("No audio player available in playback monitoring")
                return
            }
            DispatchQueue.main.async {
                if player.isPlaying {
                    player.updateMeters()
                    let level = player.averagePower(forChannel: 0)
                    self.soundLevel = level
                    print("Playback sound level: \(self.soundLevel), isPlaying: \(player.isPlaying), avgPower: \(level)")
                } else {
                    self.soundLevel = -160.0
                    print("Playback stopped, sound level reset: \(self.soundLevel)")
                }
            }
        }
        RunLoop.main.add(monitoringTimer!, forMode: .common)
        print("Playback monitoring timer started")
    }
    
    private func checkForSilence(level: Float) {
        let silenceThreshold: Float = -30.0
        let silenceDuration: TimeInterval = 2.0
        
        if level < silenceThreshold {
            if silenceTimer == nil {
                silenceTimer = Timer.scheduledTimer(withTimeInterval: silenceDuration, repeats: false) { [weak self] _ in
                    guard let self = self else { return }
                    self.stopAndProcessRecording()
                }
            }
        } else {
            silenceTimer?.invalidate()
            silenceTimer = nil
        }
    }
    
    private func convertAudio(_ audioData: Data, fromSampleRate: Double, toSampleRate: Double) -> Data {
        let sampleCount = audioData.count / MemoryLayout<Int16>.size
        let newSampleCount = Int(Double(sampleCount) * toSampleRate / fromSampleRate)
        var newData = Data(capacity: newSampleCount * MemoryLayout<Int16>.size)
        
        audioData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
            let samples = buffer.bindMemory(to: Int16.self)
            for i in 0..<newSampleCount {
                let oldIndex = Double(i) * fromSampleRate / toSampleRate
                let lowerIndex = Int(oldIndex)
                let fraction = oldIndex - Double(lowerIndex)
                
                if lowerIndex + 1 < sampleCount {
                    let lowerSample = Double(samples[lowerIndex])
                    let upperSample = Double(samples[lowerIndex + 1])
                    let interpolatedSample = Int16(lowerSample + (upperSample - lowerSample) * fraction)
                    newData.append(contentsOf: withUnsafeBytes(of: interpolatedSample) { Array($0) })
                } else if lowerIndex < sampleCount {
                    newData.append(contentsOf: withUnsafeBytes(of: samples[lowerIndex]) { Array($0) })
                }
            }
        }
        return newData
    }
    
    func endConversation() {
        DispatchQueue.main.async { [weak self] in
            self?.isMicrophoneActive = false
            self?.isSpeakerOn = false
            self?.isSpeaking = false
            self?.isLoading = false
            self?.currentSpeakingText = ""
            self?.currentUserSpeech = ""
            self?.isTerminated = true
        }
        stopMonitoring()
        audioPlayer?.stop()
        audioPlayer = nil
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        webSocketSession = nil
        print("Conversation ended")
    }
}
