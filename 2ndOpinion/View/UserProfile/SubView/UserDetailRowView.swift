//  UserDetailRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct UserDetailRowView: View {
    var label: String = ""
    var value: String = ""
    var valueColor: Color = .gray
    var labelColor: Color = .black
    var rowBackgroundColor: Color = .white
    var alwaysShowImage = false
    var isNavigatable = false
    var leadingImage: ImageResource? = nil
    var onRowTap: () -> Void = { }
    
    var actionTitle = ""
    var actionMessage = ""
    var actions: [String] = []
    var onValueChanged: (String) -> Void = { _ in }
    
    @State private var showingActionSheet = false
    
    var body: some View {
        HStack(spacing: 0) {
            if let leadingImage {
                Image(leadingImage)
                    .frame(width: 20, height: 20)
                    .padding(.trailing, 16)
            }
            Text(label)
                .foregroundColor(labelColor)
                .customFont(style: .bodyLRegular)
            Spacer()
            Text(value)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundColor(valueColor)
                .customFont(style: .bodyLRegular)
            
            if alwaysShowImage || isNavigatable {
                Image(.arrowRightGray)
                    .padding(.leading, 4)
            }
        }
        .background(rowBackgroundColor)
        .onTapGesture {
            showingActionSheet = !actions.isEmpty
            onRowTap()
        }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text(label),
                message: Text(actionMessage),
                buttons: actionSheetButtons()
            )
        }
    }
    
    func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = actions.map { text in
                .default(Text(text), action: {
                    onValueChanged(text)
                })
        }
        buttons.append(.cancel())
        return buttons
    }
}
