//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI
import PhotosUI

struct MedicationsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showNewMedication = false
    @State private var showMenu = false
    @State private var selectedMedication: MedicationInfoType? = nil
    
    var body: some View {
        VStack {
            headerView
            if medicationInfoViewModel.medicationInfoList.isEmpty {
                EmptyMedicationsPlaceholderView(
                    showMenu: $showMenu
                )
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(medicationInfoViewModel.medicationInfoList.indices, id: \.self) { index in
                            let medication = medicationInfoViewModel.medicationInfoList[index]
                            MedicationCardView(medication: medication, index: index)
                                .onTapGesture {
                                    medicationInfoViewModel.updateFields(from: medication)
                                    selectedMedication = medication
                                    showNewMedication = true
                                }
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 24)
                }
            }
        }
        .onChange(of: showMenu) { newValue in
            if newValue {
                medicationInfoViewModel.resetFields()
                showNewMedication = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationDestination(isPresented: $showNewMedication) {
            let editingIndex = selectedMedication.flatMap { selected in
                medicationInfoViewModel.medicationInfoList.firstIndex(where: { med in
                    med.name == selected.name &&
                    med.strength == selected.strength &&
                    med.unit == selected.unit &&
                    med.form == selected.form &&
                    med.frequency == selected.frequency
                })
            }
            
            NewMedicationView(editingIndex: editingIndex) { newMed in
            }
            .environmentObject(medicationInfoViewModel)
            .environmentObject(userViewModel)
        }
        .onAppear(perform: fetchMedicationsIfNeeded)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        MedicationsHeaderView(
            title: "Medications",
            showDone: false,
            onBack: { dismiss() },
            onAdd: medicationInfoViewModel.medicationInfoList.isEmpty ? nil : {
                medicationInfoViewModel.resetFields()
                showNewMedication = true
            }
        )
    }
    
    // MARK: - Fetch Medications
    private func fetchMedicationsIfNeeded() {
        Task {
            if let userId = userViewModel.user?.id {
                await medicationInfoViewModel.fetchMedications(userId: userId)
            }
        }
    }
}
