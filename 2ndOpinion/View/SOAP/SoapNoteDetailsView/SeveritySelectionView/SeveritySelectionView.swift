//
//  SeveritySelectionView.swift
//  2ndOpinion
//

import SwiftUI

struct SeveritySelectionView: View {
    @Binding var selectedKey: String?
    var onSave: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var initialSelection: SeverityOption?
    @State private var showUnsavedChangesModal = false

    private var selected: SeverityOption? {
        get { SeverityOption(storageValue: selectedKey) }
        set { selectedKey = newValue?.rawValue }
    }

    private var isSaveDisabled: Bool {
        selected == nil || !hasUnsavedChanges
    }

    private var hasUnsavedChanges: Bool {
        selected != initialSelection
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Save".localized,
                    title: "Severity".localized,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleBack,
                    onRightTap: handleSave
                )

                ScrollView {
                    UniversalSectionView {
                        ForEach(Array(SeverityOption.allCases.enumerated()), id: \.element) { _, option in
                            UniversalRowWithSubTitleView(
                                title: option.rawValue.localized,
                                subtitle: option.subtitleKey.localized,
                                subtitleImage: selected == option ? "✓" : nil,
                                subtitleColor: selected == option ? Color.blue43 : Color.black.opacity(0.56),
                                action: { select(option) }
                            )
                            if option != SeverityOption.allCases.last {
                                UniversalDivider()
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .background(Color.background)
            .navigationBarBackButtonHidden(true)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                initialSelection = selected
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        selectedKey = initialSelection?.rawValue
                        showUnsavedChangesModal = false
                        dismiss()
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
    }

    private func handleBack() {
        if hasUnsavedChanges {
            showUnsavedChangesModal = true
        } else {
            dismiss()
        }
    }

    private func select(_ option: SeverityOption) {
        selectedKey = option.rawValue
    }

    private func handleSave() {
        onSave(selectedKey)
        dismiss()
    }
}
