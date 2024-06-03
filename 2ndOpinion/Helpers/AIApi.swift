//
//  AIApi.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import Foundation

struct LLAMA {
    let url = "https://oleg.com/v1/chat/completions"
    
        
}

extension LLAMA {
    struct ShortChapter: Decodable{
        var title: String
        var content: String
    }
    
    public func getDoctorsOpinion(_ user: User, onFinish: @escaping () -> Void) -> Void {}
}

struct OpenAI {
    typealias Handler = (Result<String?, Error>) -> Void
    
    private var apiKey: String = ""
    private var apiModel: String = ""
    
    init(apiKey: String, apiModel: String) {
        self.apiKey = apiKey
        self.apiModel = apiModel
    }
    
    public func completions(with reqContent: String, command prompCommand: String, completionHandler: @escaping Handler) {
        if reqContent.isEmpty {
            return completionHandler(.success(nil))
        }
        
        let url = "https://api.openai.com/v1/chat/completions"
        
        let parameters: [String: Any] = [
            "messages": [
                [
                    "role": "system",
                    "content": prompCommand
                ],
                [
                    "role": "user",
                    "content": reqContent,
                ]
            ],
            "model": apiModel.lowercased(),
        ]
        
        let headers = [
            "Authorization": "Bearer \(apiKey)",
            "Content-Type": "application/json",
        ]
        
        Task {
            do {
                let response = try await HTTP.POST(to: url, with: parameters, headers: headers)
                
                if let choices = response["choices"] as? [[String: Any]],
                   let choice = choices.first,
                   let message = choice["message"] as? [String: Any],
                   let resContent = message["content"] as? String {
                    
                    completionHandler(.success(resContent))
                }
            } catch {
                completionHandler(.failure(error))
            }
        }
    }
}

extension OpenAI {
    struct ShortChapter: Decodable{
        var title: String
        var content: String
    }
    
    public func getDoctorsOpinion(_ user: User, onFinish: @escaping () -> Void) -> Void {
        let with = "Act as a professional doctor and provide suggestions on med and your opinion on following:"
        let command = """
        1. Age group \(user.ageGroup!) years
        2. Gender \(user.gender!)
        """
        
        self.completions(with: with, command: command) { response in
            switch response {
            case .success(let value):
                if let value = value {
                    let jsonData = value.data(using: .utf8)!
                    let decoder = JSONDecoder()
    
                    do {
                        print(decoder)
                    } catch {
                        print("Failed to decode JSON: \(error)")
                    }
                }
            case .failure(let error):
                print(error)
            }
            
            onFinish()
        }
    }
}
