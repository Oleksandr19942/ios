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
    let onDelete: () -> Void
    let isEditing: Bool
    let hasUnsavedChanges: Bool
    let isUpdatingSummary: Bool
    let onEdit: () -> Void
    let isSheetPresentation: Bool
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
//                if !isEditing {
//                    UniversalCircleButton(action: onPdf) {
//                        Image(.pdf)
//                            .frame(width: 24, height: 24)
//                    }
//                }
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
//                    Menu {
//                        Button {
//                            onEdit()
//                        } label: {
//                            Label("Edit".localized, image: "contextMenuEdit")
//                        }
//
//                        Button {
//                            onPdf()
//                        } label: {
//                            Label("Share".localized, image: "contextMenuShare")
//                        }
//
//                        Button(role: .destructive) {
//                            onDelete()
//                        } label: {
//                            Label("Delete".localized, image: "contextMenuDelete")
//                        }
//                    } label: {
//                        UniversalCircleButton(action: {}) {
//                            Image(.addNewVisits)
//                                .frame(width: 24, height: 24)
//                        }
//                    }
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
        onDelete: {},
        isEditing: false,
        hasUnsavedChanges: false,
        isUpdatingSummary: false,
        onEdit: {},
        isSheetPresentation: false,
        title: nil,
        subtitle: nil
    )
}
