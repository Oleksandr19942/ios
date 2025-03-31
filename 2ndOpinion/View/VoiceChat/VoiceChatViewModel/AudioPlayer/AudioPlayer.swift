//
//  AudioPlayer.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.03.2025.
//

import AVFoundation

class AudioPlayer {
    private var audioPlayer: AVAudioPlayer?
    private let delegate: SpeechPlayerDelegate
    private var monitoringTimer: Timer?
    
    init(delegate: SpeechPlayerDelegate) {
        self.delegate = delegate
    }
    
    func playAudio(_ pcmData: Data, sampleRate: Int, onLevelUpdate: @escaping (Float) -> Void) {
        guard !pcmData.isEmpty else {
            print("No audio data to play")
            return
        }
        
        do {
            let wavData = createWAVData(fromPCM: pcmData, sampleRate: sampleRate, channels: 1, bitsPerSample: 16)
            audioPlayer = try AVAudioPlayer(data: wavData)
            audioPlayer?.delegate = delegate
            audioPlayer?.isMeteringEnabled = true
            audioPlayer?.prepareToPlay()
            let didPlay = audioPlayer?.play() ?? false
            if didPlay {
                startPlaybackMonitoring(onLevelUpdate: onLevelUpdate)
            } else {
                print("Failed to start playback")
            }
        } catch {
            print("Error playing audio: \(error)")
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
    
    private func startPlaybackMonitoring(onLevelUpdate: @escaping (Float) -> Void) {
        monitoringTimer?.invalidate()
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.audioPlayer else { return }
            DispatchQueue.main.async {
                if player.isPlaying {
                    player.updateMeters()
                    let level = player.averagePower(forChannel: 0)
                    onLevelUpdate(level)
                } else {
                    onLevelUpdate(-160.0)
                }
            }
        }
        RunLoop.main.add(monitoringTimer!, forMode: .common)
    }
    
    func stop() {
        audioPlayer?.stop()
        monitoringTimer?.invalidate()
        monitoringTimer = nil
    }
}
