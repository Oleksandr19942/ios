//
//  FileUploadSelectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.02.2025.
//

import SwiftUI

struct FileUploadSelectionView: View {
    @Binding var showOptions: Bool
    @Binding var isDocumentPickerPresented: Bool
    @Binding var showPhotoPicker: Bool

    var body: some View {
        if showOptions {
            HStack {
                VStack(spacing: 0) {
                    Button {
                        showOptions = false
                        isDocumentPickerPresented = true
                    } label: {
                        UploadOptionButtonView(icon: "ic_add_documents", title: "Upload a document")
                    }

                    Divider()
                        .background(Color(.grey242))

                    Button {
                        showOptions = false
                        showPhotoPicker = true
                    } label: {
                        UploadOptionButtonView(icon: "ic_add_photo", title: "Share a photo")
                    }
                }
                .frame(width: 250)
                .cornerRadius(10)
                .zIndex(1)

                Spacer()
            }
            .padding(.leading, 16)
            .padding(.bottom, 60)
        }
    }
}

#Preview {
    FileUploadSelectionView(showOptions: .constant(true), isDocumentPickerPresented: .constant(true), showPhotoPicker: .constant(true))
}
