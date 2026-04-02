//
//  OptionsSelectionView.swift
//  2ndOpinion
//
//  Created by AI Assistant on 19.02.2026.
//

import SwiftUI

struct OptionsSelectionView: View {
    private static let onsetSpecificDateKey = "onset.specific_date"

    var title: String
    var optionKeys: [String]
    @Binding var selectedOptionKeys: Set<String>
    var allowsMultipleSelection: Bool = true
    var onsetSpecificDate: Binding<String?>? = nil
    var onSave: (Set<String>) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var initialSelection: Set<String> = []
    @State private var initialOnsetDate: String?
    @State private var showUnsavedChangesModal = false
    @State private var showOnsetDatePicker = false
    @State private var pendingOnsetDate = Date()

    private var isSaveDisabled: Bool {
        let hasDate = !(onsetSpecificDate?.wrappedValue?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let hasRegularSelection = selectedOptionKeys.contains { $0 != Self.onsetSpecificDateKey }
        return !hasRegularSelection && !hasDate
    }

    private var hasUnsavedChanges: Bool {
        selectedOptionKeys != initialSelection || onsetSpecificDate?.wrappedValue != initialOnsetDate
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
                .padding(.top, 8)

                ScrollView {
                    UniversalSectionView {
                        ForEach(Array(optionKeys.enumerated()), id: \.offset) { _, key in
                            onsetRow(key: key)
                            if key != optionKeys.last {
                                UniversalDivider()
                            }
                            if (onsetSpecificDate != nil) && (key == optionKeys.last) && showOnsetDatePicker {
                                datePickerSection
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
                initialOnsetDate = onsetSpecificDate?.wrappedValue
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        selectedOptionKeys = initialSelection
                        onsetSpecificDate?.wrappedValue = initialOnsetDate
                        showUnsavedChangesModal = false
                        dismiss()
                    },
                    onStay: { showUnsavedChangesModal = false }
                )
            }
        }
    }

    private func onsetRow(key: String) -> some View {
        let isDateRow = (onsetSpecificDate != nil) && (key == optionKeys.last)
        let isOtherSelected = selectedOptionKeys.contains(key)
        let isSelected = !isDateRow && isOtherSelected
        let subtitle: String? = isDateRow ? (onsetSpecificDate?.wrappedValue) : (isOtherSelected ? "✓" : nil)
        let title = isDateRow ? "onset.specific_date".localized : key.localized
        let subtitleColor: Color = {
            if isDateRow {
                return Color.black.opacity(0.56)
            } else {
                return isSelected ? .blue43 : Color.black.opacity(0.56)
            }
        }()

        return UniversalRowView(
            title: title,
            subtitle: subtitle,
            subtitleColor: subtitleColor,
            showImage: false
        ) {
            if isDateRow {
                pendingOnsetDate = dateFromString(onsetSpecificDate?.wrappedValue) ?? Date()
                showOnsetDatePicker.toggle()
            } else {
                toggle(key)
            }
        }
    }

    private var datePickerSection: some View {
        VStack(spacing: 0) {
            DatePicker("", selection: $pendingOnsetDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(.blue43)
                .padding(.horizontal, 12)
                .padding(.top, 8)

            Button(action: {
                onsetSpecificDate?.wrappedValue = stringFromDate(pendingOnsetDate)
                selectedOptionKeys = []
                showOnsetDatePicker = false
            }) {
                Text("Done".localized)
                    .customFont(style: .buttonL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.blue43)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
    }

    private func stringFromDate(_ date: Date) -> String {
        let c = Calendar.current
        let y = c.component(.year, from: date)
        let m = c.component(.month, from: date)
        let d = c.component(.day, from: date)
        return "\(y)-\(m < 10 ? "0" : "")\(m)-\(d < 10 ? "0" : "")\(d)"
    }

    private func dateFromString(_ s: String?) -> Date? {
        guard let s = s, s.count == 10 else { return nil }
        let parts = s.split(separator: "-")
        guard parts.count == 3,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]) else { return nil }
        return Calendar.current.date(from: DateComponents(year: y, month: m, day: d))
    }

    private func handleBack() {
        if hasUnsavedChanges {
            showUnsavedChangesModal = true
        } else {
            dismiss()
        }
    }

    private func toggle(_ key: String) {
        var next: Set<String>
        if allowsMultipleSelection {
            next = selectedOptionKeys
            if next.contains(key) { next.remove(key) } else { next.insert(key) }
        } else {
            next = selectedOptionKeys.contains(key) ? [] : [key]
        }
        if !next.isEmpty {
            onsetSpecificDate?.wrappedValue = nil
        }
        selectedOptionKeys = next
    }

    private func handleSave() {
        onSave(selectedOptionKeys)
        dismiss()
    }
}
