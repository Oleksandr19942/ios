//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var openMedecalRecordsView: Bool
    
    var body: some View {
        VStack {
            HStack {
                BackButtonView(dismiss: { openMedecalRecordsView = false })
                
                Spacer()
                
                Text("Medical Records")
                    .font(.headline)
                    .foregroundColor(.black)
                
                Spacer()
                
                Button(action: {
                    print("Додати медичний запис")
                }) {
                    Text("Add")
                        .foregroundColor(Color(hex: "#2B99D2"))
                        .padding(.trailing)
                }
            }
            
            List(fileUploadViewModel.uploadedFileUrl, id: \.self) { url in
                HStack {
                    Image(systemName: getFileIcon(for: url))
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.blue)
                        .padding(.trailing, 8)
                    
                    VStack(alignment: .leading) {
                        Text(url.lastPathComponent)
                            .font(.subheadline)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        print("More options for \(url.lastPathComponent)")
                    }) {
                        Image(systemName: "ellipsis")
                            .foregroundColor(.black)
                            .padding(8)
                    }
                }
            }
            
            Spacer()
        }
        .background(Color(.grey242))
    }
    
    private func getFileIcon(for url: URL) -> String {
        if url.pathExtension.lowercased() == "pdf" {
            return "doc.text.fill"
        } else if ["png", "jpg", "jpeg"].contains(url.pathExtension.lowercased()) {
            return "photo"
        } else {
            return "doc.fill"
        }
    }
}

