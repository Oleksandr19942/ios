//
//  MedicalRecordAttachmentPickerModifier.swift
//  2ndOpinion
//

import SwiftUI

enum MedicalRecordAttachmentPicker: Identifiable {
    case photoLibrary
    case camera
    case documents

    var id: Self { self }
}

struct MedicalRecordAttachmentPickerModifier: ViewModifier {
    @Binding var activePicker: MedicalRecordAttachmentPicker?
    let attachmentService: AttachmentService

    func body(content: Content) -> some View {
        content
            .sheet(item: photoLibraryBinding) { _ in
                MultiImagePicker { images in
                    images.forEach { attachmentService.addImage($0) }
                    activePicker = nil
                }
            }
            .fullScreenCover(item: cameraBinding) { _ in
                ImagePicker(sourceType: .camera) { image in
                    attachmentService.addImage(image)
                    activePicker = nil
                }
                .ignoresSafeArea()
            }
            .sheet(item: documentsBinding) { _ in
                DocumentPicker { urls in
                    urls.forEach { attachmentService.addDocument(from: $0) }
                    activePicker = nil
                }
            }
    }

    private var photoLibraryBinding: Binding<MedicalRecordAttachmentPicker?> {
        pickerBinding(for: .photoLibrary)
    }

    private var cameraBinding: Binding<MedicalRecordAttachmentPicker?> {
        pickerBinding(for: .camera)
    }

    private var documentsBinding: Binding<MedicalRecordAttachmentPicker?> {
        pickerBinding(for: .documents)
    }

    private func pickerBinding(for kind: MedicalRecordAttachmentPicker) -> Binding<MedicalRecordAttachmentPicker?> {
        Binding(
            get: { activePicker == kind ? kind : nil },
            set: { newValue in
                if newValue == nil {
                    activePicker = nil
                } else if newValue == kind {
                    activePicker = kind
                }
            }
        )
    }
}

extension View {
    func medicalRecordAttachmentPickers(
        activePicker: Binding<MedicalRecordAttachmentPicker?>,
        attachmentService: AttachmentService
    ) -> some View {
        modifier(
            MedicalRecordAttachmentPickerModifier(
                activePicker: activePicker,
                attachmentService: attachmentService
            )
        )
    }
}
