//
//  SoapNoteHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteHeaderView: View {
    let onBack: () -> Void
    let onPdf:() -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .frame(width: 24, height: 24)
                    .foregroundColor(Color(.blue43))
            }
            Spacer()
            Button(action: onPdf) {
                Image(.pdf)
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.top, 8)
        .padding(.horizontal)
    }
}

#Preview {
    SoapNoteHeaderView(onBack: {}, onPdf: {})
}
