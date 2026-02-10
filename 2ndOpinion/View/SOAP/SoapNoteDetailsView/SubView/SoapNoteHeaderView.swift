//
//  SoapNoteHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteHeaderView: View {
    let onBack: () -> Void
    let onPdf: () -> Void
    let isEditing: Bool
    let hasUnsavedChanges: Bool
    let onEdit: () -> Void
    let isSheetPresentation: Bool
    @Binding var isMenuVisible: Bool

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(.arrowLeft)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .rotationEffect(.degrees(isSheetPresentation ? -90 : 0))
            }
            Spacer()
            if isSheetPresentation {
                if !isEditing {
                    Button(action: onPdf) {
                        Image(.pdf)
                            .frame(width: 24, height: 24)
                    }
                }
            } else {
                if isEditing {
                    Button(action: onEdit) {
                        Text("Update".localized)
                            .customFont(style: .buttonL)
                            .foregroundStyle(hasUnsavedChanges ? Color.blue43 : Color.black.opacity(0.56))
                    }
                } else {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isMenuVisible.toggle()
                        }
                    }) {
                        Image(.addNewVisits)
                            .frame(width: 24, height: 24)
                            .frame(width: 36, height: 36)
                            .background(isMenuVisible ? Color(hex: "#F2F9FE") : Color.clear)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.top, 8)
        .padding(.horizontal)
    }
}

#Preview {
    SoapNoteHeaderView(
        onBack: {},
        onPdf: {},
        isEditing: false,
        hasUnsavedChanges: false,
        onEdit: {},
        isSheetPresentation: false,
        isMenuVisible: .constant(false)
    )
}
