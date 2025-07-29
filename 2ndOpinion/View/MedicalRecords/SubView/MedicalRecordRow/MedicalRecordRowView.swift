//
//  MedicalRecordRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordRowView: View {
    @Environment(\.imageCacheManager) private var cacheManager
    let file: MedicalRecord
    var customBackground: Color? = nil
    var showBorder: Bool = true
    var customHeight: CGFloat? = 74
    var useSheet: Bool = false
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
        let lower = url.lowercased()
        return lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg") || lower.hasSuffix(".png")
    }
    
    var body: some View {
        Group {
            if useSheet {
                rowContent()
                    .onTapGesture {
                        showSheet = true
                    }
                    .sheet(isPresented: $showSheet) {
                        MedicalRecordDetailView(file: file, openMedecalRecordsView: .constant(false))
                            .presentationDragIndicator(.visible)
                    }
            } else {
                NavigationLink(destination: MedicalRecordDetailView(file: file, openMedecalRecordsView: $openMedecalRecordsView, onExploreAIComplete: onExploreAIComplete)) {
                    rowContent()
                }
            }
        }
    }
    
    @ViewBuilder
    private func rowContent() -> some View {
        ZStack(alignment: .topTrailing) {
            HStack {
                ZStack {
                    if let attachments = file.attachments?.compactMap({ $0 }), attachments.count > 1 {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            .frame(width: 48, height: 48)
                            .rotationEffect(.degrees(25))
                            .zIndex(0)
                    }
                    
                    if let imageUrl = attachmentImageUrl {
                        S3ImageView(fileUrl: imageUrl, isFullScreen: false)
                            .frame(width: 48, height: 48)
                            .cornerRadius(8)
                            .clipped()
                            .zIndex(1)
                    } else {
                        Image(.icDocw)
                            .resizable()
                            .frame(width: 48, height: 48)
                            .zIndex(1)
                    }
                }
                
                MedicalRecordInfoView(file: file)
            }
            .padding(.horizontal)
            .padding(.vertical, 13)
            .frame(height: customHeight)
            .background(customBackground ?? Color.white)
            .cornerRadius(12)
            .overlay(
                Group {
                    if showBorder {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    }
                }
            )
            
            if let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(.deleteFiles)
                        .resizable()
                        .frame(width: 24, height: 24)
                }
                .offset(x: -8, y: 4)
            }
        }
    }
}
