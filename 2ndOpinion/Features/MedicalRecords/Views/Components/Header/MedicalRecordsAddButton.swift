//
//  MedicalRecordsAddButton.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordsAddButton<MenuContent: View>: View {
    @EnvironmentObject private var medicalRecordsViewModel: MedicalRecordsViewModel

    var actionSearchRecords: (() -> Void)?
    var addNewRecordImage: Image
    private let menuContentBuilder: (@escaping (@escaping () -> Void) -> Void) -> MenuContent

    private var shouldShowDoubleCircleButton: Bool {
        medicalRecordsViewModel.allRecords.count > 0
    }

    private var defaultLabelSize: CGSize {
        shouldShowDoubleCircleButton ? CGSize(width: 88, height: 44) : CGSize(width: 44, height: 44)
    }

    init(
        actionSearchRecords: (() -> Void)? = nil,
        addNewRecordImage: Image,
        @ViewBuilder menuContent: @escaping (@escaping (@escaping () -> Void) -> Void) -> MenuContent
    ) {
        self.actionSearchRecords = actionSearchRecords
        self.addNewRecordImage = addNewRecordImage
        self.menuContentBuilder = menuContent
    }

    var body: some View {
        ExpandableGlassMenuButton(
            menuAlignment: .topLeading,
            defaultLabelSize: defaultLabelSize
        ) { setMenuOpen, isMenuOpen in
            buttonLabel(setMenuOpen: setMenuOpen, isMenuOpen: isMenuOpen)
        } menuContent: { closeAndPerform in
            menuContentBuilder(closeAndPerform)
        }
    }

    @ViewBuilder
    private func buttonLabel(
        setMenuOpen: @escaping (Bool) -> Void,
        isMenuOpen: Bool
    ) -> some View {
        if shouldShowDoubleCircleButton {
            DoubleCircleButton(
                leftAction: { setMenuOpen(!isMenuOpen) },
                rightAction: {
                    if isMenuOpen { setMenuOpen(false) }
                    actionSearchRecords?()
                },
            ) {
                addNewRecordImage
                    .frame(width: 24, height: 24)
            } rightContent: {
                Image(.search)
                    .frame(width: 24, height: 24)
            }
        } else {
            UniversalCircleButton(action: { setMenuOpen(!isMenuOpen) }) {
                addNewRecordImage
            }
        }
    }
}
