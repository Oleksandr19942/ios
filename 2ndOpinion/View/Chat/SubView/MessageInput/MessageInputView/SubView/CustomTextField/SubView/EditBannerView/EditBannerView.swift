//
//  EditBannerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.01.2026.
//

import SwiftUI

struct EditBannerView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    
    var body: some View {
        if chatViewModel.isEditingNote {
            HStack(alignment: .center, spacing: 8) {
                Rectangle()
                    .fill(Color.blue43)
                    .frame(width: 2)
                    .cornerRadius(2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Edit")
                        .foregroundColor(Color.editNoteText)
                        .customFont(style: .bodyLMedium)
                        .foregroundColor(Color.blue43)
                    Text(chatViewModel.editNoteUser)
                        .foregroundColor(Color.editNote)
                        .customFont(style: .bodyLRegular)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Button(action: {
                    chatViewModel.editNoteUser = ""
                    chatViewModel.cancelEditing()
                }) {
                    Image(.cancelEditNote)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
            }
            .frame(maxHeight: 35)
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}

#Preview {
    EditBannerView()
}
