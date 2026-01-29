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
    let subtitle: [String: String]?
    
    @State private var tempSelectedValue: String = ""
    @State private var showUnsavedChangesModal = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                MedicationsHeaderView(
                    title: title,
                    showDone: true,
                    onBack: {
                        if tempSelectedValue != selectedValue {
                            showUnsavedChangesModal = true
                        } else {
                            dismiss()
                        }
                    },
                    onDone: {
                        selectedValue = tempSelectedValue
                        dismiss()
                    },
                    isFormValid: tempSelectedValue != selectedValue
                )
                
                List(options, id: \.self) { option in
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(option)
                                .customFont(style: TypographyStyle.bodyLRegular)
                            
                            if let subtitle = subtitle?[option] {
                                Text(subtitle)
                                    .customFont(style: TypographyStyle.bodySRegular)
                                    .foregroundColor(.gray)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        
                        Spacer()
                        
                        if option == tempSelectedValue {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                                .frame(width: 24, height: 24)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        tempSelectedValue = (tempSelectedValue == option) ? "" : option
                    }
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .toolbar(.hidden, for: .navigationBar)
            .background(Color.background)
            .onAppear {
                tempSelectedValue = selectedValue
            }
            
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        dismiss()
                        showUnsavedChangesModal = false
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
    }
}

#Preview {
    SelectionListView(selectedValue: .constant(""), title: "Test", options: ["1", "2", "3"], subtitle: nil)
}
