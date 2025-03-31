//
//  WebSocketManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.03.2025.
//

import Foundation

class WebSocketManager {
    private var webSocketTask: URLSessionWebSocketTask?
    private var webSocketSession: URLSession?
    private let apiKey: String
    private var isConnected = false
    private var isTerminated = false
    
    init(apiKey: String) {
        self.apiKey = apiKey
        startSession()
    }
    
    func startSession() {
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
        isConnected = false
        sendSessionUpdate()
    }
    
    func sendMessage(_ message: [String: Any]) {
        guard !isTerminated else {
            print("WebSocket message not sent: conversation terminated")
            return
        }
        guard let task = webSocketTask, task.state == .running else {
            print("WebSocket не підключений, повідомлення не надіслано: \(message["type"] ?? "невідомо")")
            reconnect()
            return
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: message),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("Не вдалося серіалізувати повідомлення")
            return
        }
        
        let messageTask = URLSessionWebSocketTask.Message.string(jsonString)
        task.send(messageTask) { error in
            if let error = error {
                print("Помилка надсилання WebSocket: \(error)")
                self.reconnect()
            } else {
                print("Повідомлення успішно надіслано: \(message["type"] ?? "невідомо")")
            }
        }
    }
    
    func listenForMessages(onEvent: @escaping (String) -> Void) {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            if self.isTerminated {
                print("Stopped listening: conversation terminated")
                return
            }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
//                    print("Отримано повідомлення: \(text.prefix(50))...")
                    onEvent(text)
                case .data(let data):
                    print("Received binary data: \(data)")
                @unknown default:
                    break
                }
                self.listenForMessages(onEvent: onEvent)
            case .failure(let error):
                print("WebSocket receive error: \(error)")
                self.reconnect()
            }
        }
    }
    
    func handleServerEvent(_ text: String) -> [String: Any]? {
        guard let data = text.data(using: .utf8),
              let event = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            print("Не вдалося розпарсити подію")
            return nil
        }
        return event
    }
    
    private func sendSessionUpdate() {
        let sessionUpdate: [String: Any] = [
            "type": "session.update",
            "session": [
                "modalities": ["text", "audio"],
                "instructions": "You are a helpful assistant. Listen to the user's audio input, transcribe it, and provide a relevant response based on what they say."
            ]
        ]
        sendMessage(sessionUpdate)
        print("Надіслано session.update")
    }
    
    private func reconnect() {
        guard !isTerminated else {
            print("WebSocket not reconnected: conversation fully terminated")
            return
        }
        print("Перепідключення WebSocket...")
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        isConnected = false
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            self.startSession()
        }
    }
    
    func terminate() {
        isTerminated = true
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        webSocketSession = nil
        print("WebSocket terminated")
    }
    
    func isActive() -> Bool {
        return !isTerminated && webSocketTask?.state == .running
    }
}
