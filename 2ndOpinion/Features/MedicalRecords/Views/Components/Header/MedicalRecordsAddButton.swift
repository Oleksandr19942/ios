//
//  MedicalRecordsAddButton.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordsAddButton<MenuContent: View>: View {
    var hasMultipleRecords: Bool
    var actionSearchRecords: (() -> Void)?
    var addNewRecordImage: Image
    private let menuContentBuilder: (@escaping (@escaping () -> Void) -> Void) -> MenuContent

    @State private var menuProgress: CGFloat = 0
    @State private var isMenuOpen: Bool = false
    @State private var measuredLabelSize: CGSize

    init(
        hasMultipleRecords: Bool,
        actionSearchRecords: (() -> Void)? = nil,
        addNewRecordImage: Image,
        @ViewBuilder menuContent: @escaping (@escaping (@escaping () -> Void) -> Void) -> MenuContent
    ) {
        self.hasMultipleRecords = hasMultipleRecords
        self.actionSearchRecords = actionSearchRecords
        self.addNewRecordImage = addNewRecordImage
        self.menuContentBuilder = menuContent
        _measuredLabelSize = State(
            initialValue: hasMultipleRecords
                ? CGSize(width: 88, height: 44)
                : CGSize(width: 44, height: 44)
        )
    }

    private func setMenuOpen(_ open: Bool) {
        withAnimation(.snappy(duration: 0.55, extraBounce: 0.05)) {
            isMenuOpen = open
            menuProgress = open ? 1 : 0
        }
    }

    private func closeAndPerform(_ action: @escaping () -> Void) {
        setMenuOpen(false)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.55))
            action()
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isMenuOpen {
                Color.black.opacity(0.001)
                    .contentShape(Rectangle())
                    .frame(width: 4000, height: 4000)
                    .onTapGesture { setMenuOpen(false) }
            }

            ExpandableGlassMenu(
                alignment: .topLeading,
                progress: menuProgress,
                labelSize: measuredLabelSize,
                cornerRadius: 32
            ) {
                menuContentBuilder(closeAndPerform)
            } label: {
                buttonLabel
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                        if size != measuredLabelSize { measuredLabelSize = size }
                    }
            }
        }
        .frame(width: measuredLabelSize.width, height: measuredLabelSize.height, alignment: .topLeading)
    }

    @ViewBuilder
    private var buttonLabel: some View {
        if hasMultipleRecords {
            DoubleCircleButton(
                leftAction: { setMenuOpen(!isMenuOpen) },
                rightAction: { actionSearchRecords?() }
            ) {
                addNewRecordImage
            } rightContent: {
                Image(.search)
            }
        } else {
            UniversalCircleButton(action: { setMenuOpen(!isMenuOpen) }) {
                addNewRecordImage
            }
        }
    }
}
