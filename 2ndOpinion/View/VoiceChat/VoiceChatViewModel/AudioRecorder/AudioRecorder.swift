//
//  AudioRecorder.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.03.2025.
//

import AVFoundation

class AudioRecorder {
    private var audioEngine: AVAudioEngine?
    private var silenceTimer: Timer?
    private var monitoringTimer: Timer?
    
    func startRecording(onAudioChunk: @escaping (Data) -> Void, onLevelUpdate: @escaping (Float) -> Void) {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            switch audioSession.recordPermission {
            case .granted:
                print("Microphone permission received")
            case .denied:
                print("Microphone permission denied")
                return
            case .undetermined:
                audioSession.requestRecordPermission { granted in
                    if granted {
                        DispatchQueue.main.async {
                            self.startRecording(onAudioChunk: onAudioChunk, onLevelUpdate: onLevelUpdate)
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
            
            audioEngine = AVAudioEngine()
            let inputNode = audioEngine!.inputNode
            let recordingFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: inputNode.outputFormat(forBus: 0).sampleRate, channels: 1, interleaved: false)!
            
            inputNode.installTap(onBus: 0, bufferSize: 4800, format: recordingFormat) { buffer, _ in
                let data = self.audioBufferToData(buffer, onLevelUpdate: onLevelUpdate)
                onAudioChunk(data)
            }
            
            audioEngine!.prepare()
            try audioEngine!.start()
            startLevelMonitoring(onLevelUpdate: onLevelUpdate)
            print("Audio recording started")
        } catch {
            print("Помилка запуску запису аудіо: \(error)")
        }
    }
    
    func stopRecording() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        silenceTimer?.invalidate()
        silenceTimer = nil
        monitoringTimer?.invalidate()
        monitoringTimer = nil
        print("Audio recording stopped")
    }
    
    private func audioBufferToData(_ buffer: AVAudioPCMBuffer, onLevelUpdate: @escaping (Float) -> Void) -> Data {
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
                DispatchQueue.main.async {
                    onLevelUpdate(sampleLevel)
                }
            }
        }
        return data as Data
    }
    
    private func startLevelMonitoring(onLevelUpdate: @escaping (Float) -> Void) {
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
        }
    }
    
    func checkForSilence(level: Float, onSilence: @escaping () -> Void) {
        let silenceThreshold: Float = -30.0
        let silenceDuration: TimeInterval = 2.0
        
        if level < silenceThreshold {
            if silenceTimer == nil {
                silenceTimer = Timer.scheduledTimer(withTimeInterval: silenceDuration, repeats: false) { _ in
                    onSilence()
                }
            }
        } else {
            silenceTimer?.invalidate()
            silenceTimer = nil
        }
    }
}
