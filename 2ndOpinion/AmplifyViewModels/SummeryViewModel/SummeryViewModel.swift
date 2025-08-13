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
}
