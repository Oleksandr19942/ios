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
    private var isReconnecting = false
    private var pingTimer: DispatchSourceTimer?
    private var sessionId: String?
    private weak var viewModel: VoiceChatViewModel?
    private var messageHandler: ((String) -> Void)?
    
    init(apiKey: String, viewModel: VoiceChatViewModel) {
        self.apiKey = apiKey
        self.viewModel = viewModel
        startSession()
    }
    
    func startSession() {
        guard let url = URL(string: "wss://api.openai.com/v1/realtime?model=gpt-4o-realtime-preview-2024-12-17") else {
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
        setupPingTimer()
        
        if let handler = messageHandler {
            listenForMessages(onEvent: handler)
        }
    }
    
    private func setupPingTimer() {
        pingTimer?.cancel()
        pingTimer = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .background))
        pingTimer?.schedule(deadline: .now() + 30, repeating: 30)
        pingTimer?.setEventHandler { [weak self] in
            self?.sendPing()
        }
        pingTimer?.resume()
    }
    
    private func sendPing() {
        guard let task = webSocketTask, task.state == .running else {
            print("Ping не надіслано: WebSocket не підключений")
            reconnect()
            return
        }
        task.sendPing { [weak self] error in
            if let error = error {
                print("Ping failed: \(error)")
                self?.reconnect()
            } else {
                print("Ping successful")
            }
        }
    }
    
    func sendMessage(_ message: [String: Any]) {
        guard !isTerminated else {
            print("WebSocket message not sent: conversation terminated")
            return
        }
        guard let task = webSocketTask, task.state == .running else {
            print("WebSocket не підключений, повідомлення відкладено: \(message["type"] ?? "невідомо")")
            if !isReconnecting {
                reconnect()
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    self.sendMessage(message)
                }
            }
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
        guard let task = webSocketTask else {
            print("Помилка: webSocketTask не ініціалізований для слухання")
            return
        }
        print("Починаю слухати WebSocket повідомлення")
        self.messageHandler = onEvent
        
        task.receive { [weak self] result in
            guard let self = self else { return }
            if self.isTerminated {
                print("Stopped listening: conversation terminated")
                return
            }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    print("Отримано повідомлення для обробки: \(text)")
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
            print("Не вдалося розпарсити подію: \(text)")
            return nil
        }
        if let type = event["type"] as? String,
           (type == "session.created" || type == "session.updated"),
           let session = event["session"] as? [String: Any],
           let id = session["id"] as? String {
            sessionId = id
            print("Отримано sessionId: \(sessionId ?? "немає")")
        }
        return event
    }
    
    private func sendSessionUpdate() {
        let sessionUpdate: [String: Any] = [
            "type": "session.update",
            "session": [
                "modalities": ["text", "audio"],
                "instructions": "You are a helpful assistant."
            ]
        ]
        sendMessage(sessionUpdate)
    }
    
    private func reconnect() {
        guard !isTerminated, !isReconnecting else {
            print("WebSocket not reconnected: \(isTerminated ? "conversation fully terminated" : "reconnection already in progress")")
            return
        }
        isReconnecting = true
        print("Перепідключення WebSocket...")
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        isConnected = false
        
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000) 
            self.startSession()
            if let history = self.viewModel?.conversationHistory {
                for request in history {
                    self.sendMessage(request)
                    print("Повторно надіслано з історії: \(request["type"] ?? "невідомий тип")")
                }
            }
            self.isReconnecting = false
        }
    }
    
    func terminate() {
        isTerminated = true
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        webSocketSession = nil
        pingTimer?.cancel()
        pingTimer = nil
        messageHandler = nil
        print("WebSocket terminated")
    }
    
    func isActive() -> Bool {
        return !isTerminated && webSocketTask?.state == .running
    }
}
