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
    
    private var displayAttachments: [customFilesType] {
        let rawAttachments = file.attachments?.compactMap { $0 } ?? []
        let attachmentsWithRemoteURL = rawAttachments.filter { attachment in
            let hasLink = !(attachment.link?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            let hasThumbnail = !(attachment.thumbnail?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            return hasLink || hasThumbnail
        }
        
        let source = attachmentsWithRemoteURL.isEmpty ? rawAttachments : attachmentsWithRemoteURL
        var seenPreviewKeys = Set<String>()
        
        return source.compactMap { attachment in
            let candidates = [
                attachment.thumbnail,
                attachment.link,
                attachment.fileId
            ]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            
            guard let key = candidates.first, !seenPreviewKeys.contains(key) else {
                return nil
            }
            seenPreviewKeys.insert(key)
            return attachment
        }
    }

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

            if !displayAttachments.isEmpty {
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
                    ForEach(displayAttachments.indices, id: \.self) { index in
                        let attachment = displayAttachments[index]
                        let previewUrl = attachment.thumbnail ?? attachment.link ?? attachment.fileId

                        if let fileUrl = previewUrl {
                            S3ImageView(fileUrl: fileUrl, isFullScreen: false)
                                .id(fileUrl)
                                .frame(width: 171, height: 171)
                                .cornerRadius(8)
                                .clipped()
                                .onTapGesture {
                                    selectedImageUrl = fileUrl
                                }
                        }
                    }
                }
                .padding(.vertical, 8)
            }
        }
    }
    
}
