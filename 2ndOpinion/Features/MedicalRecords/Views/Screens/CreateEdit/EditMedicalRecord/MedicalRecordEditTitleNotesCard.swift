//
//  MedicalRecordEditTitleNotesCard.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.05.2026.
//

import SwiftUI

struct MedicalRecordEditTitleNotesCard: View {
    @Binding var title: String
    @Binding var notes: String
    @FocusState.Binding var isTitleFocused: Bool
    @FocusState.Binding var isNotesFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                TextField("record_title_example".localized, text: $title)
                    .font(.system(size: 16))
                    .focused($isTitleFocused)
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .submitLabel(.done)

                if !title.isEmpty {
                    Button {
                        title = ""
                    } label: {
                        Image(.deleteNameProfile)
                            .font(.system(size: 20))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Rectangle()
                .fill(Color.black.opacity(0.08))
                .frame(height: 1)
                .padding(.horizontal, 16)

            notesField
        }
        .background(Constants.SurfaceSurfacePrimary)
        .cornerRadius(Constants.RadiusRadius24)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }

    private var notesField: some View {
        ZStack(alignment: .topLeading) {
            TextField(
                "",
                text: $notes,
                axis: .vertical
            )
            .font(.system(size: 16))
            .lineLimit(1...8)
            .focused($isNotesFocused)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if notes.isEmpty {
                Text("edit.notes.placeholder".localized)
                    .font(.system(size: 16))
                    .foregroundColor(Constants.ForegroundForegroundTertiary)
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .allowsHitTesting(false)
            }
        }
    }
}

#Preview {
    struct PreviewHost: View {
        @FocusState private var titleFocus: Bool
        @FocusState private var notesFocus: Bool
        @State private var title = "Title"
        @State private var notes = ""

        var body: some View {
            MedicalRecordEditTitleNotesCard(
                title: $title,
                notes: $notes,
                isTitleFocused: $titleFocus,
                isNotesFocused: $notesFocus
            )
            .padding()
        }
    }
    return PreviewHost()
}
