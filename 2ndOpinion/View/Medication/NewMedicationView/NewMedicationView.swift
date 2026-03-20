//
//  NewMedicationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct NewMedicationView: View {
    private enum EditableField: Hashable {
        case name
        case strength
    }

    private enum ScrollTarget: Hashable {
        case startDatePicker
    }

    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicationInfoViewModel: MedicationInfoViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @State private var showUnsavedChangesModal = false
    @State private var showHeaderMenu = false
    @FocusState private var focusedField: EditableField?
    
    private var headerTitle: String {
        switch medicationInfoViewModel.viewMode {
        case .create:
            return "New Medication".localized
        case .edit:
            return "Edit Medication".localized
        case .view:
            return "Medications".localized
        }
    }
    
    private var showDoneButton: Bool {
        medicationInfoViewModel.viewMode != .view
    }

    private var isDoneEnabled: Bool {
        switch medicationInfoViewModel.viewMode {
        case .create:
            return medicationInfoViewModel.isFormValid
        case .edit:
            return medicationInfoViewModel.hasUnsavedChanges()
        case .view:
            return false
        }
    }

    private var bottomContentPadding: CGFloat {
        UIApplication.bottomSafeAreaInset + 84
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack {
                MedicationsHeaderView(title: headerTitle, showDone: showDoneButton,
                    onBack: {
                    if medicationInfoViewModel.viewMode == .edit {
                        if medicationInfoViewModel.hasUnsavedChanges() {
                            showUnsavedChangesModal = true
                        } else {
                            withAnimation(.easeInOut) {
                                medicationInfoViewModel.viewMode = .view
                            }
                        }
                    } else {
                        if medicationInfoViewModel.hasUnsavedChanges() {
                            showUnsavedChangesModal = true
                        } else {
                            dismiss()
                        }
                    }
                   },
                   onDone: {
                    Task {
                        guard let user = userViewModel.user else { return }

                        switch medicationInfoViewModel.viewMode {
                        case .create:
                            await medicationInfoViewModel.createMedicationForUser(user.id)
                        case .edit:
                            await medicationInfoViewModel.updateMedicationForUser(user.id)
                            await MainActor.run {
                                withAnimation(.easeInOut) {
                                    medicationInfoViewModel.viewMode = .view
                                }
                            }
                            return
                        case .view:
                            break
                        }

                        dismiss()
                    }
                }, onMenu: medicationInfoViewModel.viewMode == .view ? {
                    withAnimation(.easeInOut) {
                        showHeaderMenu.toggle()
                    }
                } : nil,
                isFormValid: isDoneEnabled)
                .padding(.top, 8)
                
                ScrollViewReader { scrollProxy in
                    ScrollView(showsIndicators: false) {
                        MedicationImageSection(
                            imageURL: $medicationInfoViewModel.imageURL,
                            isViewMode: medicationInfoViewModel.viewMode == .view,
                            onScanTapped: {
                                withAnimation { medicationInfoViewModel.showUploadMenu.toggle() }
                            }
                        )

                        VStack(spacing: 0) {
                            textFieldRow(
                                title: "Name".localized,
                                text: $medicationInfoViewModel.name,
                                focusedField: .name
                            )
                            .onChange(of: medicationInfoViewModel.name) { newValue in
                                let filtered = newValue.removingEmojis()
                                if filtered != newValue {
                                    medicationInfoViewModel.name = filtered
                                }
                            }
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            UniversalDivider()
                            
                            textFieldRow(
                                title: "Strength".localized,
                                text: $medicationInfoViewModel.strength,
                                keyboardType: .decimalPad,
                                focusedField: .strength
                            )
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            UniversalDivider()
                        }
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.top, 16)
                        
                        VStack(spacing: 0) {
                            navigationLinkRow(
                                title: "Medication unit".localized,
                                labelText: medicationInfoViewModel.unit
                            ) {
                                SelectionListView(
                                    selectedValue: $medicationInfoViewModel.unit,
                                    title: "Medication unit".localized,
                                    options: MedicationUnit.allOptions,
                                    subtitle: nil
                                )
                            }
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            UniversalDivider()
                            
                            navigationLinkRow(
                                title: "Route of administration".localized,
                                labelText: medicationInfoViewModel.form
                            ) {
                                SelectionListView(
                                    selectedValue: $medicationInfoViewModel.form,
                                    title: "Route of administration".localized,
                                    options: RouteOfAdministration.allOptions,
                                    subtitle: Dictionary(uniqueKeysWithValues: RouteOfAdministration.allCases.compactMap { route in
                                        guard let subtitle = route.subtitle else { return nil }
                                        return (route.rawValue, subtitle)
                                    })
                                )
                            }
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            UniversalDivider()
                            navigationLinkRow(
                                title: "Frequency of use".localized,
                                labelText: medicationInfoViewModel.frequency
                            ) {
                                SelectionListView(
                                    selectedValue: $medicationInfoViewModel.frequency,
                                    title: "Frequency of use".localized,
                                    options: FrequencyOfUse.allOptions,
                                    subtitle: Dictionary(uniqueKeysWithValues: FrequencyOfUse.allCases.compactMap { frequency in
                                        guard let subtitle = frequency.subtitle else { return nil }
                                        return (frequency.rawValue, subtitle)
                                    })
                                )
                            }
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            UniversalDivider()
                            
                            formRow {
                                HStack {
                                    Text("Start Date".localized)
                                        .customFont(style: .bodyLRegular)
                                    Spacer()
                                    HStack(spacing: 4) {
                                        Text(
                                            DateFormatterHelper.formattedDateMedium(
                                                medicationInfoViewModel.displayedStartDate
                                            )
                                        )
                                        .foregroundColor(.gray)
                                        .customFont(style: .bodyLRegular)
                                    }
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                guard !medicationInfoViewModel.isReadOnly else { return }

                                focusedField = nil
                                hideKeyboard()

                                withAnimation {
                                    medicationInfoViewModel.showDatePicker.toggle()
                                }
                            }
                            
                            
                            if medicationInfoViewModel.showDatePicker,
                               medicationInfoViewModel.viewMode != .view {
                                DatePicker(
                                    "",
                                    selection: Binding(
                                        get: {
                                            medicationInfoViewModel.startDate ?? Date()
                                        },
                                        set: {
                                            medicationInfoViewModel.startDate = $0
                                        }
                                    ),
                                    displayedComponents: .date
                                )
                                .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                                .datePickerStyle(.graphical)
                                .tint(.blue43)
                                .labelsHidden()
                                .padding(.horizontal)
                                .background(Color.white)
                                .id(ScrollTarget.startDatePicker)
                            }
                            
                            UniversalDivider()
                            
                            navigationLinkRow(
                                title: "Duration".localized,
                                labelText: medicationInfoViewModel.duration
                            ) {
                                SelectionListView(
                                    selectedValue: $medicationInfoViewModel.duration,
                                    title: "Duration".localized,
                                    options: Duration.allOptions,
                                    subtitle: nil
                                )
                            }
                            .allowsHitTesting(!medicationInfoViewModel.isReadOnly)
                            
                        }
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.top, 16)
                        
                        Color.clear
                            .frame(height: bottomContentPadding)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: medicationInfoViewModel.showDatePicker) { isVisible in
                        guard isVisible else { return }
                        scrollToStartDatePicker(using: scrollProxy)
                    }
                }
            }
            .background(Color.background)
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
            
            ImageScanView(medicationInfoViewModel: medicationInfoViewModel)

            if showHeaderMenu {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut) {
                            showHeaderMenu = false
                        }
                    }
            }

            if showHeaderMenu {
                VStack(alignment: .trailing, spacing: 0) {
                    CustomMenuView(
                        isMenuVisible: $showHeaderMenu,
                        onDelete: {
                            guard let medication = medicationInfoViewModel.medicationInfo else {
                                withAnimation(.easeInOut) {
                                    showHeaderMenu = false
                                }
                                return
                            }

                            withAnimation(.easeInOut) {
                                showHeaderMenu = false
                            }

                            Task {
                                await medicationInfoViewModel.deleteMedication(medication)
                                dismiss()
                            }
                        },
                        onEdit: {
                            withAnimation(.easeInOut) {
                                showHeaderMenu = false
                            }
                            medicationInfoViewModel.viewMode = .edit
                        },
                        mode: .editDelete
                    )
                }
                .padding(.top, 72)
                .padding(.trailing, 16)
                .frame(maxWidth: .infinity, alignment: .topTrailing)
                .zIndex(3)
            }

            if medicationInfoViewModel.showUploadMenu {
                VStack {
                    Spacer().frame(height: 135)
                    Color.black.opacity(0.001)
                        .onTapGesture {
                            withAnimation {
                                medicationInfoViewModel.showUploadMenu = false
                            }
                        }
                }
                .ignoresSafeArea()
            }
            if medicationInfoViewModel.showUploadMenu {
                VStack(spacing: 0) {
                    MedicationMenuRowView(title: "Attach photos".localized, imageName: "ic_add_photo") {
                        medicationInfoViewModel.showPhotoPicker = true
                        medicationInfoViewModel.showUploadMenu = false
                    }
                    
                    UniversalDivider()
                    
                    MedicationMenuRowView(title: "Take photo".localized, imageName: "ic_camera") {
                        medicationInfoViewModel.showCamera = true
                        medicationInfoViewModel.showUploadMenu = false
                    }
                }
                .frame(width: 250)
                .glassCardStyle(cornerRadius: 34, shadow: .bottom)
                .shadow(radius: 8)
                .padding(.top, 125)
            }
            
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        showUnsavedChangesModal = false
                        dismiss()
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
        .onChange(of: fileUploadViewModel.uploadedFileUrl, perform: handleUploadedFiles)
        .sheet(isPresented: $medicationInfoViewModel.showCamera, content: showCameraPicker)
        .sheet(isPresented: $medicationInfoViewModel.showPhotoPicker) {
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
    private func textFieldRow(
        title: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default,
        focusedField field: EditableField
    ) -> some View {
        formRow {
            Text(title)
                .customFont(style: .bodyLRegular)
            Spacer()
            TextField("Add \(title)", text: text)
                .customFont(style: .bodyLRegular)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
                .focused($focusedField, equals: field)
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
                    .customFont(style: .bodyLRegular)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(labelText.isEmpty ? "Not set".localized : labelText)
                        .foregroundColor(.gray)
                        .customFont(style: .bodyLRegular)
                    
                    if medicationInfoViewModel.viewMode != .view {
                        Image(.arrowRightGray)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            focusedField = nil
            hideKeyboard()
            medicationInfoViewModel.hideDatePicker()
        })
    }

    private func scrollToStartDatePicker(using scrollProxy: ScrollViewProxy) {
        DispatchQueue.main.async {
            withAnimation(.easeInOut) {
                scrollProxy.scrollTo(ScrollTarget.startDatePicker, anchor: .center)
            }
        }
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
            return nil
        }
    }
    
    // MARK: - Fetch Medication
    private func handleUploadedFiles(_ urls: [URL]) {
        guard let uploadedUrl = urls.last else { return }
        
        DispatchQueue.main.async {
            medicationInfoViewModel.imageURL = uploadedUrl.absoluteString
            medicationInfoViewModel.isUploadingImage = true
        }
        
        Task {
            await medicationInfoViewModel.fetchMedicationInfo(from: uploadedUrl.absoluteString)
            DispatchQueue.main.async {
                fileUploadViewModel.uploadedFileUrl.removeAll()
                medicationInfoViewModel.isUploadingImage = false
            }
        }
    }
}
