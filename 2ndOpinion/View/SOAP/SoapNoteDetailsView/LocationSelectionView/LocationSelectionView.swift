//
//  LocationSelectionView.swift
//  2ndOpinion
//

import SwiftUI

struct LocationSelectionView: View {
    @Binding var selectedOptionKeys: Set<String>
    var onSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var initialSelection: Set<String> = []
    @State private var showUnsavedChangesModal = false

    private var isSaveDisabled: Bool {
        selectedOptionKeys.isEmpty
    }

    private var hasUnsavedChanges: Bool {
        selectedOptionKeys != initialSelection
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Save".localized,
                    title: "Location".localized,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleBack,
                    onRightTap: handleSave
                )
                .padding(.top, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(LocationSection.allCases.enumerated()), id: \.element) { index, section in
                            SettingsSectionHeaderView(title: section.rawValue.localized)
                                .padding(.top, index == 0 ? 0 : 24)
                                .padding(.bottom, 8)

                            UniversalSectionView {
                                ForEach(Array(section.optionKeys.enumerated()), id: \.offset) { optionIndex, key in
                                    UniversalRowView(
                                        title: key.localized,
                                        subtitle: selectedOptionKeys.contains(key) ? "✓" : nil,
                                        subtitleColor: selectedOptionKeys.contains(key) ? .blue43 : Color.black.opacity(0.56),
                                        showImage: false
                                    ) {
                                        toggle(key)
                                    }
                                    if optionIndex < section.optionKeys.count - 1 {
                                        UniversalDivider()
                                    }
                                }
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
                initialSelection = selectedOptionKeys
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        selectedOptionKeys = initialSelection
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

    private func toggle(_ key: String) {
        var next = selectedOptionKeys
        if next.contains(key) {
            next.remove(key)
        } else {
            next.insert(key)
        }
        selectedOptionKeys = next
    }

    private func handleSave() {
        onSave()
        dismiss()
    }
}
