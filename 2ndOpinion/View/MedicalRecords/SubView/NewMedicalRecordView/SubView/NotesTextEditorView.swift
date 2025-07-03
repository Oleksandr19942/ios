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
    
    @State private var didRequestFocus = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $notesText)
                .frame(height: 96)
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.grey224, lineWidth: 1)
                        .background(Color.white.cornerRadius(12))
                )
                .customFont(style: TypographyStyle.bodyLRegular)
                .foregroundColor(notesText == placeholder ? .gray : .black)
                .focused($isFocused)
                .disabled(showOptions)
                .onAppear {
                    if notesText.isEmpty {
                        notesText = placeholder
                    }
                }
                .onChange(of: isFocused) { focused in
                    if focused {
                        showOptions = false
                        if notesText == placeholder {
                            notesText = ""
                        }
                    } else {
                        if notesText.isEmpty {
                            notesText = placeholder
                        }
                    }
                }
            
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    if showOptions {
                        withAnimation {
                            showOptions = false
                        }
                        isFocused = false
                    } else {
                        isFocused = true
                    }
                }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}
