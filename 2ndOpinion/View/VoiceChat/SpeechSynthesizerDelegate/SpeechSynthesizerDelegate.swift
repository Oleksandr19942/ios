//
//  SpeechSynthesizerDelegate.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.03.2025.
//

import AVFAudio

class SpeechSynthesizerDelegate: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechSynthesizerDelegate()
    var onSpeechFinished: (() -> Void)?

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        print("Почалося відтворення")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        print("Відтворення завершено")
        onSpeechFinished?()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        print("Відтворення скасовано")
        onSpeechFinished?()
    }
}
