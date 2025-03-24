//
//  AudioManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.03.2025.
//

import AVFoundation

class AudioManager: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    @Published var soundLevel: Float = -160.0
    @Published var isRecording = false
    private var audioFilePath: URL?
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    var onRecordingFinished: (() -> Void)?
    private var isLoading: Bool = false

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
            }
            
            audioRecorder = try AVAudioRecorder(url: audioFilePath!, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            startLevelMonitoring()
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
            isRecording = false
        }
    }
    
    func stopMonitoring() {
        guard isRecording else { return }
        isRecording = false
        
        audioRecorder?.stop()
        audioRecorder = nil
        silenceTimer?.invalidate()
        silenceTimer = nil
        
        if let path = audioFilePath, FileManager.default.fileExists(atPath: path.path) {
        }
        if !isLoading {
            stopLevelMonitoring()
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
            if self.isRecording, let recorder = self.audioRecorder {
                recorder.updateMeters()
                let level = recorder.averagePower(forChannel: 0)
                DispatchQueue.main.async {
                    self.soundLevel = level
                    self.checkForSilence(level: level)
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
