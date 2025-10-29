//
//  SummeryViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//

import Amplify
import Foundation
import SwiftUI

@MainActor
class SummeryViewModel: ObservableObject {
    @Published var allSummaries: [SummeryInChat] = []
    @Published var isLoading: Bool = false
    @Published var isFetchingChatSummaries: Bool = false
    @Published var sharePDF: URL?
    @Published var isSubjectiveExpanded: Bool = true
    @Published var isObjectiveExpanded: Bool = false
    @Published var isAssessmentExpanded: Bool = false
    @Published var isPlanExpanded: Bool = false
    @Published var showShareSheet: Bool = false
    @Published var progressByID: [String: CGFloat] = [:]
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var isSearchActive = false
    @Published var selectedSummary: SummeryInChat? = nil
    @Published var isShowingDetailsSheet: Bool = false
    @Published var showSummaryPopupUnavailable = false
    @Published var showSummaryPopupInformation = false

    private let store = AnimatedSummaryStore()
    private var animating: Set<String> = []
    private let summaryInfoPopupKey = "hasShownSummaryInfoPopup"
    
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
    
    func hasSubjectiveData(_ summery: SummeryInChat) -> Bool {
        if let chief = summery.chiefComplaint, hasValidData(chief) { return true }
        if let hpi = summery.historyOfPresentIllness, hasValidData(hpi) { return true }
        if let pmh = summery.pastMedicalHistory?.compactMap({ $0 }).filter({ hasValidData($0) }), !pmh.isEmpty { return true }
        if let meds = summery.medications?.compactMap({ $0 }).filter({ hasValidData($0) }), !meds.isEmpty { return true }
        if let allergies = summery.allergies?.compactMap({ $0 }).filter({ hasValidData($0) }), !allergies.isEmpty { return true }
        if let social = summery.socialHistory, hasValidData(social) { return true }
        if let family = summery.familyHistory, hasValidData(family) { return true }
        if let ros = summery.reviewOfSystems, hasValidData(ros) { return true }
        if let comments = summery.additionalComments?.compactMap({ $0 }).filter({ hasValidData($0) }), !comments.isEmpty { return true }
        return false
    }
    
    func validArray(_ array: [String?]?) -> Bool {
        guard let arr = array?.compactMap({ $0?.trimmingCharacters(in: .whitespacesAndNewlines) }),
              !arr.isEmpty else { return false }
        return arr.contains { !$0.isEmpty }
    }

    func hasAssessmentData(_ summery: SummeryInChat) -> Bool {
        func valid(_ text: String?) -> Bool {
            guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
            return !text.isEmpty
        }
        return valid(summery.primaryDiagnosis)
            || validArray(summery.summaryOfKeyFindings)
            || validArray(summery.differentialDiagnoses)
    }

    func hasPlanData(_ summery: SummeryInChat) -> Bool {
        return validArray(summery.referrals)
            || validArray(summery.education)
            || validArray(summery.nonPharmacologicInterventions)
    }
    
    func hasObjectiveData(_ summery: SummeryInChat) -> Bool {
        func valid(_ text: String?) -> Bool {
            guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
            return !text.isEmpty && text != "{}"
        }
        return valid(summery.vitals) || valid(summery.labs) || valid(summery.imaging)
    }
    
    func prepareProgress(for id: String) {
        if store.contains(id) {
            progressByID[id] = 1.0
        } else if progressByID[id] == nil {
            progressByID[id] = 0.0
        }
    }

    func startProgress(for id: String, duration: Double = 8) {
        guard !store.contains(id), !animating.contains(id) else {
            progressByID[id] = 1.0
            return
        }

        animating.insert(id)
        store.mark(id)

        withAnimation(.linear(duration: duration)) {
            progressByID[id] = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.animating.remove(id)
        }
    }
}
