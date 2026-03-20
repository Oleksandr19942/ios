//
//  VoiceInputManager.swift
//  2ndOpinion
//
//  Created by Codex on 20.03.2026.
//

import AVFoundation
import Foundation
import Speech

@MainActor
final class VoiceInputManager: NSObject, ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var isTranscribing = false

    private var audioRecorder: AVAudioRecorder?
    private var recordedFileURL: URL?
    private var recognitionTask: SFSpeechRecognitionTask?

    func startRecording() async throws {
        guard !isRecording else { return }
        guard await hasRequiredPermissions() else {
            throw VoiceInputError.permissionsDenied
        }
        guard let speechRecognizer = makeSpeechRecognizer(), speechRecognizer.isAvailable else {
            throw VoiceInputError.recognitionUnavailable
        }

        stopRecognitionTask()
        cleanupRecordingFile()

        let recordingURL = makeRecordingFileURL()
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let recorder = try AVAudioRecorder(url: recordingURL, settings: Self.recordingSettings)
        recorder.prepareToRecord()

        guard recorder.record() else {
            throw VoiceInputError.recordingFailed
        }

        audioRecorder = recorder
        recordedFileURL = recordingURL
        isRecording = true
    }

    func stopRecordingAndTranscribe() async throws -> String {
        guard isRecording, let recorder = audioRecorder, let recordedFileURL else {
            throw VoiceInputError.recordingFailed
        }

        recorder.stop()
        audioRecorder = nil
        isRecording = false

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        isTranscribing = true
        defer {
            isTranscribing = false
            cleanupRecordingFile()
        }

        let transcript = try await transcribeAudio(at: recordedFileURL)
        let trimmedTranscript = transcript.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTranscript.isEmpty else {
            throw VoiceInputError.noSpeechDetected
        }

        return trimmedTranscript
    }

    func cancelRecording() {
        audioRecorder?.stop()
        audioRecorder = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        isRecording = false
        isTranscribing = false
        cleanupRecordingFile()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func transcribeAudio(at fileURL: URL) async throws -> String {
        guard let speechRecognizer = makeSpeechRecognizer(), speechRecognizer.isAvailable else {
            throw VoiceInputError.recognitionUnavailable
        }

        let request = SFSpeechURLRecognitionRequest(url: fileURL)
        request.shouldReportPartialResults = false

        return try await withCheckedThrowingContinuation { continuation in
            var didResume = false

            recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
                if let error {
                    guard !didResume else { return }
                    didResume = true
                    self?.recognitionTask = nil
                    continuation.resume(throwing: error)
                    return
                }

                guard let result, result.isFinal else { return }
                guard !didResume else { return }

                didResume = true
                self?.recognitionTask = nil
                continuation.resume(returning: result.bestTranscription.formattedString)
            }
        }
    }

    private func makeSpeechRecognizer() -> SFSpeechRecognizer? {
        let languageCode = LanguageManager.shared.currentLanguage
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let localeIdentifier: String?
        switch languageCode {
        case "uk", "українська":
            localeIdentifier = "uk-UA"
        case "en", "english":
            localeIdentifier = "en-US"
        default:
            localeIdentifier = nil
        }

        if let localeIdentifier,
           let languageRecognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier)) {
            return languageRecognizer
        }

        if let currentLocaleRecognizer = SFSpeechRecognizer(locale: .current) {
            return currentLocaleRecognizer
        }

        return nil
    }

    private func hasRequiredPermissions() async -> Bool {
        let microphoneGranted = await requestMicrophonePermission()
        let speechGranted = await requestSpeechRecognitionPermission()
        return microphoneGranted && speechGranted
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    private func requestSpeechRecognitionPermission() async -> Bool {
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { authorizationStatus in
                continuation.resume(returning: authorizationStatus)
            }
        }

        return status == .authorized
    }

    private func cleanupRecordingFile() {
        guard let recordedFileURL else { return }
        try? FileManager.default.removeItem(at: recordedFileURL)
        self.recordedFileURL = nil
    }

    private func stopRecognitionTask() {
        recognitionTask?.cancel()
        recognitionTask = nil
    }

    private func makeRecordingFileURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("m4a")
    }

    private static let recordingSettings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44_100,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
}

enum VoiceInputError: LocalizedError {
    case permissionsDenied
    case recognitionUnavailable
    case recordingFailed
    case noSpeechDetected

    var errorDescription: String? {
        switch self {
        case .permissionsDenied:
            return "VoiceInputPermissionDenied".localized
        case .recognitionUnavailable:
            return "VoiceInputUnavailable".localized
        case .recordingFailed:
            return "VoiceInputFailed".localized
        case .noSpeechDetected:
            return "VoiceInputNoSpeech".localized
        }
    }
}
