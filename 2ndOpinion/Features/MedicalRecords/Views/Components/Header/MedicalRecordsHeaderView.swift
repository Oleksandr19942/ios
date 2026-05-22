//
//  MedicalRecordsHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.02.2025.
//

import SwiftUI

struct MedicalRecordsHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationService
    @Binding var openMedecalRecordsView: Bool
    var dismissAction: (() -> Void)? = nil
    var actionSearchRecords: (() -> Void)? = nil
    var actionAddNewRecords: (() -> Void)? = nil
    var actionSelectFromGallery: (() -> Void)? = nil
    var actionTakePhoto: (() -> Void)? = nil
    var actionSelectFromFiles: (() -> Void)? = nil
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
    var showAddNewRecordButton: Bool = false
    var showTrailingActionsMenu: Bool = false
    var onExploreAI: (() -> Void)? = nil
    var onEditRecord: (() -> Void)? = nil
    var onDeleteRecord: (() -> Void)? = nil
    var hideFilterAddButtoms: Bool = false
    var showBackButton: Bool = true
    var accountOverlayNamespace: Namespace.ID? = nil
    var accountOverlayHeroID: String = "accountOverlayHero"

    private var shouldShowTrailingActionsMenu: Bool {
        showTrailingActionsMenu &&
        showActions &&
        onExploreAI != nil &&
        onEditRecord != nil &&
        onDeleteRecord != nil
    }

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

    private var shouldShowAddNewRecordButton: Bool {
        showAddNewRecordButton &&
        actionAddNewRecords != nil &&
        showActions &&
        !showSaveButton
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 8)
            
            HStack {
                if shouldShowAddNewRecordButton {
                    MedicalRecordsAddButton(
                        actionSearchRecords: actionSearchRecords,
                        addNewRecordImage: addNewRecordImage
                    ) { closeAndPerform in
                        AddRecordMenuView(
                            closeAndPerform: closeAndPerform,
                            actionSelectFromGallery: actionSelectFromGallery,
                            actionTakePhoto: actionTakePhoto,
                            actionSelectFromFiles: actionSelectFromFiles
                        )
                    }
                    .padding(.leading, 16)
                }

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

//                if shouldShowLeadingSearchButton && shouldShowLeadingFilterButton {
//                    DoubleCircleButton(
//                        leftAction: {
//                            actionSearchRecords?()
//                        },
//                        rightAction: {
//                            actionFilteRecords?()
//                        }
//                    ) {
//                        Image(.search)
//                    } rightContent: {
//                        ZStack(alignment: .topTrailing) {
//                            Image(.filterMedicalRecord)
//                            
//                            if activeFiltersCount > 0 {
//                                Text("\(activeFiltersCount)")
//                                    .customFont(style: .bodyMRegular)
//                                    .foregroundColor(.white)
//                                    .padding(5)
//                                    .background(Color.blue43)
//                                    .clipShape(Circle())
//                                    .offset(x: 8, y: -8)
//                            }
//                        }
//                    }
//                    .padding(.leading, 16)
//                }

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
                    }
                }

                if shouldShowTrailingActionsMenu {
                    ExpandableGlassMenuButton(menuAlignment: .topTrailing) { setMenuOpen, isMenuOpen in
                        UniversalCircleButton(action: { setMenuOpen(!isMenuOpen) }) {
                            Image(.addNewVisits)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                        }
                    } menuContent: { closeAndPerform in
                        MedicalRecordDetailActionsMenuView(
                            closeAndPerform: closeAndPerform,
                            onExploreAI: { onExploreAI?() },
                            onEdit: { onEditRecord?() },
                            onDelete: { onDeleteRecord?() }
                        )
                    }
                    .padding(.trailing, 16)
                    .zIndex(2)
                }

                if showMenuButton {
                    ZStack {
                        UserAvatarView(showsAccountMenu: true)
                        if let accountOverlayNamespace, !navigationManager.showAccountView {
                            Color.clear
                                .frame(width: 44, height: 44)
                                .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
                        }
                    }
                    .padding(.trailing, 16)
               }
            }
            .background {
                Text(title)
                    .customFont(style: .bodyLSemiCustom)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 80)
                    .allowsHitTesting(false)
            }
        }
    }
}

#Preview {
    MedicalRecordsHeaderView(openMedecalRecordsView: .constant(true), actionAddNewRecords: { }, actionFilteRecords: { } ,title: "TEST")
        .environmentObject(NavigationService())
}
