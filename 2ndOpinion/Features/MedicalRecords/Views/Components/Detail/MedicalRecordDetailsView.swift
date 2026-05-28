//
//  MedicalRecordDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.06.2025.
//

import Amplify
import SwiftUI

struct MedicalRecordDetailsView: View {
    let file: MedicalRecord
    var isPresentedAsSheet: Bool = false

    @State private var isViewingFiles = false

    private var hasReason: Bool {
        !(file.reason?.isEmpty ?? true)
    }

    private var hasDate: Bool {
        file.createdAt != nil
    }

    private var hasNotes: Bool {
        let notes = file.notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        return !(notes?.isEmpty ?? true)
    }

    private var attachments: [customFilesType] {
        file.attachments?.compactMap { $0 } ?? []
    }

    private var rowAttachmentTitle: String {
        guard let firstAttachment = attachments.first else {
            return file.title ?? "No title".localized
        }
        if let name = firstAttachment.name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            return name
        }
        if let link = firstAttachment.link,
           let fileName = URL(string: link)?.lastPathComponent,
           !fileName.isEmpty {
            return fileName
        }
        return file.title ?? "No title".localized
    }


    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(file.title ?? "No title".localized)
                .font(.system(size: 32, weight: .bold))
                .lineLimit(2)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isPresentedAsSheet ? 24 : 0)

            if hasReason || hasDate {
                infoCard
            }

            if hasNotes {
                notesCard
            }

            Button {
                guard !attachments.isEmpty else { return }
                isViewingFiles = true
            } label: {
                MedicalRecordRowView(
                    file: file,
                    displayTitle: rowAttachmentTitle,
                    allowsNavigation: false,
                    openMedecalRecordsView: .constant(false)
                )
            }
            .buttonStyle(.plain)

            NavigationLink(
                destination: ImageViewFullScreen(attachments: attachments),
                isActive: $isViewingFiles,
                label: { EmptyView() }
            )
            .hidden()
        }
    }

    private var infoCard: some View {
        VStack(spacing: 0) {
            if let reason = file.reason, !reason.isEmpty {
                infoRow(icon: .iconReason, label: "Reason".localized, value: reason)
            }

            if hasReason && hasDate {
                rowDivider
            }

            if let createdAt = file.createdAt?.foundationDate {
                infoRow(
                    icon: .iconCalendar,
                    label: "Date of record".localized,
                    value: DateFormatterHelper.formattedDateDayMonthYear(createdAt)
                )
            }
        }
        .background(Constants.SurfaceSurfacePrimary)
        .cornerRadius(Constants.RadiusRadius24)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }

    private var notesCard: some View {
        let notesText = file.notes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return VStack(alignment: .leading, spacing: 2) {
            Text("Notes".localized)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Constants.ForegroundForegroundSecondary)

            Text(notesText)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Constants.SurfaceSurfacePrimary)
        .cornerRadius(Constants.RadiusRadius24)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }

    private func infoRow(icon: ImageResource, label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(icon)
                .resizable()
                .frame(width: 20, height: 20)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
                Text(value)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, minHeight: 24, maxHeight: 24, alignment: .topLeading)
            }
            .padding(.horizontal, 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Color.black.opacity(0.08))
            .frame(height: 1)
            .padding(.leading, 48)
            .padding(.trailing, 16)
    }

}

#Preview("Default") {
    NavigationView {
        ScrollView {
            MedicalRecordDetailsView(file: previewMedicalRecord)
                .padding()
        }
    }
}

private var previewMedicalRecord: MedicalRecord {
    let attachments = [
        customFilesType(
            link: "https://example.com/image1.jpg",
            thumbnail: "https://example.com/image1-thumb.jpg"
        ),
        customFilesType(link: "https://example.com/file2.pdf")
    ]

    return MedicalRecord(
        title: "Sample Medical Record",
        reason: "Routine check-up. Patient reports mild headache.",
        specialty: "Cardiology",
        notes: "Follow up in two weeks. Monitor blood pressure.",
        attachments: attachments,
        createdAt: Temporal.DateTime(Date())
    )
}
