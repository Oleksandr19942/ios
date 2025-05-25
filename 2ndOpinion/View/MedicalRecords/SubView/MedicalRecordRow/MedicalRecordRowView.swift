//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordRowView: View {
    @Environment(\.imageCacheManager) private var cacheManager
    let file: FileDataModel
    @Binding var isMenuVisible: FileDataModel?
    let onMenuToggle: (CGPoint) -> Void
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
                    .frame(width: 50, height: 50)
                    .cornerRadius(12)
            } else if isImage, let pathImage = file.path.flatMap({ cacheManager.getImage(for: $0) }) {
                Image(uiImage: pathImage)
                    .resizable()
                    .frame(width: 50, height: 50)
                    .cornerRadius(12)
            } else {
                Image(.icPdf)
                    .resizable()
                    .frame(width: 50, height: 50)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name ?? "")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .lineLimit(1)
                    .truncationMode(.tail)
                
                Text("Shared on \(formattedDate(file.createdAt))")
                    .foregroundColor(Color(hex: "#999999"))
                    .customFont(style: TypographyStyle.bodyMRegular)
            }
            Spacer()
            
            Button(action: {
                if let selectedFile = isMenuVisible, selectedFile.id == file.id {
                    withAnimation {
                        isMenuVisible = nil
                    }
                } else {
                    let position = CGPoint(x: buttonFrame.midX - 75, y: buttonFrame.maxY - 15)
                    onMenuToggle(position)
                }
            }) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            .overlay(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            buttonFrame = geometry.frame(in: .global)
                        }
                        .onChange(of: geometry.frame(in: .global)) { newFrame in
                            buttonFrame = newFrame
                        }
                }
            )
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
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
    
    private func formattedDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}
