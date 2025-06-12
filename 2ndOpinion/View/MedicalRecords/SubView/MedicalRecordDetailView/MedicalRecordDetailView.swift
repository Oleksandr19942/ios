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

                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                if let reason = file.reason, !reason.isEmpty {
                    Text("Reason")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    Text(reason)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
                
                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                if let notes = file.notes, !notes.isEmpty {
                    Text("Notes")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    Text(notes)
                        .customFont(style: TypographyStyle.bodyLRegular)
                }
                
                Rectangle()
                    .fill(Color(.grey242))
                    .frame(height: 1)

                if let attachments = file.attachments?.compactMap({ $0 }), !attachments.isEmpty {
                    Text("Attachments")
                        .customFont(style: TypographyStyle.bodyLMedium)
                    
                    ForEach(attachments.indices, id: \.self) { index in
                        Text(attachments[index].link ?? "No link")
                            .foregroundColor(.blue)
                            .underline()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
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

