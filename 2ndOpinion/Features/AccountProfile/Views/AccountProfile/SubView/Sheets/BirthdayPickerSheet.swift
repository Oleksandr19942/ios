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
            .tint(Constants.AccentsBrand)
            .padding(.horizontal, 16)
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
        .glassCardStyle(cornerRadius: 32, shadow: .top)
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

@ViewBuilder
func sheetFooter(
    action: @escaping () -> Void,
    isEnabled: Bool = true
) -> some View {
    let shape = Capsule()
    let button = Button(action: action) {
        Text("Done".localized)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(isEnabled ? .white : Constants.ForegroundForegroundTertiary)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(isEnabled ? Color.blue43 : Constants.FillsFillsPrimaryButton)
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
            .clipShape(shape)
    }
    .disabled(!isEnabled)

    Group {
        if isEnabled {
            button.buttonStyle(
                InteractiveGlassStyle(
                    shape: shape,
                    tintOpacity: 1,
                    scale: 1.02,
                    width: nil,
                    height: nil
                )
            )
        } else {
            button.buttonStyle(.plain)
        }
    }
    .padding(16)
}
