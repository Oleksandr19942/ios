//
//  ReportBugsView.swift
//  2ndOpinion
//
//  Created by Codex on 28.04.2026.
//

import SwiftUI

struct ReportBugsView: View {
    static let preferredHeight: CGFloat = 358

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var viewModel = BugReportViewModel()
    @FocusState private var isDescriptionFocused: Bool

    private let onClose: (() -> Void)?
    private let onSubmitSuccess: (() -> Void)?

    init(
        onClose: (() -> Void)? = nil,
        onSubmitSuccess: (() -> Void)? = nil
    ) {
        self.onClose = onClose
        self.onSubmitSuccess = onSubmitSuccess
    }

    private var currentUserId: String? {
        userViewModel.activeAccount?.id
    }

    var body: some View {
        VStack {
            Spacer(minLength: 0)
            reportCard
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 16)
        .padding(.horizontal, 16)
        .background(Color.clear)
        .interactiveDismissDisabled(viewModel.isSubmitting)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isDescriptionFocused = true
            }
        }
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ReportBugsHeaderView(onClose: close)
                .padding(.horizontal, 16)
                .padding(.top, 16)

            Text("What happened?".localized)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Color.black.opacity(0.48))
                .padding(.top, 2)
                .padding(.horizontal, 16)

            ReportBugsDescriptionEditorView(
                descriptionText: $viewModel.descriptionText,
                characterCountText: viewModel.characterCountText,
                updateDescription: viewModel.updateDescription,
                isDescriptionFocused: $isDescriptionFocused
            )
                .padding(.top, 4)
                .padding(.horizontal, 16)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .customFont(style: .bodyMRegular)
                    .foregroundStyle(Color.red)
                    .padding(.top, 12)
                    .padding(.horizontal, 16)
            }

            Text("Any information you share may be reviewed to help improve 2ND Opinion. If you have additional questions, contact us.".localized)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Color.black.opacity(0.48))
                .padding(.top, viewModel.errorMessage == nil ? 12 : 8)
                .padding(.horizontal, 16)

            ReportBugsSendButtonView(
                isSubmitting: viewModel.isSubmitting,
                isSendEnabled: viewModel.isSendEnabled,
                isUserAvailable: currentUserId != nil,
                onSend: {
                    Task {
                        guard let currentUserId else { return }
                        let didSubmit = await viewModel.submitBugReport(for: currentUserId)
                        if didSubmit {
                            onSubmitSuccess?()
                            close()
                        }
                    }
                }
            )
                .padding(.top, 12)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
        .padding(0)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: Self.preferredHeight, alignment: .topLeading)
        .background(Constants.SurfaceSurfaceElevated)
        .cornerRadius(32)
    }

    private func close() {
        if let onClose {
            onClose()
        } else {
            dismiss()
        }
    }
}

#Preview {
    ReportBugsView(onClose: {})
}
