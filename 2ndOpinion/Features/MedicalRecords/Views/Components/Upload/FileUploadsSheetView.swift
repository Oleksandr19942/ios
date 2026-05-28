//
//  FileUploadsSheetView.swift
//  2ndOpinion
//

import SwiftUI

struct FileUploadsSheetView: View {
    @ObservedObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    var isConnected: Bool
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            toolbar

            ScrollView {
                VStack(spacing: 16) {
                    if !isConnected {
                        noConnectionBanner
                    }
                    if createMedicalRecordViewModel.uploadItems.isEmpty {
                        emptyState
                            .padding(.top, 32)
                    } else {
                        filesList
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
        .background(Color(.secondarySystemBackground))
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        ZStack {
            HStack {
                UniversalCircleButton(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
                Spacer()
            }

            Text("upload.sheet.title".localized)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.primary)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    // MARK: - No Connection Banner

    private var noConnectionBanner: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 12) {
                Image(.noConnectionMD)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                Text("upload.sheet.no_connection_title".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)

                Spacer(minLength: 0)
            }

            Text("upload.sheet.no_connection_subtitle".localized)
                .font(.system(size: 14))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 36)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Constants.FillsFillsPrimary)
        .cornerRadius(Constants.RadiusRadius24)
        .padding(.bottom, 8)
    }

    // MARK: - Files List

    private var filesList: some View {
        VStack(spacing: 0) {
            ForEach(Array(createMedicalRecordViewModel.uploadItems.enumerated()), id: \.element.id) { index, item in
                VStack(spacing: 0) {
                    FileUploadRowView(
                        item: item,
                        createMedicalRecordViewModel: createMedicalRecordViewModel,
                        isConnected: isConnected,
                        onCancel: {
                            createMedicalRecordViewModel.cancelUploadItem(id: item.id)
                        }
                    )

                    if index < createMedicalRecordViewModel.uploadItems.count - 1 {
                        Divider()
                            .background(.black.opacity(0.08))
                            .padding(.leading, 64)
                            .padding(.trailing, 16)
                    }
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }

    private var emptyState: some View {
        EmptyStatePlaceholderView(
            imageName: "emptyStateMD",
            title: "upload.sheet.empty.title".localized,
            subtitle: "upload.sheet.empty.subtitle".localized,
            buttonTitle: nil,
            onAdd: nil
        )
    }
}

// MARK: - FileUploadRowView

struct FileUploadRowView: View {
    let item: FileUploadItem
    @ObservedObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    var isConnected: Bool
    var onCancel: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            thumbnailView

            VStack(alignment: .leading, spacing: 2) {
                Text(item.fileName)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                    .truncationMode(.middle)

                statusView
            }
            .padding(.horizontal, 4)

            Spacer()

            if item.state.isCancellable {
                Button(action: onCancel) {
                    Image(.deleteNameProfile)
                        .font(.system(size: 20))
                }
                .buttonStyle(.plain)
                .padding(6)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var thumbnailView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.systemFill))
                .frame(width: 36, height: 36)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )

            if let thumbnail = item.thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                Image(systemName: "doc.text")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.secondary)
            }

            if shouldShowOverlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.32))
                    .frame(width: 36, height: 36)
                    .overlay(overlayContent)
            }
        }
        .frame(width: 36, height: 36)
    }

    private var shouldShowOverlay: Bool {
        switch item.state {
        case .uploaded:
            return createMedicalRecordViewModel.isWaitingForBackend
        case .failed:
            return false
        default: return true
        }
    }

    @ViewBuilder
    private var statusView: some View {
        switch item.state {
        case .failed:
            HStack(spacing: 4) {
                Image(.failedToSend)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)

                Text(item.state.statusText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Constants.AccentsRed)
            }
        default:
            Text(createMedicalRecordViewModel.uploadRowStatusText(for: item, isConnected: isConnected))
                .font(.system(size: 14))
                .foregroundStyle(Color.secondary)
        }
    }

    @ViewBuilder
    private var overlayContent: some View {
        switch item.state {
        case .uploading(let progress):
            CircularProgressView(progress: progress)
                .frame(width: 20, height: 20)
        case .uploaded where createMedicalRecordViewModel.isWaitingForBackend:
            CircularProgressView(progress: backendProgressForOverlay)
                .frame(width: 20, height: 20)
        default:
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(0.7)
                .tint(.white)
        }
    }

    private var backendProgressForOverlay: Double {
        min(max(createMedicalRecordViewModel.displayProgress, 0), 1)
    }

}

// MARK: - CircularProgressView

private struct CircularProgressView: View {
    let progress: Double
    private var visibleProgress: Double { min(max(progress, 0), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 3)
            Circle()
                .trim(from: 0, to: CGFloat(visibleProgress))
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.2), value: visibleProgress)
        }
    }
}

// MARK: - Previews

@MainActor private func makePreviewVM(items: [(String, FileUploadItemState)]) -> CreateMedicalRecordViewModel {
    let vm = CreateMedicalRecordViewModel()
    vm.uploadItems = items.enumerated().map { idx, pair in
        var item = FileUploadItem(attachment: .document(URL(fileURLWithPath: "/tmp/\(pair.0)")))
        item.state = pair.1
        return item
    }
    vm.isUploadingFromFiles = true
    return vm
}

#Preview() {
    FileUploadsSheetView(
        createMedicalRecordViewModel: makePreviewVM(items: [
            ("PET_Results_JaneDoe.pdf", .waiting),
            ("IMG_4520.jpg",            .uploading(progress: 0.48)),
            ("FluoroscopyResults.pdf",  .uploaded)
        ]),
        isConnected: true,
        onDismiss: {}
    )
}
#Preview() {
    FileUploadsSheetView(
        createMedicalRecordViewModel: makePreviewVM(items: [
            ("PET_Results_JaneDoe.pdf", .waitingForNetwork),
            ("IMG_4520.jpg",            .waitingForNetwork),
            ("FluoroscopyResults.pdf",  .uploaded)
        ]),
        isConnected: false,
        onDismiss: {}
    )
}

#Preview() {
    FileUploadsSheetView(
        createMedicalRecordViewModel: makePreviewVM(items: [
            ("CT_Scan_Brain.pdf",      .uploaded),
            ("BloodPanel_March.pdf",   .uploaded)
        ]),
        isConnected: true,
        onDismiss: {}
    )
}

#Preview("Failed") {
    FileUploadsSheetView(
        createMedicalRecordViewModel: makePreviewVM(items: [
            ("PET_Results_JaneDoe.pdf", .failed("Network error")),
            ("IMG_4520.jpg",            .uploaded),
            ("FluoroscopyResults.pdf",  .uploaded)
        ]),
        isConnected: true,
        onDismiss: {}
    )
}

