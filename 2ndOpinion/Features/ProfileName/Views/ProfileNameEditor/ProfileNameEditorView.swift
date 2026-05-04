//
//  ProfileNameEditorView.swift
//  2ndOpinion
//
//  Created by Nikandr on 09.09.2024.
//

import SwiftUI

struct ProfileNameEditorView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var navigationManager: NavigationService
    @State private var showUnsavedChangesModal = false
    let addsSheetTopPadding: Bool

    init(addsSheetTopPadding: Bool = false) {
        self.addsSheetTopPadding = addsSheetTopPadding
    }
    
    var body: some View {
        ZStack {
            VStack {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: (userViewModel.hasChanges && userViewModel.isFormValid) ? "Done".localized : nil,
                    title: "NameTitle".localized,
                    useCircleLeftButton: false,
                    onLeftTap: {
                        if userViewModel.hasUnsavedChanges() {
                            showUnsavedChangesModal = true
                        } else {
                            userViewModel.resetToTemporaryValues()
                            dismiss()
                        }
                    },
                    onRightTap: {
                        Task {
                            await userViewModel.saveUser()
                            await MainActor.run {
                                dismiss()
                            }
                        }
                    }
                )
                .padding(.top, addsSheetTopPadding ? 24 : 8)
                ScrollView {
                    UniversalSectionView {
                        EditableRowNameView(title: "First", placeholder: "FirstNamePlaceholder", text: $userViewModel.firstName, maxLength: 32)
                        
                        UniversalDivider()
                        
                        EditableRowNameView(title: "Middle", placeholder: "OptionalPlaceholder", text: $userViewModel.middleName, maxLength: 32)
                        
                        UniversalDivider()
                        
                        EditableRowNameView(title: "Last", placeholder: "LastNamePlaceholder", text: $userViewModel.lastName, maxLength: 32)
                    }
                    .padding(.top, 8)
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .onAppear {
                    userViewModel.loadUserData()
                }
                .alert("EmptyNameAlert".localized, isPresented: $userViewModel.showAlert) {
                    Button("OK".localized, role: .cancel) { }
                }
            }
            .background(Color.background)
            
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        userViewModel.resetToTemporaryValues()
                        dismiss()
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
        .onAppear {
            navigationManager.isUserProfileDetailsFlowPresented = true
        }
        .onDisappear {
            navigationManager.isUserProfileDetailsFlowPresented = false
        }
    }
}
