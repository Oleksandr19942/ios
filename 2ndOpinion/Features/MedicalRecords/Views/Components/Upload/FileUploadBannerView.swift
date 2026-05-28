//
//  FileUploadBannerView.swift
//  2ndOpinion
//

import SwiftUI

enum FileUploadBannerAnimation {
    static let presentDismiss = Animation.spring(response: 0.42, dampingFraction: 0.86)

    static var slideTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        )
    }
}

struct FileUploadBannerView: View {
    @ObservedObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    var isConnected: Bool
    var onExpand: () -> Void
    var onDismiss: () -> Void

    private var isUploading: Bool { createMedicalRecordViewModel.isUploadingFromFiles }
    private var allUploadsFinished: Bool { createMedicalRecordViewModel.allUploadsFinished }
    private var hasPartialUploadResult: Bool { createMedicalRecordViewModel.hasPartialUploadResult }
    private var shouldShowCloseButton: Bool { allUploadsFinished || hasPartialUploadResult }
    private var uploadedCount: Int { createMedicalRecordViewModel.uploadedCount }
    private var progress: Double { createMedicalRecordViewModel.displayProgress }
    private var itemCount: Int { createMedicalRecordViewModel.uploadItems.count }

    private var bannerIcon: ImageResource {
        if allUploadsFinished {
            return .succesFilesBaner
        }
        if hasPartialUploadResult {
            return .completeFilesBanner
        }
        if !isConnected {
            return .uploadPauseFiles
        }
        return .uploadingFilesBanner
    }

    private static let progressGradient = LinearGradient(
        stops: [
            .init(color: Color(red: 0.75, green: 0.89, blue: 0.98), location: 0.00),
            .init(color: Color(red: 0.26, green: 0.72, blue: 0.93), location: 1.00)
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
    )

    var body: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.15)

            headerRow

            if (isUploading && isConnected) || allUploadsFinished {
                uploadProgressBar
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onExpand)
            }
        }
        .glassCardStyle(cornerRadius: 32, shadow: .bottom)
        .padding(.horizontal, 16)
    }

    private var headerRow: some View {
        HStack(spacing: 12) {
            expandableBannerContent
            if shouldShowCloseButton {
                closeButton
            }
            expandChevronButton
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var expandableBannerContent: some View {
        HStack(spacing: 12) {
            Image(bannerIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .padding(.leading, 8)

            VStack(alignment: .leading, spacing: 2) {
                Text(titleText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)

                subtitleView
            }
            .frame(maxWidth: .infinity, alignment: .leading)

        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(perform: onExpand)
    }

    private var expandChevronButton: some View {
        Image(.openSheetFiles)
            .scaledToFit()
            .frame(width: 20, height: 20)
            .padding(.trailing, 8)
            .contentShape(Rectangle())
            .onTapGesture(perform: onExpand)
    }

    private var closeButton: some View {
        Button(action: onDismiss) {
            Image(.closeFilesBanner)
                .scaledToFit()
                .frame(width: 20, height: 20)
        }
        .frame(width: 24, height: 24)
        .contentShape(Rectangle())
        .buttonStyle(.plain)
    }

    private var uploadProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.systemFill))
                    .frame(height: 3)
                    .cornerRadius(3)

                Rectangle()
                    .fill(Self.progressGradient)
                    .frame(width: geo.size.width * CGFloat(progress), height: 3)
                    .cornerRadius(3)
                    .animation(.easeInOut(duration: 0.2), value: progress)
            }
        }
        .frame(height: 3)
    }

    private var titleText: String {
        if allUploadsFinished {
            return "upload.banner.complete".localized
        }
        if hasPartialUploadResult {
            return "upload.banner.complete".localized
        }
        if !isConnected {
            return "upload.banner.paused".localized
        }
        let unit = itemCount == 1
            ? "upload.banner.item".localized
            : "upload.banner.items".localized
        return String(format: "upload.banner.uploading".localized, itemCount, unit)
    }

    private var subtitleText: String {
        FileUploadStatusText.bannerSubtitle(
            context: createMedicalRecordViewModel.uploadStatusContext(isConnected: isConnected),
            overallProgress: progress
        )
    }

    @ViewBuilder
    private var subtitleView: some View {
        if isUploading && isConnected {
            uploadingSubtitleView
        } else {
            Text(subtitleText)
                .font(.system(size: 14))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
        }
    }

    private var uploadingSubtitleView: some View {
        HStack(spacing: 4) {
            Text("\(Int(progress * 100))%")
                .font(.system(size: 14))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
                .contentTransition(.numericText())

            if let seconds = createMedicalRecordViewModel.estimatedSecondsRemaining {
                uploadSubtitleSeparator
                Text(String(format: "upload.banner.time_left".localized, seconds))
                    .font(.system(size: 14))
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
            }
        }
    }

    private var uploadSubtitleSeparator: some View {
        Rectangle()
            .foregroundColor(.clear)
            .frame(width: 3, height: 3)
            .background(Constants.ForegroundForegroundTertiary)
            .cornerRadius(9999)
            .padding(.horizontal, 4)
    }
}

