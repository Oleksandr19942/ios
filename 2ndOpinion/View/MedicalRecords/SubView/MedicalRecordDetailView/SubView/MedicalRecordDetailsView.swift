//
//  MedicalRecordDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.06.2025.
//

import SwiftUI

struct MedicalRecordDetailsView: View {
    let file: MedicalRecord
    @Binding var selectedImageUrl: String?
    var isPresentedAsSheet: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(file.title ?? "No title".localized)
                .customFont(style: .h3Semi)
                .padding(.top, isPresentedAsSheet ? 24 : 0)

            if let createdAt = file.createdAt?.foundationDate {
                HStack(spacing: 8) {
                    Text("Data of record".localized)
                        .customFont(style: .bodyLRegular)
                        .foregroundColor(.gray)
                    Text(DateFormatterHelper.formattedDateLong(createdAt))
                        .customFont(style: .bodyLRegular)
                }
            }

            if let specialty = file.specialty, !specialty.isEmpty {
                HStack(spacing: 8) {
                    Text("Specialty".localized)
                        .customFont(style: .bodyLRegular)
                        .foregroundColor(.gray)
                    Text(specialty)
                        .customFont(style: .bodyLRegular)
                }
            }

            if let reason = file.reason, !reason.isEmpty {
                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                Text("Reason".localized)
                    .customFont(style: .bodyLMedium)
                Text(reason)
                    .customFont(style: .bodyLRegular)
            }

            if let notes = file.notes, !notes.isEmpty {
                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                Text("Notes".localized)
                    .customFont(style: .bodyLMedium)
                Text(notes)
                    .customFont(style: .bodyLRegular)
            }

            if let attachments = file.attachments?.compactMap({ $0 }), !attachments.isEmpty {
                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                Text("Attachments".localized)
                    .customFont(style: .bodyLMedium)

                let columns = [
                    GridItem(.fixed(171), spacing: 16),
                    GridItem(.fixed(171), spacing: 16)
                ]

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(attachments.indices, id: \.self) { index in
                        let attachment = attachments[index]
                            // attachment.link after update pdf bugs
                        let previewUrl = attachment.thumbnail ?? (isImageUrl(attachment.fileId ?? "") ? attachment.fileId : nil)

                        if let imageUrl = previewUrl {
                            S3ImageView(fileUrl: imageUrl, isFullScreen: false)
                                .frame(width: 171, height: 171)
                                .cornerRadius(8)
                                .clipped()
                                .onTapGesture {
                                    selectedImageUrl = imageUrl
                                }
                        }
                    }
                }
                .padding(.vertical, 8)
            }
        }
    }
    
    func isImageUrl(_ url: String) -> Bool {
        let lower = url.lowercased()
        return lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg") || lower.hasSuffix(".png")
    }
}

