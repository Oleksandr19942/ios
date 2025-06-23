//
//  NotesTextEditorView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.06.2025.
//


import SwiftUI

struct NotesTextEditorView: View {
    @Binding var notesText: String
    @FocusState.Binding var isFocused: Bool
    @Binding var showOptions: Bool

    private let placeholder = "e.g., Mentioned possible food sensitivity"

    var body: some View {
        TextEditor(text: $notesText)
            .frame(height: 96)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.grey224, lineWidth: 1)
                    .background(Color.white.cornerRadius(12))
            )
            .customFont(style: TypographyStyle.bodyMRegular)
            .foregroundColor(notesText == placeholder ? .gray : .black)
            .focused($isFocused)
            .onAppear {
                if notesText.isEmpty {
                    notesText = placeholder
                }
            }
            .onChange(of: isFocused) { focused in
                showOptions = false
                if focused && notesText == placeholder {
                    notesText = ""
                } else if !focused && notesText.isEmpty {
                    notesText = placeholder
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
    }
}

