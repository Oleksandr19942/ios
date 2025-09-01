//
//  EditUserProfifeView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import SwiftUI

struct EditUserProfileView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    let selectionType: SelectionType
    let initialValue: String?
    let onValueSelected: (String) -> Void
    
    @State private var selectedValue: String?
    @State private var showUnsavedChangesModal = false
    
    private var normalizedSelectedValue: String? {
        if selectionType == .language {
            return languageManager.displayLanguage(selectedValue ?? "")
        } else {
            return selectedValue
        }
    }
    
    private var normalizedInitialValue: String? {
        if selectionType == .language {
            return languageManager.displayLanguage(initialValue ?? "")
        } else {
            return initialValue
        }
    }
    
    private var hasUnsavedChanges: Bool {
        normalizedSelectedValue != normalizedInitialValue
    }
    
    init(selectionType: SelectionType, initialValue: String?, onValueSelected: @escaping (String) -> Void) {
        self.selectionType = selectionType
        self.initialValue = initialValue
        self.onValueSelected = onValueSelected
        
        if selectionType == .language {
            _selectedValue = State(initialValue: LanguageManager.shared.currentLanguage)
        } else {
            _selectedValue = State(initialValue: initialValue)
        }
    }
    
    var body: some View {
        ZStack {
            List(selectionType.localizedOptions.indices, id: \.self) { index in
                let option = selectionType.localizedOptions[index]
                let subtitle = selectionType.optionSubtitles[index]
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectionType == .language
                             ? languageManager.displayLanguage(option)
                             : option)
                        .customFont(style: .bodyLRegular)
                        
                        if !subtitle.isEmpty {
                            Text(subtitle.localized)
                                .customFont(style: .bodySRegular)
                                .foregroundColor(.gray)
                        }
                    }
                    Spacer()
                    if selectionType == .language {
                        if languageManager.displayLanguage(selectedValue ?? "") == languageManager.displayLanguage(option) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue43)
                        }
                    } else {
                        if selectedValue == option {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue43)
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if selectedValue == option {
                        selectedValue = nil
                    } else {
                        selectedValue = option
                        if selectionType == .language {
                            LanguageManager.shared.currentLanguage = languageManager.displayLanguage(option)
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
                        guard let value = normalizedSelectedValue else { return }
                        if selectionType == .language {
                            LanguageManager.shared.currentLanguage = value
                        }
                        onValueSelected(value)
                        dismiss()
                    }
                    .disabled(!hasUnsavedChanges)
                    .foregroundColor(!hasUnsavedChanges ? .gray : .blue43)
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

