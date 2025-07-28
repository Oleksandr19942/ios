//
//  EditUserProfifeView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import SwiftUI

struct EditUserProfifeView: View {
    @Environment(\.dismiss) var dismiss
    let selectionType: SelectionType
    let onValueSelected: (String) -> Void
    
    @State private var selectedValue: String? = nil

    var body: some View {
        NavigationView {
            List(selectionType.options, id: \.self) { option in
                HStack {
                    Text(option)
                        .customFont(style: TypographyStyle.bodyLRegular)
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
                    }
                }
            }
            .navigationTitle(selectionType.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.blue43)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let value = selectedValue {
                            onValueSelected(value)
                            dismiss()
                        }
                    }
                    .disabled(selectedValue == nil)
                    .foregroundColor(selectedValue == nil ? .gray : .blue43)
                }
            }
        }
    }
}
