//
//  AudioManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.03.2025.
//

import AVFoundation

class AudioManager: ObservableObject {
    private var audioEngine: AVAudioEngine?
    private var audioPlayer: AVAudioPlayer?
    @Published var soundLevel: Float = -160.0
    @Published var isRecording = false
    private var audioFilePath: URL?
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    var onRecordingFinished: (() -> Void)?
    private var isLoading: Bool = false
    var onAudioChunk: ((Data) -> Void)?

    func startMonitoring() {
        guard !isRecording else { return }
        isRecording = true
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            switch audioSession.recordPermission {
            case .granted:
                print("Microphone permission received")
            case .denied:
                print("Microphone permission denied")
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
            
            let sampleRate = audioSession.sampleRate
            
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
            
            audioEngine = AVAudioEngine()
            let inputNode = audioEngine!.inputNode
            let format = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: sampleRate, channels: 1, interleaved: false)!
            
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] (buffer, time) in
                guard let self = self else { return }
                let data = self.audioBufferToData(buffer)
                self.onAudioChunk?(data)
            }
            
            audioEngine!.prepare()
            try audioEngine!.start()
            startLevelMonitoring()
            
            print("Audio monitoring started")
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
            isRecording = false
        }
    }

    
    func stopMonitoring() {
        guard isRecording else { return }
        isRecording = false
        
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        silenceTimer?.invalidate()
        silenceTimer = nil
        
        if !isLoading {
            stopLevelMonitoring()
        }
    }

    private func audioBufferToData(_ buffer: AVAudioPCMBuffer) -> Data {
        let channelCount = Int(buffer.format.channelCount)
        let frameLength = Int(buffer.frameLength)
        let data = NSMutableData()
        
        if let int16ChannelData = buffer.int16ChannelData {
            for i in 0..<channelCount {
                let channelData = int16ChannelData[i]
                for j in 0..<frameLength {
                    var sample = channelData[j]
                    data.append(&sample, length: MemoryLayout<Int16>.size)
                }
            }
        }
        return data as Data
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
    
    func monitorPlayback(_ player: AVAudioPlayer) {
        audioPlayer = player
        audioPlayer?.isMeteringEnabled = true
        startLevelMonitoring()
    }
    
    func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading && !isRecording && (audioPlayer == nil || !audioPlayer!.isPlaying) {
            startLevelMonitoring()
        } else if !loading {
            stopLevelMonitoringIfIdle()
        }
    }
    
    private func startLevelMonitoring() {
        monitoringTimer?.invalidate()
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.isRecording, let engine = self.audioEngine {
                DispatchQueue.main.async {
                    self.soundLevel = -50.0 + Float(sin(Date().timeIntervalSince1970 * 2)) * 10.0
                    self.checkForSilence(level: self.soundLevel)
                }
            } else if let player = self.audioPlayer, player.isPlaying {
                player.updateMeters()
                let level = player.averagePower(forChannel: 0)
                DispatchQueue.main.async {
                    self.soundLevel = level
                }
            } else if self.isLoading {
                DispatchQueue.main.async {
                    self.soundLevel = -50.0 + Float(sin(Date().timeIntervalSince1970 * 2)) * 10.0
                }
            } else {
                DispatchQueue.main.async {
                    self.soundLevel = -160.0
                }
            }
        }
    }
    
    private func stopLevelMonitoring() {
        silenceTimer?.invalidate()
        monitoringTimer?.invalidate()
        silenceTimer = nil
        monitoringTimer = nil
        DispatchQueue.main.async {
            self.soundLevel = -160.0
        }
    }
    
    private func stopLevelMonitoringIfIdle() {
        if !isRecording && (audioPlayer == nil || !audioPlayer!.isPlaying) && !isLoading {
            stopLevelMonitoring()
        }
    }
    
    deinit {
        stopMonitoring()
        stopLevelMonitoring()
        if let path = audioFilePath, FileManager.default.fileExists(atPath: path.path) {
            try? FileManager.default.removeItem(at: path)
        }
    }
}
