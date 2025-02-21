//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordRowView: View {
    let file: DataFromFile
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @Binding var isMenuVisible: DataFromFile?
    let onMenuToggle: (CGPoint) -> Void
    @State private var buttonFrame: CGRect = .zero
    
    var body: some View {
        HStack {
            AsyncImage(url: URL(string: file.path)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 40, height: 40)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 40, height: 40)
                        .cornerRadius(8)
                        .clipped()
                case .failure:
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .cornerRadius(8)
                        .foregroundColor(.gray)
                @unknown default:
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .cornerRadius(8)
                        .foregroundColor(.gray)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(file.modelName)
                    .font(.body)
                    .foregroundColor(.black)
                
                Text(" \(formattedDate(file.createdAt))")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                if let selectedFile = isMenuVisible, selectedFile.id == file.id {
                    withAnimation {
                        isMenuVisible = nil
                    }
                } else {
                    let position = CGPoint(x: buttonFrame.minX - 50, y: buttonFrame.maxY - 20)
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
            print("Tapped on row for \(file.name ?? "Unnamed File")")
        }
    }
    
    private func formattedDate(_ date: Temporal.DateTime?) -> String {
        guard let date = date?.foundationDate else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}
