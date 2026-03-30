//
//  MedicalRecordsHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationManager
    @Binding var openMedecalRecordsView: Bool
    var dismissAction: (() -> Void)? = nil
    var actionSearchRecords: (() -> Void)? = nil
    var actionAddNewRecords: (() -> Void)? = nil
    var actionFilteRecords: (() -> Void)? = nil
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
    var showBackButton: Bool = true
    var accountOverlayNamespace: Namespace.ID? = nil
    var accountOverlayHeroID: String = "accountOverlayHero"

    private var shouldShowLeadingSearchButton: Bool {
        showActions &&
        actionSearchRecords != nil &&
        !hideFilterAddButtoms &&
        !showSaveButton &&
        !showBackButton &&
        !useCancelTextButton
    }

    private var shouldShowLeadingFilterButton: Bool {
        showActions && !hideFilterAddButtoms && !showSaveButton && !showBackButton && !useCancelTextButton
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)

            HStack {
                if useCancelTextButton {
                    UniversalWidthCircleButton(action: {
                        if let dismissAction = dismissAction {
                            dismissAction()
                        } else {
                            openMedecalRecordsView = false
                        }
                    }) {
                        Text("Cancel".localized)
                            .foregroundColor(.blue43)
                            .customFont(style: .buttonL)
                    }
                    .padding(.leading)
                } else if showBackButton {
                    UniversalCircleButton(action: {
                        if let dismissAction = dismissAction {
                            dismissAction()
                        } else {
                            openMedecalRecordsView = false
                        }
                    }) {
                        Image(.arrowLeft)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .padding(.leading, 16)
                }

                if shouldShowLeadingSearchButton {
                    searchButton
                        .padding(.leading, 16)
                }

                if shouldShowLeadingFilterButton {
                    filterButton
                        .padding(.leading, shouldShowLeadingSearchButton ? 8 : 16)
                }

                Spacer()

                if showActions && !hideFilterAddButtoms {
                    if showSaveButton {
                        UniversalWidthCircleButton(action: {
                            saveAction?()
                        }) {
                            Text(saveButtonTitle)
                                .foregroundColor(isSaveDisabled ? .gray : .blue43)
                                .customFont(style: .buttonL)
                        }
                        .disabled(isSaveDisabled)
                        .padding(.trailing)
                    } else {
                        HStack(spacing: 8) {
                            if !shouldShowLeadingFilterButton {
                                filterButton
                            }

                            UniversalCircleButton(action: {
                                actionAddNewRecords?()
                            }) {
                                addNewRecordImage
                            }
                        }
                        .padding(.trailing, 16)
                    }
                }

                if showMenuButton {
                    if let accountOverlayNamespace {
                        UniversalCircleButton(action: {
                            hideKeyboard()
                            withAnimation(.spring()) {
                                navigationManager.showAccountView = true
                            }
                        }) {
                            ZStack {
                                UserAvatarView()
                                // Ghost view participates in hero animation; visible avatar stays put.
                                if !navigationManager.showAccountView {
                                    Color.clear
                                        .frame(width: 44, height: 44)
                                        .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
                                }
                            }
                        }
                        .padding(.trailing, 16)
                    } else {
                        UniversalCircleButton(action: {
                            hideKeyboard()
                            withAnimation(.spring()) {
                                navigationManager.showAccountView = true
                            }
                        }) {
                            UserAvatarView()
                        }
                        .padding(.trailing, 16)
                    }
               }
            }
            .overlay(
                Text(title)
                    .customFont(style: .bodyLSemiCustom)
                    .frame(maxWidth: .infinity, alignment: .center)
            )
            .frame(height: 40)
        }
    }

    private var filterButton: some View {
        UniversalCircleButton(action: {
            actionFilteRecords?()
        }) {
            Image(.filterMedicalRecord)
        }
        .overlay(alignment: .topTrailing) {
            if activeFiltersCount > 0 {
                Text("\(activeFiltersCount)")
                    .customFont(style: .bodyMRegular)
                    .foregroundColor(.white)
                    .padding(5)
                    .background(Color.blue43)
                    .clipShape(Circle())
                    .offset(x: -10, y: -12)
            }
        }
    }

    private var searchButton: some View {
        UniversalCircleButton(action: {
            actionSearchRecords?()
        }) {
            Image(.search)
        }
    }
}

#Preview {
    MedicalRecordsHeaderView(openMedecalRecordsView: .constant(true), actionAddNewRecords: { }, actionFilteRecords: { } ,title: "TEST")
        .environmentObject(NavigationManager())
}
