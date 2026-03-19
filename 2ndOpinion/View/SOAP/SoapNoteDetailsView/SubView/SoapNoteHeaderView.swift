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
    let isUpdatingSummary: Bool
    let onEdit: () -> Void
    let onMenuTap: () -> Void
    let isSheetPresentation: Bool
    @Binding var isMenuVisible: Bool
    var title: String?
    var subtitle: String?

    var body: some View {
        HStack {
            UniversalCircleButton(action: onBack) {
                Image(.arrowLeft)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .rotationEffect(.degrees(isSheetPresentation ? -90 : 0))
            }
            Spacer()
            if isSheetPresentation {
                if !isEditing {
                    UniversalCircleButton(action: onPdf) {
                        Image(.pdf)
                            .frame(width: 24, height: 24)
                    }
                }
            } else {
                if isEditing {
                    if !isUpdatingSummary {
                        UniversalWidthCircleButton(action: onEdit) {
                            Text("Done".localized)
                                .customFont(style: .buttonL)
                                .foregroundStyle(hasUnsavedChanges ? Color.blue43 : Color.black.opacity(0.56))
                        }
                        .disabled(!hasUnsavedChanges)
                    }
                } else {
                    UniversalCircleButton(action: onMenuTap) {
                        Image(.addNewVisits)
                            .frame(width: 24, height: 24)
                            .frame(width: 36, height: 36)
                            .background(isMenuVisible ? Color(hex: "#F2F9FE") : Color.clear)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .overlay {
            if let title = title {
                VStack(spacing: 2) {
                    Text(title)
                        .customFont(style: .bodyLSemiCustom)
                    if let subtitle = subtitle {
                        Text(subtitle.isEmpty ? "-" : subtitle)
                            .customFont(style: .bodySRegular)
                            .foregroundStyle(Color.black.opacity(0.56))
                            .lineLimit(1)
                            .frame(maxWidth: 100)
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
        isUpdatingSummary: false,
        onEdit: {},
        onMenuTap: {},
        isSheetPresentation: false,
        isMenuVisible: .constant(false),
        title: nil,
        subtitle: nil
    )
}
