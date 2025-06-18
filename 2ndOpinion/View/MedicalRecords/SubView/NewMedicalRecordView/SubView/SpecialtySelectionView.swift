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
    
    @State private var selected: String = ""
    @State private var searchText: String = ""
    @State private var isSearching: Bool = false
    @State private var isSearchActive: Bool = false
    
    private var filteredSpecialties: [String] {
        if searchText.isEmpty {
            return Constants.specialties
        } else {
            return Constants.specialties.filter {
                $0.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBarView(
                    searchText: $searchText,
                    isSearching: $isSearching,
                    isSearchActive: $isSearchActive,
                    showCancelButton: false,
                    backgroundColor: Color.grey,
                    placeholderText: "Search",
                    cornerRadius: 16
                )
                
                List(filteredSpecialties, id: \.self) { specialty in
                    HStack {
                        Text(specialty)
                        Spacer()
                        if specialty == selected {
                            Image(systemName: "checkmark")
                                .foregroundColor(Color.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selected = specialty
                    }
                }
                .listStyle(.plain)
                .navigationTitle("Specialty")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            onSave(selected)
                            presentationMode.wrappedValue.dismiss()
                        }
                        .disabled(selected.isEmpty)
                        .foregroundColor(Color.blue)
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .foregroundColor(Color.blue)
                    }
                }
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
