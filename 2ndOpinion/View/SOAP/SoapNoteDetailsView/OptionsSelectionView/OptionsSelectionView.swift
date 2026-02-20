//
//  OptionsSelectionView.swift
//  2ndOpinion
//
//  Created by AI Assistant on 19.02.2026.
//

import SwiftUI

struct OptionsSelectionView: View {
    var title: String
    var optionKeys: [String]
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
                    title: title,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleBack,
                    onRightTap: handleSave
                )

                ScrollView {
                    UniversalSectionView {
                        ForEach(Array(optionKeys.enumerated()), id: \.offset) { _, key in
                            UniversalRowView(
                                title: key.localized,
                                subtitle: selectedOptionKeys.contains(key) ? "✓" : nil,
                                subtitleColor: selectedOptionKeys.contains(key) ? .blue43 : Color.black.opacity(0.56),
                                showImage: false
                            ) {
                                toggle(key)
                            }
                            if key != optionKeys.last {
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
        if next.contains(key) { next.remove(key) } else { next.insert(key) }
        selectedOptionKeys = next
    }

    private func handleSave() {
        onSave()
        dismiss()
    }
}

// MARK: - Набори опцій для полів SOAP

enum SoapSelectionOptions {
    static let onset: [String] = [
        "onset.just_now",
        "onset.today",
        "onset.yesterday",
        "onset.few_days_ago",
        "onset.week_ago",
        "onset.few_weeks_ago",
        "onset.month_ago",
        "onset.several_months_ago",
        "onset.more_than_year_ago",
        "onset.not_sure"
//        "onset.specific_date"
    ]

    static let sensation: [String] = [
        "sensation.sharp_stabbing",
        "sensation.dull_aching",
        "sensation.throbbing",
        "sensation.burning",
        "sensation.shooting_electric",
        "sensation.tingling_pins_needles",
        "sensation.numb",
        "sensation.pressure_like",
        "sensation.heavy",
        "sensation.tender_to_touch",
        "sensation.radiating",
        "sensation.pulling",
        "sensation.tearing",
        "sensation.stiff",
        "sensation.gnawing",
        "sensation.colicky",
        "sensation.itching"
    ]
}
