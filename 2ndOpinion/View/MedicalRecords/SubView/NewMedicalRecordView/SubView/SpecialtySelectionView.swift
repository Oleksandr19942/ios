//
//  SpecialtySelectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.06.2025.
//

import SwiftUI

struct SpecialtySelectionView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var initialSpecialty: String
    var onSave: (String) -> Void
    var showSearch: Bool = true
    var showApplyButton: Bool = false
    var shouldShowUnsavedChangesAlert: Bool = true

    @State private var selected: String = ""
    @State private var searchText: String = ""
    @State private var isSearching: Bool = false
    @State private var isSearchActive: Bool = false
    @State private var showUnsavedChangesAlert = false
    @FocusState private var isSearchFieldFocused: Bool

    private var hasChanges: Bool {
        selected != initialSpecialty
    }

    private var filteredSpecialties: [String] {
        let all = Constants.specialtiesKeys.map { $0.localized }
        if searchText.isEmpty {
            return all
        } else {
            return all.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        ZStack {
            NavigationView {
                VStack {
                    MedicalRecordsHeaderView(
                        openMedecalRecordsView: .constant(false),
                        dismissAction: {
                            if hasChanges && shouldShowUnsavedChangesAlert {
                                isSearchFieldFocused = false
                                showUnsavedChangesAlert = true
                            } else {
                                presentationMode.wrappedValue.dismiss()
                            }
                        },
                        saveAction: {
                            onSave(selected)
                            presentationMode.wrappedValue.dismiss()
                        },
                        showSaveButton: !showApplyButton,
                        isSaveDisabled: selected.isEmpty,
                        title: "specialty".localized,
                        showActions: !showApplyButton
                    )

                    if showSearch {
                        SearchBarView(
                            searchText: $searchText,
                            isSearching: $isSearching,
                            isSearchActive: $isSearchActive,
                            showCancelButton: false,
                            backgroundColor: Color.grey,
                            placeholderText: "search_placeholder".localized,
                            cornerRadius: 25
                        )
                        .focused($isSearchFieldFocused)
                        .padding(.top, 8)
                    }

                    List {
                        ForEach(filteredSpecialties.indices, id: \.self) { index in
                            let specialty = filteredSpecialties[index]
                            HStack {
                                Text(specialty)
                                    .customFont(style: .bodyLRegular)
                                Spacer()
                                if specialty == selected {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(Color.blue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selected = (selected == specialty) ? "" : specialty
                            }
                            .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
                            .listRowSeparator(showSearch ? .visible : .hidden, edges: .bottom)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal)
                    .padding(.top, showSearch ? 8 : 8)

                    if showApplyButton {
                        ApplyButton(isEnabled: !selected.isEmpty) {
                            onSave(selected)
                            presentationMode.wrappedValue.dismiss()
                        }
                        .padding(.horizontal)
                    }
                }
                .background(Color.background)
            }
            .navigationBarHidden(true)

            if showUnsavedChangesAlert {
                UnsavedChangesModalView(
                    onLeave: {
                        presentationMode.wrappedValue.dismiss()
                    },
                    onStay: {
                        showUnsavedChangesAlert = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            isSearchFieldFocused = true 
                        }
                    }
                )
            }
        }
        .onAppear {
            selected = initialSpecialty
        }
    }
}

#Preview {
    SpecialtySelectionView(initialSpecialty: "Test", onSave: {_ in })
}
