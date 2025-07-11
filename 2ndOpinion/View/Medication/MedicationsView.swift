//
//  MedicationsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.07.2025.
//

import SwiftUI

struct SelectionListView: View {
    @Binding var selectedValue: String
    @Environment(\.dismiss) var dismiss
    
    let title: String
    let options: [String]
    
    var body: some View {
        List(options, id: \.self) { option in
            HStack {
                Text(option)
                Spacer()
                if option == selectedValue {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                selectedValue = option
                dismiss()
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}


struct MedicationsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var medications: [MedicationInfoType] = []
    @StateObject private var medicationInfoViewModel = MedicationInfoViewModel()
    @State private var showNewMedication = false
    
    var body: some View {
        VStack {
            if medications.isEmpty {
                VStack(spacing: 16) {
                    Text("No medications added")
                        .font(.headline)
                    
                    Text("Add medications you consume that might affect your health condition.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Button("Add medications") {
                        showNewMedication = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            } else {
                List {
                    ForEach(medications.indices, id: \.self) { index in
                        let med = medications[index]
                        VStack(alignment: .leading) {
                            Text(med.name ?? "-").bold()
                            Text("\(med.strength ?? "-") \(med.unit ?? "-")")
                            Text("Form: \(med.form ?? "-")")
                            Text("Frequency: \(med.frequency ?? "-")")
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            
            Spacer()
            
            if !medications.isEmpty {
                Button {
                    showNewMedication = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Medication")
                    }
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding()
            }
        }
        .navigationTitle("Medications")
        .navigationDestination(isPresented: $showNewMedication) {
            NewMedicationView { newMed in
                medications.append(newMed)
            }
        }
        .onAppear {
            Task {
                if let userId = userViewModel.user?.id {
                    await medicationInfoViewModel.fetchMedications(userId: userId)
                }
                medications = medicationInfoViewModel.medicationInfoList
            }
        }
    }
}

import SwiftUI
import PhotosUI

struct NewMedicationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @StateObject private var medicationInfoViewModel = MedicationInfoViewModel()
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    
    @State private var showCamera = false
    @State private var showPhotoPicker = false
    @State private var name: String = ""
    @State private var strength: String = ""
    @State private var unit: String = ""
    @State private var form: String = ""
    @State private var frequency: String = ""
    
    var onSave: (MedicationInfoType) -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                if medicationInfoViewModel.isLoading {
                    ProgressView("Loading medication info...")
                }
                Form {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Add Name", text: $name)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Strength")
                        Spacer()
                        TextField("Add Strength", text: $strength)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    NavigationLink {
                        SelectionListView(
                            selectedValue: $unit,
                            title: "Medication unit",
                            options: ["Not set", "mg", "mcg", "g", "ml", "%"]
                        )
                    } label: {
                        HStack {
                            Text("Medication unit")
                            Spacer()
                            Text(unit).foregroundColor(.gray)
                        }
                    }
                    
                    NavigationLink {
                        SelectionListView(
                            selectedValue: $form,
                            title: "Form",
                            options: ["Capsule", "Tablet", "Liquid", "Spray", "Drops", "Injection"]
                        )
                    } label: {
                        HStack {
                            Text("Form")
                            Spacer()
                            Text(form).foregroundColor(.gray)
                        }
                    }
                    
                    NavigationLink {
                        SelectionListView(
                            selectedValue: $frequency,
                            title: "Frequency of use",
                            options: ["Not set", "Occasionally", "Once a day", "Twice a day", "Weekly", "Monthly"]
                        )
                    } label: {
                        HStack {
                            Text("Frequency of use")
                            Spacer()
                            Text(frequency).foregroundColor(.gray)
                        }
                    }
                    
                    
                }
                
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button {
                        showCamera = true
                    } label: {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text("Scan from Camera")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    Button {
                        showPhotoPicker = true
                    } label: {
                        HStack {
                            Image(systemName: "photo.on.rectangle.angled")
                            Text("Select from Gallery")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationBarBackButtonHidden(true)
            .onReceive(medicationInfoViewModel.$medicationInfo) { newMed in
                guard let med = newMed else { return }
                name = med.name ?? ""
                strength = med.strength ?? ""
                unit = med.unit ?? ""
                form = med.form ?? ""
                frequency = med.frequency ?? ""
            }
            .navigationTitle("New Medication")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        let newMed = MedicationInfoType(name: name, strength: strength, unit: unit, form: form, frequency: frequency)
                        onSave(newMed)
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                ImagePicker(sourceType: .camera) { image in
                    handlePickedImage(image)
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showPhotoPicker) {
                MultiImagePicker { images in
                    for image in images {
                        handlePickedImage(image)
                    }
                }
            }
            .onChange(of: fileUploadViewModel.uploadedFileUrl) { urls in
                guard let uploadedUrl = urls.last else { return }
                Task {
                    await medicationInfoViewModel.fetchMedicationInfo(from: uploadedUrl.absoluteString)
                }
            }
        }
    }
    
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
}
