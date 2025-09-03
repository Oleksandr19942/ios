//
//  AttachmentButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.08.2025.
//

import SwiftUI

struct AttachmentButton: View {
    @Binding var showOptions: Bool
    @Binding var showDatePicker: Bool
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        Button(action: {
            withAnimation {
                showOptions.toggle()
                showDatePicker = false
                isFocused.wrappedValue = false 
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: "#F6F6F6"))
                
                VStack(spacing: 12) {
                    Image(.attachmentMd)
                        .frame(width: 118, height: 44)
                    
                    Text("NoAttachmentsAdded".localized)
                        .customFont(style: .bodyLRegular)
                        .foregroundColor(.gray)
                    
                    Text("AddAttachment".localized)
                        .customFont(style: .bodyLMediumTight)
                        .padding(.horizontal)
                        .foregroundColor(.black)
                        .frame(height: 36)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.grey224, lineWidth: 1)
                        )
                        .padding(.top, 4)
                }
            }
            .frame(height: 152)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}
