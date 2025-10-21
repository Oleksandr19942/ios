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
    @Binding var showCamera: Bool
    @Binding var showAttachMedicalRecord: Bool
    @Binding var showMedicalRecordsSheet: Bool
    
    var body: some View {
        if showOptions {
            HStack {
                VStack(spacing: 0) {
                    if showAttachMedicalRecord {
                        Button {
                            showOptions = false
                            showMedicalRecordsSheet = true
                        } label: {
                            UploadOptionButtonView(icon: "ic_add_medical_record", title: "attach_medical_record".localized)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                    }
                    
                    Button {
                        showOptions = false
                        showPhotoPicker = true
                    } label: {
                        UploadOptionButtonView(icon: "ic_add_photo", title: "attach_photos".localized)
                    }
                    
                    Divider()
                        .frame(height: 1)
                        .background(Color(.grey242))
                    
                    Button {
                        showOptions = false
                        showCamera = true
                    } label: {
                        UploadOptionButtonView(icon: "ic_camera", title: "take_photo".localized)
                    }
                    
                    Divider()
                        .frame(height: 1)
                        .background(Color(.grey242))
                    
                    Button {
                        showOptions = false
                        isDocumentPickerPresented = true
                    } label: {
                        UploadOptionButtonView(icon: "ic_add_documents", title: "attach_files".localized)
                    }
                }
                .frame(width: 250)
                .background(.white)
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.6), radius: 30, x: 0, y: 0)
                
                Spacer()
            }
            .padding(.leading, 10)
            .padding(.bottom, 60)
        }
    }
}

#Preview {
    FileUploadSelectionView(showOptions: .constant(true), isDocumentPickerPresented: .constant(true), showPhotoPicker: .constant(true), showCamera: .constant(true), showAttachMedicalRecord: .constant(true), showMedicalRecordsSheet: .constant(true))
}
