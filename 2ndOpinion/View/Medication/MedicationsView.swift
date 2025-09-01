//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI

struct MedicationsView: View {
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            headerView
            if medicationInfoViewModel.medicationInfoList.isEmpty {
                EmptyStatePlaceholderView(
                    imageName: "pills",
                    title: "NoMedications".localized,
                    subtitle: "AddMedications".localized,
                    buttonTitle: "Add medications".localized
                ) {
                    medicationInfoViewModel.createNewMedication()
                }
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(medicationInfoViewModel.medicationInfoList, id: \.id) { medication in
                            MedicationCardView(medication: medication)
                                .onTapGesture { medicationInfoViewModel.openMedication(medication, mode: .view) }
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
                                            medicationInfoViewModel.openMedication(medication, mode: .edit)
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
        .background(Color.background)
        .navigationDestination(isPresented: $medicationInfoViewModel.showNewMedication) {
            NewMedicationView()
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        MedicationsHeaderView(
            title: "Medications".localized,
            showDone: false,
            onBack: { dismiss() },
            onAdd: medicationInfoViewModel.medicationInfoList.isEmpty ? nil : {
                medicationInfoViewModel.createNewMedication()
            }
        )
    }
}