// MARK: - Preview

#Preview() {
    VStack(spacing: 16) {
    FileUploadBannerView(
        createMedicalRecordViewModel: {
            let vm = CreateMedicalRecordViewModel()
            vm.uploadItems = [
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/CT_Scan.pdf"))),
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/IMG_4520.jpg"))),
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/Blood_Test.pdf")))
            ]
            vm.uploadItems[0].state = .uploading(progress: 0.25)
            vm.uploadItems[1].state = .uploading(progress: 0.25)
            vm.uploadItems[2].state = .uploading(progress: 0.25)
            vm.isUploadingFromFiles = true
            vm.uploadStartedAt = Date().addingTimeInterval(-10.0 * 0.25 / 0.75)
            return vm
        }(),
        isConnected: true,
        onExpand: {},
        onDismiss: {}
    )
    .padding(.bottom, 34)
    .background(Color(.systemBackground))
    .previewLayout(.sizeThatFits)
    
    FileUploadBannerView(
        createMedicalRecordViewModel: {
            let vm = CreateMedicalRecordViewModel()
            vm.uploadItems = [
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/CT_Scan.pdf"))),
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/IMG_4520.jpg")))
            ]
            vm.uploadItems[0].state = .waitingForNetwork
            vm.uploadItems[1].state = .waitingForNetwork
            vm.isUploadingFromFiles = true
            return vm
        }(),
        isConnected: false,
        onExpand: {},
        onDismiss: {}
    )
    .padding(.bottom, 34)
    .background(Color(.systemBackground))
    .previewLayout(.sizeThatFits)

        FileUploadBannerView(
            createMedicalRecordViewModel: {
                let vm = CreateMedicalRecordViewModel()
                vm.uploadItems = [
                    .init(attachment: .document(URL(fileURLWithPath: "/tmp/CT_Scan.pdf"))),
                    .init(attachment: .document(URL(fileURLWithPath: "/tmp/IMG_4520.jpg"))),
                    .init(attachment: .document(URL(fileURLWithPath: "/tmp/Blood_Test.pdf")))
                ]
                vm.uploadItems[0].state = .uploaded
                vm.uploadItems[1].state = .uploaded
                vm.uploadItems[2].state = .failed("Network error")
                vm.isUploadingFromFiles = false
                return vm
            }(),
            isConnected: true,
            onExpand: {},
            onDismiss: {}
        )
        .previewLayout(.sizeThatFits)

    FileUploadBannerView(
        createMedicalRecordViewModel: {
            let vm = CreateMedicalRecordViewModel()
            vm.uploadItems = [
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/CT_Scan.pdf"))),
                .init(attachment: .document(URL(fileURLWithPath: "/tmp/IMG_4520.jpg")))
            ]
            vm.uploadItems[0].state = .uploaded
            vm.uploadItems[1].state = .uploaded
            vm.isUploadingFromFiles = false
            return vm
        }(),
        isConnected: true,
        onExpand: {},
        onDismiss: {}
    )
    .previewLayout(.sizeThatFits)
    }
    .padding(.vertical, 16)
    .background(Color(.systemBackground))
}
