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
    let onValueSelected: (String?) -> Void
    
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
    
    init(selectionType: SelectionType, initialValue: String?, onValueSelected: @escaping (String?) -> Void) {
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
            VStack {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: hasUnsavedChanges ? "Done".localized : nil,
                    title: selectionType.localizedTitle,
                    onLeftTap: {
                        if hasUnsavedChanges {
                            showUnsavedChangesModal = true
                        } else {
                            dismiss()
                        }
                    },
                    onRightTap: {
                        if selectionType == .language,
                           let value = normalizedSelectedValue {
                            LanguageManager.shared.currentLanguage = value
                        }
                        onValueSelected(normalizedSelectedValue)
                        dismiss()
                    }
                )
                .padding(.top, 24)
                ScrollView {
                    UniversalSectionView {
                        ForEach(selectionType.localizedOptions.indices, id: \.self) { index in
                            let option = selectionType.localizedOptions[index]
                            let subtitle = selectionType.optionSubtitles[index]
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(selectionType == .language
                                         ? languageManager.displayLanguage(option)
                                         : option)
                                    .foregroundColor(.primary)
                                    .customFont(style: .bodyLRegular16_20)
                                    
                                    if !subtitle.isEmpty {
                                        Text(subtitle.localized)
                                            .foregroundColor(Color.black.opacity(0.56))
                                            .customFont(style: .bodyLRegular16_20)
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
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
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
                            
                            if index != selectionType.localizedOptions.indices.last {
                                UniversalDivider()
                            }
                        }
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                
            }
            .background(Color.background)
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: { dismiss() },
                    onStay: { showUnsavedChangesModal = false }
                )
            }
        }
    }
}
