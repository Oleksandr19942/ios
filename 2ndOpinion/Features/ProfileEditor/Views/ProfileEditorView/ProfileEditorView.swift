//
//  ProfileEditorView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import SwiftUI

struct EditUserProfileView: View {
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(\.dismiss) var dismiss

    let selectionType: SelectionType
    let initialValue: String?
    let topPadding: CGFloat
    let onValueSelected: (String?) -> Void

    @State private var selectedValue: String?
    @State private var showUnsavedChangesModal = false

    private var hasUnsavedChanges: Bool {
        selectedValue != initialValue
    }

    init(
        selectionType: SelectionType,
        initialValue: String?,
        topPadding: CGFloat = 0,
        onValueSelected: @escaping (String?) -> Void
    ) {
        self.selectionType = selectionType
        self.initialValue = initialValue
        self.topPadding = topPadding
        self.onValueSelected = onValueSelected
        _selectedValue = State(initialValue: initialValue)
    }

    var body: some View {
        ZStack {
            VStack {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Done".localized,
                    title: selectionType.localizedTitle,
                    isRightDisabled: !hasUnsavedChanges,
                    useCircleLeftButton: false,
                    onLeftTap: {
                        if hasUnsavedChanges {
                            showUnsavedChangesModal = true
                        } else {
                            dismiss()
                        }
                    },
                    onRightTap: {
                        onValueSelected(selectedValue)
                        dismiss()
                    }
                )
                .padding(.top, topPadding)
                ScrollView {
                    UniversalSectionView {
                        ForEach(selectionType.options.indices, id: \.self) { index in
                            let option = selectionType.options[index]
                            let subtitle = selectionType.optionSubtitles[index]

                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(option.localized)
                                        .foregroundColor(.primary)
                                        .customFont(style: .bodyLRegular16_20)

                                    if !subtitle.isEmpty {
                                        Text(subtitle.localized)
                                            .foregroundColor(Color.black.opacity(0.56))
                                            .customFont(style: .bodyLRegular16_20)
                                    }
                                }
                                Spacer()
                                if selectedValue == option {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue43)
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
        .onAppear {
            navigationManager.isUserProfileDetailsFlowPresented = true
        }
        .onDisappear {
            navigationManager.isUserProfileDetailsFlowPresented = false
        }
    }
}
