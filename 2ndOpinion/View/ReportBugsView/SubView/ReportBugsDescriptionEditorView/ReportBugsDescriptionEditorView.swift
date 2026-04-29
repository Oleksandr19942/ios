//
//  ReportBugsDescriptionEditorView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.04.2026.
//

import SwiftUI

struct ReportBugsDescriptionEditorView: View {
    @Binding var descriptionText: String
    let characterCountText: String
    let updateDescription: (String) -> Void
    let isDescriptionFocused: FocusState<Bool>.Binding

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.7))

            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.9), lineWidth: 1)

            TextEditor(text: Binding(
                get: { descriptionText },
                set: { updateDescription($0) }
            ))
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .font(.system(size: 16, weight: .regular))
            .foregroundStyle(.black)
            .focused(isDescriptionFocused)
            .padding(.horizontal, 15)
            .padding(.top, 12)

            if descriptionText.isEmpty {
                Text("Describe the issue you encountered...".localized)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.black.opacity(0.32))
                    .padding(.leading, 18)
                    .padding(.top, 18)
                    .allowsHitTesting(false)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text(characterCountText)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color.black.opacity(0.48))
                        .padding(.trailing, 16)
                        .padding(.bottom, 12)
                }
            }
            .allowsHitTesting(false)
        }
        .frame(height: 164)
    }
}
