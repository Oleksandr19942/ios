//
//  MedicalRecordDetailView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.06.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    let file: MedicalRecord
    
    @State private var selectedImageUrl: String?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(file.title ?? "No title")
                    .customFont(style: TypographyStyle.h3Semi)
                
                if let createdAt = file.createdAt?.foundationDate {
                    HStack(spacing: 8) {
                        Text("Data of record")
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .foregroundColor(.gray)
                        Text(DateFormatterHelper.formattedDateLong(createdAt))
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
                
                if let specialty = file.specialty, !specialty.isEmpty {
                    HStack(spacing: 8) {
                        Text("Specialty")
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .foregroundColor(.gray)
                        Text(specialty)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
                
                if let reason = file.reason, !reason.isEmpty {
                    Rectangle()
                        .fill(Color(.grey242))
                        .frame(height: 1)
                    
                    Text("Reason")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    Text(reason)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
                
                if let notes = file.notes, !notes.isEmpty {
                    Rectangle()
                        .fill(Color(.grey242))
                        .frame(height: 1)
                    
                    Text("Notes")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    Text(notes)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
                
                if let attachments = file.attachments?.compactMap({ $0 }), !attachments.isEmpty {
                    Rectangle()
                        .fill(Color(.grey242))
                        .frame(height: 1)
                    
                    Text("Attachments")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    
                    let columns = [
                        GridItem(.fixed(171), spacing: 16),
                        GridItem(.fixed(171), spacing: 16)
                    ]
                    
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(attachments.indices, id: \.self) { index in
                            let attachment = attachments[index]
                            let previewUrl = attachment.thumbnail ?? (isImageUrl(attachment.link ?? "") ? attachment.link : nil)
                            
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
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .fullScreenCover(item: $selectedImageUrl) { url in
                ImageViewFullScreen(fileUrl: url)
            }
        }
        .navigationTitle("Record Details")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundColor(.blue43)
                }
            }
        }
    }
    
    func isImageUrl(_ url: String) -> Bool {
        let lower = url.lowercased()
        return lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg") || lower.hasSuffix(".png")
    }
}

#Preview {
    MedicalRecordDetailView(file: mockMedicalRecord)
}

private var mockMedicalRecord: MedicalRecord {
    let attachments = [
        customFilesType(link: "https://example.com/file1.pdf"),
        customFilesType(link: "https://example.com/image1.jpg")
    ]
    
    return MedicalRecord(
        title: "Sample Medical Record",
        reason: "Routine check-upPatient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.",
        specialty: "Patient reports",
        notes: "Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.",
        attachments: attachments,
        createdAt: Temporal.DateTime(Date())
    )
}

