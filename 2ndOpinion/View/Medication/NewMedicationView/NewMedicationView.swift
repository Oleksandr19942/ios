//
//  NewMedicationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct NewMedicationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    var onSave: (MedicationInfoType) -> Void
    var editingIndex: Int? = nil
    @State private var showUploadMenu = false
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack {
                MedicationsHeaderView(title: "New Medication", showDone: true, onBack: {
                    dismiss()
                }, onDone: {
                    Task {
                        guard let user = userViewModel.user else { return }
                        await medicationInfoViewModel.saveMedication(for: user.id, editingIndex: editingIndex)
                        dismiss()
                    }
                },isFormValid: medicationInfoViewModel.isFormValid)
                
                ZStack() {
                    if let url = medicationInfoViewModel.imageURL {
                        S3ImageView(fileUrl: url, isFullScreen: false)
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                    } else {
                        ImageTextButtonRow(text: "Scan packaging", imageName: "scan") {
                            withAnimation {
                                showUploadMenu.toggle()
                            }
                        }
                    }
                }
                .padding(.top)
                
                VStack(spacing: 0) {
                    textFieldRow(title: "Name", text: $medicationInfoViewModel.name)
                    divider
                    
                    textFieldRow(title: "Strength", text: $medicationInfoViewModel.strength, keyboardType: .decimalPad)
                    divider
                }
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 16)
                
                VStack(spacing: 0) {
                    navigationLinkRow(title: "Medication unit", selection: $medicationInfoViewModel.unit, options: ["mg", "g", "mcg (µg)", "ng", "kg", "mL", "L", "drop (gtt)", "IU (International Unit)", "%"])
                    divider
                    
                    navigationLinkRow(title: "Form", selection: $medicationInfoViewModel.form, options: ["Capsule", "Tablet", "Liquid", "Spray", "Drops", "Injection"])
                    divider
                    
                    navigationLinkRow(title: "Frequency of use", selection: $medicationInfoViewModel.frequency, options: ["Not set", "Occasionally", "Once a day", "Twice a day", "Weekly", "Monthly"])
                }
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 16)
                
                Spacer()
            }
            .background(Color(.systemGroupedBackground))
            .toolbar(.hidden, for: .navigationBar)
            
            if medicationInfoViewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    CustomProgressView()
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            if showUploadMenu {
                VStack {
                    Spacer().frame(height: 135)
                    Color.black.opacity(0.001)
                        .onTapGesture {
                            withAnimation {
                                showUploadMenu = false
                            }
                        }
                }
                .ignoresSafeArea()
            }
            if showUploadMenu {
                VStack(spacing: 0) {
                    MedicationMenuRowView(title: "Attach photos", imageName: "ic_add_photo") {
                        medicationInfoViewModel.showPhotoPicker = true
                        showUploadMenu = false
                    }
                    
                    Divider().frame(height: 1).background(Color.gray.opacity(0.3))
                    
                    MedicationMenuRowView(title: "Take photo", imageName: "ic_camera") {
                        medicationInfoViewModel.showCamera = true
                        showUploadMenu = false
                    }
                }
                .frame(width: 250)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(radius: 8)
                .padding(.top, 135)
            }
        }
        .onChange(of: fileUploadViewModel.uploadedFileUrl, perform: handleUploadedFiles)
        .fullScreenCover(isPresented: $medicationInfoViewModel.showCamera, content: showCameraPicker)
        .fullScreenCover(isPresented: $medicationInfoViewModel.showPhotoPicker) {
            showGalleryPicker()
        }
    }
    
    func formRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack {
            content()
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(Color.white)
    }
    
    @ViewBuilder
    func textFieldRow(title: String, text: Binding<String>, keyboardType: UIKeyboardType = .default) -> some View {
        formRow {
            Text(title)
                .customFont(style: TypographyStyle.bodyLRegular)
            Spacer()
            TextField("Add \(title)", text: text)
                .customFont(style: TypographyStyle.bodyLRegular)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
        }
    }
    
    @ViewBuilder
    func navigationLinkRow(title: String, selection: Binding<String>, options: [String], placeholder: String? = nil) -> some View {
        NavigationLink {
            SelectionListView(
                selectedValue: selection,
                title: title,
                options: options
            )
        } label: {
            formRow {
                Text(title)
                    .foregroundColor(.primary)
                    .customFont(style: TypographyStyle.bodyLRegular)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(selection.wrappedValue.isEmpty ? (placeholder ?? "Not set") : selection.wrappedValue)
                        .foregroundColor(.gray)
                        .customFont(style: TypographyStyle.bodyLRegular)
                    
                    if selection.wrappedValue.isEmpty {
                        Image(.arrowRightGray)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var divider: some View {
        Divider()
            .padding(.leading)
    }

    // MARK: - Image Picker
    private func showCameraPicker() -> some View {
        ImagePicker(sourceType: .camera) { image in
            handlePickedImage(image)
        }
        .ignoresSafeArea()
    }
    
    private func showGalleryPicker() -> some View {
        MultiImagePicker { images in
            for image in images {
                handlePickedImage(image)
            }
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
            DispatchQueue.main.async {
                medicationInfoViewModel.imageURL = uploadedUrl.absoluteString
            }
        }
    }
}
