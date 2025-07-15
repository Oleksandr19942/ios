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
                
                ScrollView(showsIndicators: false) {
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
                        Divider()
                        
                        textFieldRow(title: "Strength", text: $medicationInfoViewModel.strength, keyboardType: .decimalPad)
                        Divider()
                    }
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top, 16)
                    
                    VStack(spacing: 0) {
                        navigationLinkRow(
                            title: "Medication unit",
                            labelText: medicationInfoViewModel.unit
                        ) {
                            SelectionListView(
                                selectedValue: $medicationInfoViewModel.unit,
                                title: "Medication unit",
                                options: ["mg", "g", "mcg (µg)", "ng", "kg", "mL", "L", "drop (gtt)", "IU (International Unit)", "%"], subtitle: nil
                            )
                        }
                        Divider()
                        
                        navigationLinkRow(
                            title: "Route of administration",
                            labelText: medicationInfoViewModel.form
                        ) {
                            SelectionListView(
                                selectedValue: $medicationInfoViewModel.form,
                                title: "Route of administration",
                                options: ["Capsule", "Tablet", "Liquid", "Spray", "Drops", "Injection"],
                                subtitle: [
                                    "Capsule": "Solid form, swallowed whole.",
                                    "Tablet": "May be chewed or swallowed.",
                                    "Liquid": "Drunk orally or administered via spoon.",
                                    "Spray": "Applied to the nose or throat.",
                                    "Drops": "Used for eyes, ears, or nose.",
                                    "Injection": "Administered with a needle into vein/muscle."
                                ]
                            )
                        }
                        Divider()
                        navigationLinkRow(
                            title: "Frequency of use",
                            labelText: medicationInfoViewModel.frequency
                        ) {
                            SelectionListView(
                                selectedValue: $medicationInfoViewModel.frequency,
                                title: "Frequency of use",
                                options: ["Not set", "Occasionally", "Once a day", "Twice a day", "Weekly", "Monthly"],
                                subtitle: [
                                    "Not set": "No specific frequency defined.",
                                    "Occasionally": "Used from time to time, not on a schedule.",
                                    "Once a day": "Taken once every day.",
                                    "Twice a day": "Taken two times a day, usually morning and evening.",
                                    "Weekly": "Taken once a week.",
                                    "Monthly": "Taken once a month."
                                ]
                            )
                        }
                        
                        Divider()
                        
                        formRow {
                            HStack {
                                Text("Start Date")
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                                HStack(spacing: 4) {
                                    Text(DateFormatterHelper.formattedDateMedium(medicationInfoViewModel.startDate))
                                        .foregroundColor(.gray)
                                        .customFont(style: TypographyStyle.bodyLRegular)
                                }
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                medicationInfoViewModel.showDatePicker.toggle()
                            }
                        }
                        
                        
                        if medicationInfoViewModel.showDatePicker {
                            DatePicker(
                                "",
                                selection: $medicationInfoViewModel.startDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.graphical)
                            .tint(.blue43)
                            .labelsHidden()
                            .padding(.horizontal)
                            .background(Color.white)
                        }
                        
                        Divider()
                        
                        navigationLinkRow(
                            title: "Duration",
                            labelText: medicationInfoViewModel.duration
                        ) {
                            SelectionListView(
                                selectedValue: $medicationInfoViewModel.duration,
                                title: "Duration",
                                options: ["1 day", "3 days", "5 days", "7 days", "10 days", "14 days (2 weeks)", "21 days (3 weeks)", "28 days (4 weeks)", "1 month", "3 months", "6 months", "12 months (1 year)", "As needed (PRN)", "Until finished", "Lifelong"], subtitle: nil
                            )
                        }
                        
                    }
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top, 16)
                    
                    Spacer()
                }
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
                    
                    Divider()
                    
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
        .onTapGesture {
            medicationInfoViewModel.hideDatePicker()
        }
    }
    
    @ViewBuilder
    func navigationLinkRow<Destination: View>(
        title: String,
        labelText: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            formRow {
                Text(title)
                    .foregroundColor(.primary)
                    .customFont(style: TypographyStyle.bodyLRegular)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(labelText.isEmpty ? "Not set" : labelText)
                        .foregroundColor(.gray)
                        .customFont(style: TypographyStyle.bodyLRegular)
                    
                    Image(.arrowRightGray)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            medicationInfoViewModel.hideDatePicker()
        })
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
