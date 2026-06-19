//
//  SummaryViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import Amplify
import Foundation
import SwiftUI

@MainActor
class SummaryViewModel: ObservableObject, ChatSummaryFetchingControlling {
    @Published var allSummaries: [SummeryInChat] = []
    @Published var isLoading: Bool = false
    @Published var isDeletingSummary: Bool = false
    @Published var isUpdateSummary: Bool = false
    @Published var isFetchingChatSummaries: Bool = false
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var isSearchActive = false
    @Published var selectedSummary: SummeryInChat? = nil
    @Published var isShowingDetailsSheet: Bool = false
    @Published var showSummaryPopupUnavailable = false
    @Published var showSummaryPopupInformation = false
    @Published var deletingSummaryId: String? = nil
    let api: GraphQLMutating
    private let subscriptionManager = SummarySubscriptionService()
    private var animating: Set<String> = []
    private let summaryInfoPopupKey = "hasShownSummaryInfoPopup"

    init(api: GraphQLMutating = AmplifyAPIClient()) {
        self.api = api
        subscriptionManager.onSummaryChange = { [weak self] summary in
            guard let self = self else { return }
            Task { @MainActor in
                if let index = self.allSummaries.firstIndex(where: { $0.id == summary.id }) {
                    self.allSummaries[index] = summary
                } else {
                    self.allSummaries.insert(summary, at: 0)
                }

                if let selected = self.selectedSummary, selected.id == summary.id {
                    self.selectedSummary = summary
                }
                
                if self.isUpdateSummary {
                    self.isUpdateSummary = false
                }
            }
        }
    }

    func startListening(userId: String) {
        subscriptionManager.startListening(userId: userId)
    }

    func stopListening() {
        subscriptionManager.stopListening()
    }

    func resetForAccountSwitch() {
        allSummaries.removeAll()
        isFetchingChatSummaries = false
    }
    
    func showInformationPopupOnce() {
        let hasShown = UserDefaults.standard.bool(forKey: summaryInfoPopupKey)
        if !hasShown {
            showSummaryPopupInformation = true
        }
    }
    
    func dismissSummaryInformationPopup() {
        showSummaryPopupInformation = false
        UserDefaults.standard.set(true, forKey: summaryInfoPopupKey)
    }
    
    func hideSummaryPopups() {
        showSummaryPopupUnavailable = false
        showSummaryPopupInformation = false
    }
    
    func formattedDate(_ dateTime: Temporal.DateTime) -> String {
        guard let date = dateTime.foundationDate else { return "" }
        
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEE dd, yyyy"
        return formatter.string(from: date)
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
    
//    func hasSubjectiveData(_ summary: SummeryInChat) -> Bool {
//        if let chief = summary.chiefComplaint, hasValidData(chief) { return true }
//        if let hpi = summary.historyOfPresentIllness, hasValidData(hpi) { return true }
//        if let pmh = summary.pastMedicalHistory?.compactMap({ $0 }).filter({ hasValidData($0) }), !pmh.isEmpty { return true }
//        if let meds = summary.medications?.compactMap({ $0 }).filter({ hasValidData($0) }), !meds.isEmpty { return true }
//        if let allergies = summary.allergies?.compactMap({ $0 }).filter({ hasValidData($0) }), !allergies.isEmpty { return true }
//        if let social = summary.socialHistory, hasValidData(social) { return true }
//        if let family = summary.familyHistory, hasValidData(family) { return true }
//        if let ros = summary.reviewOfSystems, hasValidData(ros) { return true }
//        if let comments = summary.additionalComments?.compactMap({ $0 }).filter({ hasValidData($0) }), !comments.isEmpty { return true }
//        return false
//    }
    
    func validArray(_ array: [String?]?) -> Bool {
        guard let arr = array?.compactMap({ $0?.trimmingCharacters(in: .whitespacesAndNewlines) }),
              !arr.isEmpty else { return false }
        return arr.contains { !$0.isEmpty }
    }

//    func hasAssessmentData(_ summary: SummeryInChat) -> Bool {
//        func valid(_ text: String?) -> Bool {
//            guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
//            return !text.isEmpty
//        }
//        return valid(summary.primaryDiagnosis)
//            || validArray(summary.summaryOfKeyFindings)
//            || validArray(summary.differentialDiagnoses)
//    }
//
//    func hasPlanData(_ summary: SummeryInChat) -> Bool {
//        return validArray(summary.referrals)
//            || validArray(summary.education)
//            || validArray(summary.nonPharmacologicInterventions)
//    }
//    
//    func hasObjectiveData(_ summary: SummeryInChat) -> Bool {
//        func valid(_ text: String?) -> Bool {
//            guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
//            return !text.isEmpty && text != "{}"
//        }
//        return valid(summary.vitals) || valid(summary.labs) || valid(summary.imaging)
//    }
}
