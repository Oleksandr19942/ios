//
//  SelectionListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SelectionListView: View {
    @Binding var selectedValue: String
    @Environment(\.dismiss) var dismiss
    
    let title: String
    let options: [String]
    
    var body: some View {
        VStack(spacing: 0) {
            MedicationsHeaderView(
                title: title,
                showDone: false,
                onBack: { dismiss() }
            )
            
            List(options, id: \.self) { option in
                HStack {
                    Text(option)
                        .customFont(style: TypographyStyle.bodyLRegular)
                    Spacer()
                    if option == selectedValue {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedValue = option
                    dismiss()
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .background(Color(.systemGroupedBackground))
    }
}


#Preview {
    SelectionListView(selectedValue: .constant(""), title: "Test", options: ["1", "2", "3"])
}
