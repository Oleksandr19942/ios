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
    let sortBy: SortOption?
    @State private var buttonFrame: CGRect = .zero
    @State private var showFullScreen: Bool = false
    
    private var isImage: Bool {
        guard let path = file.attachments?.first??.link else { return false }
        let lowercasedPath = path.lowercased()
        return lowercasedPath.hasSuffix(".jpg") || lowercasedPath.hasSuffix(".jpeg") || lowercasedPath.hasSuffix(".png")
    }
    
    private var isPDF: Bool {
        guard let path = file.attachments?.first??.link else { return false }
        return path.lowercased().hasSuffix(".pdf")
    }
    
    var body: some View {
        NavigationLink(destination: MedicalRecordDetailView(file: file)) {
            HStack {
                if let sortBy = sortBy {
                    SortLabelView(file: file, sortBy: sortBy)
                }
                
                HStack {
                    //                if let avatarUrl = file.attachments?.first??.avatar, let avatarImage = cacheManager.getImage(for: avatarUrl) {
                    //                    Image(uiImage: avatarImage)
                    //                        .resizable()
                    //                        .frame(width: 48, height: 48)
                    //                        .cornerRadius(8)
                    //                } else {
                    ZStack {
                        if let attachments = file.attachments?.compactMap({ $0 }), attachments.count > 1 {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                                .frame(width: 48, height: 48)
                                .rotationEffect(.degrees(25))
                                .zIndex(0)
                        }
                        
                        Image(.icPdf)
                            .resizable()
                            .frame(width: 48, height: 48)
                            .cornerRadius(8)
                            .zIndex(1)
                    }
                    //                }
                    
                    MedicalRecordInfoView(file: file)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
            }
            .frame(height: 74)
            .contentShape(Rectangle())
            .padding(.horizontal)
        }
    }
}
