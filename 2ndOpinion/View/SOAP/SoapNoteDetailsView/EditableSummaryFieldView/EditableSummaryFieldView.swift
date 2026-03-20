//
//  EditableSummaryFieldView.swift
//  2ndOpinion
//
//  Created by AI Assistant on 17.02.2026.
//

import SwiftUI

struct EditableSummaryFieldView: View {
    let title: String
    @Binding var text: String
    let popupStyle: StyleSummaryPopOpView?
    let showFactorsHint: Bool

    private static let factorsEditorHint = "Use ';' symbol to separate multiple factors. Example: factor one; factor two; factor three.".localized

    init(
        title: String,
        text: Binding<String>,
        popupStyle: StyleSummaryPopOpView? = nil,
        showFactorsHint: Bool? = nil
    ) {
        self.title = title
        self._text = text
        self.popupStyle = popupStyle
        self.showFactorsHint = showFactorsHint ?? (popupStyle == .aggravatingFactorsInfo || popupStyle == .relievingFactorsInfo)
    }
    
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool
    @State private var calculatedHeight: CGFloat = 44
    @State private var isPopupShown: Bool = true
    @State private var initialText: String = ""
    @State private var showUnsavedChangesAlert: Bool = false
    
    private var hasChanges: Bool {
        text != initialText
    }

    private var isSaveDisabled: Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || !hasChanges
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Save".localized,
                    title: title,
                    isRightDisabled: isSaveDisabled,
                    onLeftTap: handleDismiss,
                    onRightTap: handleSave
                )
                .padding(.top, 10)
                VStack(alignment: .leading) {
                    if let popupStyle, isPopupShown {
                        SummaryPopOpView(
                            style: popupStyle,
                            isShown: $isPopupShown
                        )
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                    }

                    growingTextEditor

                    if showFactorsHint {
                        Text(Self.factorsEditorHint)
                            .customFont(style: .bodyMRegular)
                            .foregroundColor(Color.black.opacity(0.56))
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .background(Color.background)
            .onAppear {
                initialText = text
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isFocused = true
                }
            }

            if showUnsavedChangesAlert {
                UnsavedChangesModalView(
                    onLeave: {
                        text = initialText
                        dismiss()
                    },
                    onStay: {
                        showUnsavedChangesAlert = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            isFocused = true
                        }
                    }
                )
            }
        }
    }
    
    private var growingTextEditor: some View {
        TextEditor(text: $text)
            .focused($isFocused)
            .frame(height: calculatedHeight)
            .fixedSize(horizontal: false, vertical: true)
            .padding(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
            .scrollContentBackground(.hidden)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .background(
                Text(text.isEmpty ? " " : text)
                    .customFont(style: .bodyLRegular16_20)
                    .padding(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    .opacity(0)
                    .allowsHitTesting(false)
                    .background(
                        GeometryReader { geometry in
                            Color.clear
                                .onAppear {
                                    calculatedHeight = max(44, geometry.size.height)
                                }
                                .onChange(of: geometry.size.height) { _, newHeight in
                                    calculatedHeight = max(44, newHeight)
                                }
                        }
                    )
            )
    }

    private func handleDismiss() {
        isFocused = false
        if hasChanges {
            showUnsavedChangesAlert = true
        } else {
            dismiss()
        }
    }

    private func handleSave() {
        guard !isSaveDisabled else { return }
        dismiss()
    }
}



