//
//  EditNameView.swift
//  2ndOpinion
//
//  Created by Nikandr on 09.09.2024.
//

import SwiftUI

struct EditNameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var showUnsavedChangesModal = false
    var isPresentedAsSheet: Bool = false
    
    var body: some View {
        ZStack {
            VStack {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: (userViewModel.hasChanges && userViewModel.isFormValid) ? "Done".localized : nil,
                    title: "NameTitle".localized,
                    topPadding: isPresentedAsSheet ? 24 : 0,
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
                            dismiss()
                        }
                    }
                )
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
    }
}
