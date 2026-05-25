//
//  DocumentViewer.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.02.2025.
//

import SwiftUI

struct DocumentViewFullScreen: View {

    @StateObject private var viewModel: DocumentViewerViewModel
    @State private var currentPDFPage = 1
    @State private var totalPDFPages = 0
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var navigationManager: NavigationService

    init(mediaLoaderViewModel: MediaLoaderViewModel) {
        _viewModel = StateObject(wrappedValue: DocumentViewerViewModel(loader: mediaLoaderViewModel))
    }

    var body: some View {
        VStack(spacing: 16) {
            navControls
            contentView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .background(Constants.BackgroundBackgroundSecondary.ignoresSafeArea())
        .onAppear { navigationManager.isFullScreenMediaViewerPresented = true }
        .onDisappear { navigationManager.isFullScreenMediaViewerPresented = false }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.displayState {
        case .loading:
            CustomProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .ready:
            if let document = viewModel.document {
                ZStack(alignment: .topLeading) {
                    PDFDocumentViewer(
                        document: document,
                        currentPage: $currentPDFPage,
                        totalPages: $totalPDFPages
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 12,
                            topTrailingRadius: 12,
                            style: .continuous
                        )
                    )
                    .padding(.horizontal, 8)

                    if totalPDFPages > 1 {
                        paginationPill
                            .padding(.top, 8)
                            .padding(.leading, 8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

        case .failed:
            failedStateView
        }
    }

    private var paginationPill: some View {
        HStack(spacing: 4) {
            Image(.iconCountMD)
                .font(.system(size: 12, weight: .medium))
                .frame(width: 20, height: 20)
            Text("\(currentPDFPage) \("of".localized) \(totalPDFPages)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .glassCardStyle(cornerRadius: 100)
        .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        .allowsHitTesting(false)
    }

    private var failedStateView: some View {
        VStack(spacing: 16) {
            Image(.icPdf)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)

            Text("document_viewer_error_message".localized)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Constants.ForegroundForegroundSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button("document_viewer_retry".localized) {
                viewModel.retry()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(Constants.ForegroundForegroundPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var navControls: some View {
        HStack {
            UniversalCircleButton(action: { dismiss() }) {
                Image(.arrowLeft)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            Spacer()
            UniversalCircleButton(action: { viewModel.share() }) {
                Image(.shareChatConversations)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            .opacity(viewModel.displayState == .ready ? 1 : 0.4)
            .allowsHitTesting(viewModel.displayState == .ready)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
