//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI

struct MedicationsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var showNewMedication = false
    
    var body: some View {
        VStack {
            headerView
            if medicationInfoViewModel.medicationInfoList.isEmpty {
                EmptyMedicationsPlaceholderView(onAdd: handleCreateNewMedication)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(medicationInfoViewModel.medicationInfoList, id: \.id) { medication in
                            MedicationCardView(medication: medication)
                                .onTapGesture {
                                    medicationInfoViewModel.viewMode = .view
                                    medicationInfoViewModel.medicationInfo = medication
                                    medicationInfoViewModel.updateFields(from: medication)
                                    showNewMedication = true
                                }
                                .contextMenu {
                                    CustomMenuView(
                                        isMenuVisible: .constant(true),
                                        file: medication.name,
                                        onExploreAI: { print("Explore AI") },
                                        onDelete: {
                                            Task {
                                                await medicationInfoViewModel.deleteMedication(medication)
                                            }
                                        },
                                        onEdit: {
                                            medicationInfoViewModel.viewMode = .edit
                                            medicationInfoViewModel.medicationInfo = medication
                                            medicationInfoViewModel.updateFields(from: medication)
                                            showNewMedication = true
                                        },
                                        showEditDelete: true
                                    )
                                }

                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 24)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationDestination(isPresented: $showNewMedication) {
            NewMedicationView()
        }
//        .onAppear(perform: fetchMedications)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        MedicationsHeaderView(
            title: "Medications",
            showDone: false,
            onBack: { dismiss() },
            onAdd: medicationInfoViewModel.medicationInfoList.isEmpty ? nil : handleCreateNewMedication
        )
    }
    
    private func handleCreateNewMedication() {
        medicationInfoViewModel.viewMode = .create
        medicationInfoViewModel.medicationInfo = nil
        medicationInfoViewModel.resetFields()
        showNewMedication = true
    }
    
    // MARK: - Fetch Medications
    private func fetchMedications() {
        Task {
            if let userId = userViewModel.user?.id {
                await medicationInfoViewModel.fetchMedications(userId: userId)
            }
        }
    }
}
