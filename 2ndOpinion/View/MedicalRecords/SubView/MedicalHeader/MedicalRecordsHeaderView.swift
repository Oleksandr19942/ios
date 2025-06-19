//
//  MedicalRecordsHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @Binding var openMedecalRecordsView: Bool
    var dismissAction: (() -> Void)? = nil
    var actionAddNewRecords: (() -> Void)? = nil
    var actionFilteRecords: (() -> Void)? = nil
    var openSideBar: (() -> Void)?
    var saveAction: (() -> Void)? = nil
    var showSaveButton: Bool = false
    var isSaveDisabled: Bool = false
    var title: String
    var isFilterEnabled: Bool = true
    var useCancelTextButton: Bool = false
    
    var body: some View {
        HStack {
            if useCancelTextButton {
                Button("Cancel") {
                    if let dismissAction = dismissAction {
                        dismissAction()
                    } else {
                        openMedecalRecordsView = false
                    }
                }
                .foregroundColor(.blue43)
                .customFont(style: TypographyStyle.buttonL)
                .padding(.leading)
            } else {
                BackButtonView(
                    dismiss: {
                        if let dismissAction = dismissAction {
                            dismissAction()
                        } else {
                            openMedecalRecordsView = false
                        }
                    },
                    openSideBar: openSideBar,
                    showText: false
                )
            }
            
            Spacer()
            
            if showSaveButton {
                Button("Save") {
                    saveAction?()
                }
                .foregroundColor(isSaveDisabled ? .gray : .blue43)
                .disabled(isSaveDisabled)
                .foregroundColor(.blue43)
                .customFont(style: TypographyStyle.buttonL)
                .padding(.trailing)
            } else {
                Button(action: {
                    if isFilterEnabled {
                        actionFilteRecords?()
                    }
                }) {
                    Image(.filterMedicalRecord)
                        .padding(.trailing)
                }
                .disabled(!isFilterEnabled)
                
                Button(action: {
                    actionAddNewRecords?()
                }) {
                    Image(.addMedicalRecordBlue)
                        .padding(.trailing)
                }
            }
        }
        .overlay(
            Text(title)
                .customFont(style: TypographyStyle.buttonL)
                .frame(maxWidth: .infinity, alignment: .center)
        )
        .padding(.top, 8)
    }
}

#Preview {
    MedicalRecordsHeaderView(openMedecalRecordsView: .constant(true), actionAddNewRecords: { }, actionFilteRecords: { } ,title: "TEST")
}
