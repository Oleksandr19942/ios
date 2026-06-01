//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI

struct MedicationsView: View {
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(\.dismiss) var dismiss

    private var bottomContentPadding: CGFloat {
        UIApplication.bottomSafeAreaInset + 84
    }
    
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
                .padding(.bottom, bottomContentPadding)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(medicationInfoViewModel.medicationInfoList, id: \.id) { medication in
                            MedicationCardView(medication: medication)
                                .onTapGesture { medicationInfoViewModel.openMedication(medication, mode: .view) }
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 24)
                    .padding(.bottom, bottomContentPadding)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationDestination(isPresented: $medicationInfoViewModel.showNewMedication) {
            NewMedicationView()
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            navigationManager.isUserProfileDetailsFlowPresented = true
        }
        .onDisappear {
            guard !medicationInfoViewModel.showNewMedication else { return }
            navigationManager.isUserProfileDetailsFlowPresented = false
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        MedicationsHeaderView(
            title: "Medications".localized,
            showDone: false,
            onBack: {
                navigationManager.isUserProfileDetailsFlowPresented = false
                dismiss()
            },
            onAdd: medicationInfoViewModel.medicationInfoList.isEmpty ? nil : {
                medicationInfoViewModel.createNewMedication()
            }
        )
        .padding(.top, 8)
    }
}
