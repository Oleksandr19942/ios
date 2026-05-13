//
//  ChildProfileScreen.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileScreen: View {
    @StateObject private var viewModel: ChildProfileViewModel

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
        .background(Color.background)
        .navigationDestination(item: $viewModel.destination) { destination in
            destinationView(for: destination)
        }
        .overlay {
            ChildProfileOverlayContainer(
                viewModel: viewModel,
                isNetworkConnected: isNetworkConnected
            )
        }
    }

    private var scrollContent: some View {
        ScrollView {
            cancelButton
            ChildProfileHeaderView()
            ChildProfileForm(viewModel: viewModel)
                .padding(.horizontal, 16)
                .padding(.top, 16)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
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

    @ViewBuilder
    private func destinationView(for destination: ChildProfileViewModel.Destination) -> some View {
        switch destination {
        case .editName:
            EditNameChildView(
                firstName: $viewModel.firstName,
                middleName: $viewModel.middleName,
                lastName: $viewModel.lastName
            )
        }
    }
}
