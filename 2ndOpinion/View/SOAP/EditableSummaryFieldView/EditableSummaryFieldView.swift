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

    private static let factorsEditorHint = "Use ';' symbol to separate multiple factors. Example: factor one; factor two; factor three.".localized

    init(
        title: String,
        text: Binding<String>,
        popupStyle: StyleSummaryPopOpView? = nil
    ) {
        self.title = title
        self._text = text
        self.popupStyle = popupStyle
    }
    
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool
    @State private var calculatedHeight: CGFloat = 44
    @State private var isPopupShown: Bool = true
    
    private var isSaveDisabled: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var showFactorsHint: Bool {
        popupStyle == .aggravatingFactorsInfo || popupStyle == .relievingFactorsInfo
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            UniversalHeaderView(
                leftImage: "arrow_left",
                rightText: "Save".localized,
                title: title,
                isRightDisabled: isSaveDisabled,
                onLeftTap: { dismiss() },
                onRightTap: { dismiss() }
            )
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
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isFocused = true
            }
        }
    }
    
    private var growingTextEditor: some View {
        TextEditor(text: $text)
            .focused($isFocused)
            .frame(height: calculatedHeight)
            .fixedSize(horizontal: false, vertical: true)
            .padding(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .background(
                Text(text.isEmpty ? " " : text)
                    .customFont(style: .bodyLRegular16_20)
                    .padding(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    .opacity(0)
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
}



