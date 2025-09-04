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
    var useCancelTextButton: Bool = false
    var showActions: Bool = true
    var activeFiltersCount: Int = 0
    var saveButtonTitle: String = "Done".localized
    var addNewRecordImage: Image = Image(.addMedicalRecordBlue)
    var showMenuButton: Bool = false
    var hideFilterAddButtoms: Bool = false
    
    var body: some View {
        HStack {
            if useCancelTextButton {
                Button("Cancel".localized) { 
                    if let dismissAction = dismissAction {
                        dismissAction()
                    } else {
                        openMedecalRecordsView = false
                    }
                }
                .foregroundColor(.blue43)
                .customFont(style: TypographyStyle.buttonL)
                .padding(.leading)
            } else if showMenuButton {
                Button(action: {
                    hideKeyboard()
                    openSideBar?()
                }) {
                    Image(.menu)
                        .padding(.leading)
                        .frame(width: 36, height: 36)
                }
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
            
            if showActions && !hideFilterAddButtoms {
                if showSaveButton {
                    Button(saveButtonTitle) {
                        saveAction?()
                    }
                    .foregroundColor(isSaveDisabled ? .gray : .blue43)
                    .disabled(isSaveDisabled)
                    .customFont(style: TypographyStyle.buttonL)
                    .padding(.trailing)
                } else {
                    Button(action: {
                        actionFilteRecords?()
                    }) {
                        Image(.filterMedicalRecord)
                            .padding(.trailing)
                            .overlay(
                                Group {
                                    if activeFiltersCount > 0 {
                                        Text("\(activeFiltersCount)")
                                            .customFont(style: TypographyStyle.bodyMRegular)
                                            .foregroundColor(.white)
                                            .padding(5)
                                            .background(Color.blue43)
                                            .clipShape(Circle())
                                            .offset(x: -10, y: -12)
                                    }
                                },
                                alignment: .topTrailing
                            )
                    }
                    
                    Button(action: {
                        actionAddNewRecords?()
                    }) {
                        addNewRecordImage
                            .padding(.trailing)
                    }
                }
            }
        }
        .overlay(
            Text(title)
                .customFont(style: TypographyStyle.buttonL)
                .frame(maxWidth: .infinity, alignment: .center)
        )
        .frame(height: 40)
    }
}

#Preview {
    MedicalRecordsHeaderView(openMedecalRecordsView: .constant(true), actionAddNewRecords: { }, actionFilteRecords: { } ,title: "TEST")
}
