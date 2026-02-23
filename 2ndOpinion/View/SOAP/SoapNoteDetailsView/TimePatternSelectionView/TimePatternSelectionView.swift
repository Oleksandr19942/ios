//
//  TimePatternSelectionView.swift
//  2ndOpinion
//

import SwiftUI

struct TimePatternSelectionView: View {
    @Binding var timePattern: String?
    var onSave: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPattern: TimePatternKind?
    @State private var selectedDuration: TimeDurationOption?
    @State private var selectedFrequency: TimeFrequencyOption?
    @State private var initialPattern: TimePatternKind?
    @State private var initialDuration: TimeDurationOption?
    @State private var initialFrequency: TimeFrequencyOption?
    @State private var showUnsavedChangesModal = false

    private var isIntermittent: Bool {
        selectedPattern == .intermittent
    }

    private var isSaveDisabled: Bool {
        selectedPattern == nil
    }

    private var hasUnsavedChanges: Bool {
        selectedPattern != initialPattern
            || selectedDuration != initialDuration
            || selectedFrequency != initialFrequency
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Save".localized,
                    title: "Time pattern".localized,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleBack,
                    onRightTap: handleSave
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        SettingsSectionHeaderView(title: "PATTERN".localized)
                            .padding(.bottom, 8)
                        UniversalSectionView {
                            ForEach(Array(TimePatternKind.allCases.enumerated()), id: \.element) { _, option in
                                UniversalRowWithSubTitleView(
                                    title: option.rawValue.localized,
                                    subtitle: option.subtitleKey.localized,
                                    subtitleImage: selectedPattern == option ? "✓" : nil,
                                    subtitleColor: selectedPattern == option ? Color.blue43 : Color.black.opacity(0.56),
                                    action: { togglePattern(option) }
                                )
                                if option != TimePatternKind.allCases.last {
                                    UniversalDivider()
                                }
                            }
                        }

                        if isIntermittent {
                            SettingsSectionHeaderView(title: "DURATION".localized)
                                .padding(.top, 24)
                                .padding(.bottom, 8)
                            UniversalSectionView {
                                ForEach(Array(TimeDurationOption.allCases.enumerated()), id: \.element) { _, option in
                                    UniversalRowView(
                                        title: option.rawValue.localized,
                                        subtitle: selectedDuration == option ? "✓" : nil,
                                        subtitleColor: selectedDuration == option ? Color.blue43 : Color.black.opacity(0.56),
                                        showImage: false,
                                        action: { toggleDuration(option) }
                                    )
                                    if option != TimeDurationOption.allCases.last {
                                        UniversalDivider()
                                    }
                                }
                            }

                            SettingsSectionHeaderView(title: "FREQUENCY".localized)
                                .padding(.top, 24)
                                .padding(.bottom, 8)
                            UniversalSectionView {
                                ForEach(Array(TimeFrequencyOption.allCases.enumerated()), id: \.element) { _, option in
                                    UniversalRowView(
                                        title: option.rawValue.localized,
                                        subtitle: selectedFrequency == option ? "✓" : nil,
                                        subtitleColor: selectedFrequency == option ? Color.blue43 : Color.black.opacity(0.56),
                                        showImage: false,
                                        action: { toggleFrequency(option) }
                                    )
                                    if option != TimeFrequencyOption.allCases.last {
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
                parseTimePattern(timePattern)
                initialPattern = selectedPattern
                initialDuration = selectedDuration
                initialFrequency = selectedFrequency
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        selectedPattern = initialPattern
                        selectedDuration = initialDuration
                        selectedFrequency = initialFrequency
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

    private func parseTimePattern(_ raw: String?) {
        guard let raw = raw, !raw.isEmpty else {
            selectedPattern = nil
            selectedDuration = nil
            selectedFrequency = nil
            return
        }
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        selectedPattern = TimePatternKind(rawValue: parts[0])
        if selectedPattern != .intermittent {
            selectedDuration = nil
            selectedFrequency = nil
            return
        }
        selectedDuration = parts.count > 1 && !parts[1].isEmpty ? TimeDurationOption(rawValue: parts[1]) : nil
        selectedFrequency = parts.count > 2 && !parts[2].isEmpty ? TimeFrequencyOption(rawValue: parts[2]) : nil
    }

    private func togglePattern(_ option: TimePatternKind) {
        if selectedPattern == option {
            selectedPattern = nil
            selectedDuration = nil
            selectedFrequency = nil
        } else {
            selectedPattern = option
            if option != .intermittent {
                selectedDuration = nil
                selectedFrequency = nil
            }
        }
    }

    private func toggleDuration(_ option: TimeDurationOption) {
        selectedDuration = selectedDuration == option ? nil : option
    }

    private func toggleFrequency(_ option: TimeFrequencyOption) {
        selectedFrequency = selectedFrequency == option ? nil : option
    }

    private func combinedString() -> String? {
        guard let pattern = selectedPattern else { return nil }
        if pattern == .intermittent {
            var parts = [pattern.rawValue]
            if let d = selectedDuration { parts.append(d.rawValue) }
            if let f = selectedFrequency { parts.append(f.rawValue) }
            return parts.joined(separator: ",")
        }
        return pattern.rawValue
    }

    private func handleBack() {
        if hasUnsavedChanges {
            showUnsavedChangesModal = true
        } else {
            dismiss()
        }
    }

    private func handleSave() {
        let value = combinedString()
        timePattern = value
        onSave(value)
        dismiss()
    }
}
