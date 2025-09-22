//
//  MedicalRecordInfoView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.06.2025.
//

import SwiftUI

struct MedicalRecordInfoView: View {
    let file: MedicalRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(file.title ?? "")
                .customFont(style: TypographyStyle.bodyLRegular)
                .foregroundColor(Color.black)
                .lineLimit(1)
                .truncationMode(.tail)
            
            HStack(spacing: 4) {
                Text("\(DateFormatterHelper.formattedDateDayNumber(file.createdAt?.foundationDate))")
                    .foregroundColor(Color(hex: "#999999"))
                    .customFont(style: TypographyStyle.bodyMRegular)
                
                Text("•")
                    .foregroundColor(Color(hex: "#999999"))
                
                Image(.attachFiles)
                    .resizable()
                    .frame(width: 16, height: 16)
                
                Text("\(Set(file.attachments?.compactMap { $0?.link ?? $0?.fileId } ?? []).count)")
                    .foregroundColor(Color(hex: "#999999"))
                    .customFont(style: TypographyStyle.bodyMRegular)
                
                Spacer()
                
                if let notes = file.notes, !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Image(.icFilesMedicals)
                        .resizable()
                        .frame(width: 16, height: 16)
                }
            }
        }
        .padding(.leading, 8)
    }
}
