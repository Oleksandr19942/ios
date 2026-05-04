//
//  BloodPressureEditView.swift
//  2ndOpinion
//

import SwiftUI

struct BloodPressureEditView: View {
    @Binding var bloodPressure: String?
    var onSave: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @FocusState private var systolicFocused: Bool
    @State private var systolic: String = ""
    @State private var diastolic: String = ""
    @State private var initialSystolic: String = ""
    @State private var initialDiastolic: String = ""
    @State private var showUnsavedChangesModal = false

    private var hasChanges: Bool {
        systolic != initialSystolic || diastolic != initialDiastolic
    }

    private var isSaveDisabled: Bool {
        !hasChanges
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Save".localized,
                    title: "Blood pressure".localized,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleBack,
                    onRightTap: handleSave
                )
                .padding(.top, 8)

                UniversalSectionView {
                    LabeledTextFieldRow(
                        label: "Systolic".localized,
                        text: $systolic,
                        placeholder: "blood_pressure.systolic_placeholder".localized,
                        keyboardType: .decimalPad,
                        isFocused: $systolicFocused
                    )
                    UniversalDivider()
                    LabeledTextFieldRow(
                        label: "Diastolic".localized,
                        text: $diastolic,
                        placeholder: "blood_pressure.diastolic_placeholder".localized,
                        keyboardType: .decimalPad
                    )
                }
                .padding(.top, 24)

                Spacer()
            }
            .background(Color.background)
            .navigationBarBackButtonHidden(true)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                parseBloodPressure(bloodPressure)
                initialSystolic = systolic
                initialDiastolic = diastolic
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    systolicFocused = true
                }
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        systolic = initialSystolic
                        diastolic = initialDiastolic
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

    private func parseBloodPressure(_ raw: String?) {
        guard let raw = raw, !raw.isEmpty else {
            systolic = ""
            diastolic = ""
            return
        }
        let parts = raw.split(separator: "/", omittingEmptySubsequences: false).map { String($0).trimmingCharacters(in: .whitespaces) }
        systolic = parts.count > 0 ? parts[0] : ""
        diastolic = parts.count > 1 ? parts[1] : ""
    }

    private func combinedValue() -> String? {
        let s = systolic.trimmingCharacters(in: .whitespacesAndNewlines)
        let d = diastolic.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty && d.isEmpty { return nil }
        if s.isEmpty { return "/" + d }
        if d.isEmpty { return s + "/" }
        return s + "/" + d
    }

    private func handleBack() {
        if hasChanges {
            showUnsavedChangesModal = true
        } else {
            dismiss()
        }
    }

    private func handleSave() {
        let value = combinedValue()
        bloodPressure = value
        onSave(value)
        dismiss()
    }
}
