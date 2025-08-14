//
//  SummeryViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import Amplify
import Combine
import Foundation

@MainActor
class SummeryViewModel: ObservableObject {
    @Published var allSummaries: [SummeryInChat] = []
    @Published var isLoading: Bool = false
    @Published var sharePDF: URL?
    @Published var isSubjectiveExpanded: Bool = true
    @Published var isObjectiveExpanded: Bool = false
    @Published var isAssessmentExpanded: Bool = false
    @Published var isPlanExpanded: Bool = false
    @Published var showShareSheet: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    private let chatViewModel: ChatViewModel
    
    init(chatViewModel: ChatViewModel) {
        self.chatViewModel = chatViewModel
        
        chatViewModel.$chat
            .receive(on: DispatchQueue.main)
            .compactMap { $0?.id }
            .removeDuplicates()
            .sink { [weak self] userId in
                Task {
                    do {
                        try await self?.fetchAllSummaries(chatId: userId)
                    } catch {
                        print("⚠️ Failed to fetch summaries:", error)
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    func noteNumber(for note: SummeryInChat) -> Int {
        guard let index = allSummaries.firstIndex(where: { $0.id == note.id }) else {
            return 0
        }
        return index + 1 
    }
    
    func formattedDate(_ dateTime: Temporal.DateTime) -> String {
        dateTime.foundationDate.formatted(date: .abbreviated, time: .omitted)
    }
    
    func parseJSON(from text: String?) -> [String: String] {
        guard let text = text,
              let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return [:] }
        
        var result: [String: String] = [:]
        for (key, value) in json {
            if let str = value as? String, !str.isEmpty {
                result[key] = str
            } else if let bool = value as? Bool {
                result[key] = bool ? "Yes" : "No"
            }
        }
        return result
    }

    func hasValidData(_ text: String?) -> Bool {
        !parseJSON(from: text).isEmpty || (text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && text != "{}")
    }
    
    func hasObjectiveData(_ summery: SummeryInChat) -> Bool {
        func valid(_ text: String?) -> Bool {
            guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
            return !text.isEmpty && text != "{}"
        }
        return valid(summery.vitals) || valid(summery.labs) || valid(summery.imaging)
    }
}
