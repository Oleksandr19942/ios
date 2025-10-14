//
//  SearchBarView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var searchText: String
    @Binding var isSearching: Bool
    @Binding var isSearchActive: Bool
    
    private var showCancelButton: Bool
    private var backgroundColor: Color
    private var placeholderText: String
    private var cornerRadius: CGFloat
    private var includeHorizontalPadding: Bool
    private var onCancel: (() -> Void)?

    init(
        searchText: Binding<String>,
        isSearching: Binding<Bool>,
        isSearchActive: Binding<Bool>,
        showCancelButton: Bool = true,
        backgroundColor: Color = .white,
        placeholderText: String = "Search".localized,
        cornerRadius: CGFloat = 0,
        includeHorizontalPadding: Bool = true,
        onCancel: (() -> Void)? = nil
    ) {
        self._searchText = searchText
        self._isSearching = isSearching
        self._isSearchActive = isSearchActive
        self.showCancelButton = showCancelButton
        self.backgroundColor = backgroundColor
        self.placeholderText = placeholderText
        self.cornerRadius = cornerRadius
        self.includeHorizontalPadding = includeHorizontalPadding
        self.onCancel = onCancel
    }
    
    var body: some View {
        VStack {
            HStack {
                HStack {
                    Image(.searchOutline)
                        .padding(.leading, 8)

                    TextField(placeholderText, text: $searchText)
                        .customFont(style: .bodyLRegular)
                        .textFieldStyle(PlainTextFieldStyle())
                        .frame(height: 36)
                        .background(Color.clear)
                        .foregroundColor(.black)

                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(.xmarkCircleFill)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                                .padding(.trailing, 8)
                        }
                    }
                }
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("grey242"), lineWidth: 1)
                )
                .cornerRadius(cornerRadius)
                
                if showCancelButton {
                    Button(action: {
                        isSearching = false
                        isSearchActive = false
                        searchText = ""
                        onCancel?()
                    }) {
                        Text("Cancel".localized)
                            .foregroundColor(Color(hex: "#2B99D2"))
                            .customFont(style: .buttonL)
                    }
                }
            }
        }
        .padding(.horizontal, includeHorizontalPadding ? 16 : 0)
    }
}

#Preview {
    SearchBarPreviewContainer()
}

private struct SearchBarPreviewContainer: View {
    @State private var searchText = "TEST"

    var body: some View {
        SearchBarView(
            searchText: $searchText,
            isSearching: .constant(true),
            isSearchActive: .constant(true),
            showCancelButton: true,
            backgroundColor: .clear,
            placeholderText: "Test",
            cornerRadius: 10
        )
    }
}
