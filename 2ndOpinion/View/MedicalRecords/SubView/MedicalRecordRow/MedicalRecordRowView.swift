//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordRowView: View {
    let file: FileDataModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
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
        if let path = file.path?.lowercased() {
            return path.hasSuffix(".pdf")
        }
        return false
    }
    
    var body: some View {
        HStack {
            if isPDF {
                Image(.icPdf)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
            } else {
                S3ImageView(fileUrl: file.avatar?.isEmpty == false ? file.avatar : file.path, isFullScreen: true)
                    .frame(width: 50, height: 50)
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
            if isImage {
                ImageViewFullScreen(fileUrl: file.path ?? "")
            } else if isPDF {
                DocumentViewFullScreen(mediaLoaderViewModel: MediaLoaderViewModel(fileUrl: file.path ?? ""))
            } else {
                Text("Unsupported file type")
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
