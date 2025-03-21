//
//  SpeechPlayerDelegate.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.03.2025.
//

import AVFoundation

class SpeechPlayerDelegate: NSObject, AVAudioPlayerDelegate {
    var onSpeechFinished: (() -> Void)?
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            onSpeechFinished?()
        }
    }
}
