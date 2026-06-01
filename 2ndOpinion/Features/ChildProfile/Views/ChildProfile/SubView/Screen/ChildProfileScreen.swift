//
//  ChildProfileScreen.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileScreen: View {
    @StateObject private var viewModel: ChildProfileViewModel
    @FocusState private var focusedField: ProfileNameField?

    let isNetworkConnected: Bool
    let onCancel: () -> Void

    init(
        viewModel: ChildProfileViewModel,
        isNetworkConnected: Bool,
        onCancel: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.isNetworkConnected = isNetworkConnected
        self.onCancel = onCancel
    }

    var body: some View {
        VStack(spacing: 0) {
            scrollContent
            ChildProfileFooterButton(viewModel: viewModel)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(Color.background)
        .overlay {
            ChildProfileOverlayContainer(
                viewModel: viewModel,
                isNetworkConnected: isNetworkConnected
            )
        }
    }

    private func dismissNameFieldFocus() {
        focusedField = nil
    }

    private var scrollContent: some View {
        ScrollView {
            cancelButton
            ChildProfileHeaderView()
            ChildProfileForm(viewModel: viewModel, focusedField: $focusedField)
                .padding(.horizontal, 16)
                .padding(.top, 16)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .onTapGesture { dismissNameFieldFocus() }
    }

    private var cancelButton: some View {
        HStack {
            UniversalWidthCircleButton(action: onCancel) {
                Text("cancel".localized)
                    .foregroundColor(.blue43)
            }
            Spacer()
        }
        .padding(.leading)
        .padding(.top)
    }

}
