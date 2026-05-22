//
//  MedicalRecordRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordRowView: View {
    let file: MedicalRecord
    var customBackground: Color? = nil
    var customHeight: CGFloat? = 66
    var useSheet: Bool = false
    var allowsNavigation: Bool = true
    var showCard: Bool = true
    @Binding var openMedecalRecordsView: Bool
    var onDelete: (() -> Void)? = nil
    var onExploreAIComplete: (() -> Void)? = nil
    @State private var showFullScreen = false
    @State private var showSheet = false
    
    private var attachmentImageUrl: String? {
        if let attachments = file.attachments?.compactMap({ $0 }) {
            for attachment in attachments {
                if let avatar = attachment.avatar, !avatar.isEmpty {
                    return avatar
                }
            }
            for attachment in attachments {
                if let link = attachment.link, isImageUrl(link) {
                    return link
                }
            }
            for attachment in attachments {
                if let fileId = attachment.fileId, isImageUrl(fileId) {
                    return fileId
                }
            }
        }
        return nil
    }
    
    private func isImageUrl(_ url: String) -> Bool {
        FileTypeResolver.isImageURL(url)
    }
    
    var body: some View {
        Group {
            if !allowsNavigation {
                rowContent()
            } else if useSheet {
                rowContent()
                    .onTapGesture {
                        showSheet = true
                    }
                    .sheet(isPresented: $showSheet) {
                        MedicalRecordDetailView(file: file, openMedecalRecordsView: .constant(false), isPresentedAsSheet: true)
                    }
            } else {
                NavigationLink(destination: MedicalRecordDetailView(file: file, openMedecalRecordsView: $openMedecalRecordsView, onExploreAIComplete: onExploreAIComplete)) {
                    rowContent()
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    @ViewBuilder
    private func rowContent() -> some View {
        ZStack(alignment: .topTrailing) {
            HStack(alignment: .center, spacing: 0) {
                ZStack {
                    if let imageUrl = attachmentImageUrl {
                        S3ImageView(fileUrl: imageUrl, isFullScreen: false)
                            .frame(width: 36, height: 36)
                            .cornerRadius(12)
                            .clipped()
                            .zIndex(1)
                    } else {
                        Image(.icEsMd)
                            .resizable()
                            .cornerRadius(12)
                            .frame(width: 36, height: 36)
                            .zIndex(1)
                    }
                }

                MedicalRecordInfoView(file: file)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal)
            .padding(.vertical, showCard ? 13 : 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: showCard ? customHeight : nil)
            .background(showCard ? (customBackground ?? Color.white) : Color.clear)
            .cornerRadius(showCard ? 24 : 0)
            .overlay {
                if showCard {
                    RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                        .inset(by: 0.5)
                        .stroke(.black.opacity(0.04), lineWidth: 1)
                }
            }

            if let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(.deleteFiles)
                        .resizable()
                        .frame(width: 24, height: 24)
                }
                .offset(x: -8, y: 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
