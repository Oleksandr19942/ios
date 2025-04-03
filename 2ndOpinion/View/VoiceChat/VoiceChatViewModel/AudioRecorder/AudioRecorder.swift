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
    private var currentLevel: Float = -60.0
    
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
            
            inputNode.installTap(onBus: 0, bufferSize: 4800, format: recordingFormat) { [weak self] buffer, _ in
                guard let self = self else { return }
                let data = self.audioBufferToData(buffer)
                self.updateLevel(from: buffer)
                onAudioChunk(data)
                DispatchQueue.main.async {
                    onLevelUpdate(self.currentLevel)
                }
            }
            
            audioEngine!.prepare()
            try audioEngine!.start()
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
        print("Audio recording stopped")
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
    
    private func updateLevel(from buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.int16ChannelData else {
            currentLevel = -60.0
            return
        }
        let frameLength = Int(buffer.frameLength)
        
        var sum: Float = 0.0
        for i in 0..<frameLength {
            let sample = Float(channelData[0][i]) / 32768.0
            sum += sample * sample
        }
        let rms = sqrt(sum / Float(frameLength))
        let rawLevel = 20 * log10(rms + 0.00001)
        currentLevel = max(-60.0, min(0.0, rawLevel))
//        print("Level updated: \(currentLevel)") 
    }
    
    func checkForSilence(level: Float, onSilence: @escaping () -> Void) {
        let silenceThreshold: Float = -50.0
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
