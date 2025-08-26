//
//  EditUserProfifeView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import SwiftUI

struct EditUserProfileView: View {
    @Environment(\.dismiss) var dismiss
    let selectionType: SelectionType
    let initialValue: String?
    let onValueSelected: (String) -> Void

    @State private var selectedValue: String?
    @State private var showUnsavedChangesModal = false

    private var hasUnsavedChanges: Bool {
        selectedValue != initialValue
    }

    init(selectionType: SelectionType, initialValue: String?, onValueSelected: @escaping (String) -> Void) {
        self.selectionType = selectionType
        self.initialValue = initialValue
        self.onValueSelected = onValueSelected
        _selectedValue = State(initialValue: initialValue)
    }

    var body: some View {
        ZStack {
            List(selectionType.localizedOptions.indices, id: \.self) { index in
                let option = selectionType.localizedOptions[index]
                let subtitle = selectionType.optionSubtitles[index]
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(option)
                            .customFont(style: .bodyLRegular)
                        if !subtitle.isEmpty {
                            Text(subtitle.localized)
                                .customFont(style: .bodySRegular)
                                .foregroundColor(.gray)
                        }
                    }
                    Spacer()
                    if selectedValue == option {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue43)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if selectedValue == option {
                        selectedValue = nil
                    } else {
                        selectedValue = option
                        if selectionType == .language, let value = selectedValue {
                            LanguageManager.shared.currentLanguage = value == "English" ? "en" : "uk"
                        }
                    }
                }
            }
            .navigationTitle(selectionType.localizedTitle)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: {
                        if hasUnsavedChanges {
                            showUnsavedChangesModal = true
                        } else {
                            dismiss()
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.blue43)
                            .frame(width: 16, height: 16)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done".localized) {
                        if let value = selectedValue {
                            onValueSelected(value)
                            dismiss()
                        }
                    }
                    .disabled(selectedValue == nil)
                    .foregroundColor(selectedValue == nil ? .gray : .blue43)
                }
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: { dismiss() },
                    onStay: { showUnsavedChangesModal = false }
                )
            }
        }
    }
}
