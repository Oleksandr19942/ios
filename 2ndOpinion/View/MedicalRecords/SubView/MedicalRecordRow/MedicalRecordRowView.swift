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
    let file: FileDataModel
    @State private var buttonFrame: CGRect = .zero
    @State private var showFullScreen: Bool = false
    
    private var isImage: Bool {
        guard let path = file.path else { return false }
        let lowercasedPath = path.lowercased()
        return lowercasedPath.hasSuffix(".jpg") || lowercasedPath.hasSuffix(".jpeg") || lowercasedPath.hasSuffix(".png")
    }
    
    private var isPDF: Bool {
        guard let path = file.path else { return false }
        return path.lowercased().hasSuffix(".pdf")
    }
    
    var body: some View {
        HStack {
            if let avatar = file.avatar.flatMap({ cacheManager.getImage(for: $0) }) {
                Image(uiImage: avatar)
                    .resizable()
                    .frame(width: 48, height: 48)
                    .cornerRadius(8)
            } else if isImage, let pathImage = file.path.flatMap({ cacheManager.getImage(for: $0) }) {
                Image(uiImage: pathImage)
                    .resizable()
                    .frame(width: 48, height: 48)
                    .cornerRadius(8)
            } else {
                Image(.icPdf)
                    .resizable()
                    .frame(width: 48, height: 48)
                    .cornerRadius(8)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(file.name ?? "")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .lineLimit(1)
                    .truncationMode(.tail)
                
                HStack(spacing: 4) {
                    Text("\(DateFormatterHelper.formattedDateDayNumber(file.createdAt))")
                        .foregroundColor(Color(hex: "#999999"))
                        .customFont(style: TypographyStyle.bodyMRegular)
                    
                    Text("•")
                        .foregroundColor(Color(hex: "#999999"))
                    
                    Image(.attachFiles)
                        .resizable()
                        .frame(width: 16, height: 16)
                    
                    Text("1")
                        .foregroundColor(Color(hex: "#999999"))
                        .customFont(style: TypographyStyle.bodyMRegular)
                    
                    Spacer()
                    
                    Image(.icFilesMedicals)
                        .resizable()
                        .frame(width: 16, height: 16)
                }
            }
            Spacer()
        }
        .frame(height: 74)
        .contentShape(Rectangle())
        .padding(.horizontal)
        .onTapGesture {
            showFullScreen = true
        }
        .sheet(isPresented: $showFullScreen) {
            if isPDF {
                DocumentViewFullScreen(mediaLoaderViewModel: MediaLoaderViewModel(fileUrl: file.path ?? ""))
            } else {
                ImageViewFullScreen(
                    fileUrl: file.path,
                    cachedImage: cacheManager.getImage(for: file.path ?? "")
                )
            }
        }
        .task(id: file.id) {
            do {
                if isPDF {
                    if let avatar = try await file.loadAvatarImage(cacheManager: cacheManager) {
//                        print("Завантажено лише avatar для PDF: \(file.id)")
                    }
                } else if isImage {
                    async let avatar = file.loadAvatarImage(cacheManager: cacheManager)
                    async let path = file.loadPathImage(cacheManager: cacheManager)
                    async let thumbnail = file.loadThumbnailImage(cacheManager: cacheManager)
                    _ = try await (avatar, path, thumbnail)
                } else {
                    print("Path не є ні PDF, ні зображенням для \(file.id)")
                }
            } catch {
                print("Помилка завантаження зображень: \(error.localizedDescription)")
            }
        }
    }
}
