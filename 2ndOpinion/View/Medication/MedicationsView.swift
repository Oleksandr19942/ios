//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI
import PhotosUI

struct MedicationsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showNewMedication = false
    @State private var showMenu = false
    @State private var selectedMedication: MedicationInfoType? = nil
    
    var body: some View {
        VStack {
            headerView
            if medicationInfoViewModel.medicationInfoList.isEmpty {
                EmptyMedicationsPlaceholderView(
                    showMenu: $showMenu,
                    onScanTapped: {
                        medicationInfoViewModel.resetFields()
                        medicationInfoViewModel.showCamera = true
                    },
                    onEnterManuallyTapped: {
                        medicationInfoViewModel.resetFields()
                        showNewMedication = true
                    }
                )
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(medicationInfoViewModel.medicationInfoList.indices, id: \.self) { index in
                            let medication = medicationInfoViewModel.medicationInfoList[index]
                            MedicationCardView(medication: medication, index: index)
                                .onTapGesture {
                                    medicationInfoViewModel.updateFields(from: medication)
                                    selectedMedication = medication
                                    showNewMedication = true
                                }
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.top, 24)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation {
                            showMenu = false
                        }
                    }
                    .allowsHitTesting(showMenu)
            }
        )
        .navigationDestination(isPresented: $showNewMedication) {
            let editingIndex = selectedMedication.flatMap { selected in
                medicationInfoViewModel.medicationInfoList.firstIndex(where: { med in
                    med.name == selected.name &&
                    med.strength == selected.strength &&
                    med.unit == selected.unit &&
                    med.form == selected.form &&
                    med.frequency == selected.frequency
                })
            }
            
            NewMedicationView(editingIndex: editingIndex) { newMed in
            }
            .environmentObject(medicationInfoViewModel)
            .environmentObject(userViewModel)
        }
        .onChange(of: fileUploadViewModel.uploadedFileUrl, perform: handleUploadedFiles)
        .fullScreenCover(isPresented: $medicationInfoViewModel.showCamera, content: showCameraPicker)
        .onAppear(perform: fetchMedicationsIfNeeded)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header View
    private var headerView: some View {
        MedicationsHeaderView(
            title: "Medications",
            showDone: false,
            onBack: { dismiss() },
            onAdd: medicationInfoViewModel.medicationInfoList.isEmpty ? nil : {
                medicationInfoViewModel.resetFields()
                showNewMedication = true
            }
        )
    }

    // MARK: - Image Picker
    private func showCameraPicker() -> some View {
        ImagePicker(sourceType: .camera) { image in
            handlePickedImage(image)
        }
        .ignoresSafeArea()
    }

    // MARK: - Image Upload Handler
    private func handlePickedImage(_ image: UIImage) {
        guard let fileURL = saveImageToTemporaryDirectory(image: image),
              let userId = userViewModel.user?.id,
              let chatId = chatViewModel.chat?.id else {
            print("❌ Missing user/chat or failed to save image.")
            return
        }

        let fileName = UUID().uuidString + ".jpg"

        fileUploadViewModel.uploadFile(
            fileURL: fileURL,
            fileName: fileName,
            userId: userId,
            chatId: chatId
        )
    }

    private func saveImageToTemporaryDirectory(image: UIImage) -> URL? {
        let fileName = UUID().uuidString + ".jpg"
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(fileName)

        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("❌ Failed to write image to file: \(error)")
            return nil
        }
    }

    // MARK: - Fetch Medication
    private func handleUploadedFiles(_ urls: [URL]) {
        guard let uploadedUrl = urls.last else { return }
        Task {
            await medicationInfoViewModel.fetchMedicationInfo(from: uploadedUrl.absoluteString)
            showNewMedication = true
        }
    }

    // MARK: - Fetch Medications
    private func fetchMedicationsIfNeeded() {
        Task {
            if let userId = userViewModel.user?.id {
                await medicationInfoViewModel.fetchMedications(userId: userId)
            }
        }
    }
}
