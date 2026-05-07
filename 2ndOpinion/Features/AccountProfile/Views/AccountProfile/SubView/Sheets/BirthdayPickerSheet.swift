//
//  BirthdayPickerSheet.swift
//  2ndOpinion
//

import SwiftUI

struct BirthdayPickerSheet: View {

    @ObservedObject var viewModel: AccountProfileViewModel
    @State private var hasDateChanged = false

    var body: some View {
        VStack(spacing: 0) {
            sheetToolbar(title: "DateOfBirth".localized) {
                viewModel.isBirthdayPickerVisible = false
            }

            DatePicker(
                "",
                selection: $viewModel.selectedBirthdayDate,
                in: viewModel.birthdayDateRange,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            .padding(.vertical, 8)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 16)
            .onChange(of: viewModel.selectedBirthdayDate) { _, _ in
                hasDateChanged = true
            }

            sheetFooter(
                action: {
                    Task { await viewModel.saveBirthday() }
                },
                isEnabled: hasDateChanged
            )
        }
        .background(Color.background)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        .onAppear {
            hasDateChanged = false
        }
    }
}

func sheetToolbar(title: String, onClose: @escaping () -> Void) -> some View {
    HStack(spacing: 0) {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)
                .frame(width: 44, height: 44)
                .background(Color.black.opacity(0.04))
                .clipShape(Circle())
        }

        Spacer()

        Text(title)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.black)

        Spacer()

        Color.clear.frame(width: 44, height: 44)
    }
    .padding(.horizontal, 16)
    .padding(.top, 16)
    .padding(.bottom, 12)
}

func sheetFooter(
    action: @escaping () -> Void,
    isEnabled: Bool = true
) -> some View {
    Button(action: action) {
        Text("Done".localized)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(isEnabled ? .white : Color.black.opacity(0.32))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(isEnabled ? Color.blue43 : Color.black.opacity(0.04))
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
            .clipShape(Capsule())
    }
    .disabled(!isEnabled)
    .padding(16)
}
