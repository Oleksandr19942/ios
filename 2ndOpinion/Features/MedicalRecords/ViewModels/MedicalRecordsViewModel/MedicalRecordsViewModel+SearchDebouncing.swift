//
//  MedicalRecordsViewModel+SearchDebouncing.swift
//  2ndOpinion
//

import SwiftUI

extension MedicalRecordsViewModel {
    func syncMedicalRecordsSearchPresentation(with navigationManager: NavigationService) {
        withAnimation(.easeInOut(duration: 0.2)) {
            navigationManager.isMedicalRecordsSearchPresented = isSearchActive
        }
    }
}
