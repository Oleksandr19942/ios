//
//  NewMedicalRecordView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct NewMedicalRecordView: View {
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var notesText: String = "e.g., Mentioned possible food sensitivity"
    @FocusState private var isFocused: Bool
    @State private var fieldToEdit: String = ""
    @State private var isEditingField = false
    @State private var showDatePicker = false
    @State private var testAttachments: [String] = []
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MedicalRecordsHeaderView(
                openMedecalRecordsView: .constant(false),
                dismissAction: {
                    presentationMode.wrappedValue.dismiss()
                },
                saveAction: {
                    Task {
                        if let user = userViewModel.user {
                            if let _ = createMedicalRecordViewModel.id {
                                await createMedicalRecordViewModel.updateRecord { success in
                                    if success {
                                        createMedicalRecordViewModel.reset()
                                        presentationMode.wrappedValue.dismiss()
                                    }
                                }
                            } else {
                                await createMedicalRecordViewModel.createRecord(for: user.id, attachments: testAttachments) { success in
                                    if success {
                                        createMedicalRecordViewModel.reset()
                                        testAttachments.removeAll()
                                        presentationMode.wrappedValue.dismiss()
                                    }
                                }
                            }
                        }
                    }
                },
                showSaveButton: true,
                title: "New Record"
            )
            ScrollView {
                VStack(alignment: .leading) {
                    InfoHeaderView(
                        title: "Record Details",
                        subtitle: "Provide details to get smarter insights and keep your records organized."
                    )
                    
                    VStack(spacing: 16) {
                        UserDetailRowView(
                            label: "Title",
                            value: createMedicalRecordViewModel.title.isEmpty ? "Not Set" : createMedicalRecordViewModel.title,
                            isNavigatable: true,
                            onRowTap: {
                                fieldToEdit = "Title"
                                isEditingField = true
                            },
                            shouldTruncate: true
                        )
                        
                        Divider()
                            .frame(maxWidth: .infinity)
                            .background(Color.grey224)
                        
                        UserDetailRowView(
                            label: "Date of Record",
                            value: DateFormatterHelper.formattedDateMedium(createMedicalRecordViewModel.selectedDate),
                            isNavigatable: true,
                            onRowTap: {
                                withAnimation {
                                    showDatePicker.toggle()
                                }
                            },
                            shouldTruncate: true
                        )
                        
                        if showDatePicker {
                            DatePicker("", selection: $createMedicalRecordViewModel.selectedDate, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .onChange(of: createMedicalRecordViewModel.selectedDate) { _ in
                                    withAnimation { showDatePicker = false }
                                }
                        }
                        
                        Divider()
                            .frame(maxWidth: .infinity)
                            .background(Color.grey224)
                        
                        UserDetailRowView(
                            label: "Specialty",
                            value: createMedicalRecordViewModel.specialty.isEmpty ? "Not Set" : createMedicalRecordViewModel.specialty,
                            isNavigatable: true,
                            onRowTap: {
                                fieldToEdit = "Specialty"
                                isEditingField = true
                            },
                            shouldTruncate: true
                        )
                        
                        Divider()
                            .frame(maxWidth: .infinity)
                            .background(Color.grey224)
                        
                        UserDetailRowView(
                            label: "Reason",
                            value: createMedicalRecordViewModel.reason.isEmpty ? "Not Set" : createMedicalRecordViewModel.reason,
                            isNavigatable: true,
                            onRowTap: {
                                fieldToEdit = "Reason"
                                isEditingField = true
                            },
                            shouldTruncate: true
                        )
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.grey224, lineWidth: 1)
                            .background(Color.white.cornerRadius(12))
                    )
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    InfoHeaderView(
                        title: "Notes",
                        subtitle: "Add any extra details (optional)"
                    )
                    
                    TextEditor(text: $createMedicalRecordViewModel.notes)
                        .frame(height: 96)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.grey224, lineWidth: 1)
                                .background(Color.white.cornerRadius(12))
                        )
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .foregroundColor(notesText == "e.g., Mentioned possible food sensitivity" ? .gray : .black)
                        .focused($isFocused)
                        .onChange(of: isFocused) { focused in
                            if focused && notesText == "e.g., Mentioned possible food sensitivity" {
                                notesText = ""
                            } else if !focused && notesText.isEmpty {
                                notesText = "e.g., Mentioned possible food sensitivity"
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    InfoHeaderView(
                        title: "Attachments",
                        subtitle: "Add related files to support the record (optional)."
                    )
                    
                    Button(action: {
                        
                        let mockKey = "mock-files/scan_\(UUID().uuidString).jpg"
                        testAttachments.append(mockKey)
                        print("📎 Added mock attachment: \(mockKey)")
                    }) {
                        Image(.addAttachment)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 152)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal)
                            .padding(.top, 8)
                    }
                    
                    Spacer()
                }
            }
            .navigationBarBackButtonHidden(true)
        }
        .fullScreenCover(isPresented: $isEditingField) {
            EditFieldMedicalRecordsView(
                title: "Edit \(fieldToEdit)",
                placeholder: "Enter \(fieldToEdit.lowercased())",
                initialValue: valueFor(field: fieldToEdit),
                onSave: { newText in
                    setValue(for: fieldToEdit, value: newText)
                }
            )
        }
    }
    
    func valueFor(field: String) -> String {
        switch field {
        case "Title": return createMedicalRecordViewModel.title
        case "Specialty": return createMedicalRecordViewModel.specialty
        case "Reason": return createMedicalRecordViewModel.reason
        default: return ""
        }
    }
    
    func setValue(for field: String, value: String) {
        switch field {
        case "Title": createMedicalRecordViewModel.title = value
        case "Specialty": createMedicalRecordViewModel.specialty = value
        case "Reason": createMedicalRecordViewModel.reason = value
        default: break
        }
    }
}

#Preview {
    NewMedicalRecordView()
}
