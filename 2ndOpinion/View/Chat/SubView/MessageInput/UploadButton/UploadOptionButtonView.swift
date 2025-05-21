//
//  UploadOptionButtonView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 05.02.2025.
//

import SwiftUI

struct UploadOptionButtonView: View {
    var icon: String
    var title: String

    var body: some View {
        HStack {
            Text(title)
                .customFont(style: TypographyStyle.bodyLRegular)
                .foregroundColor(.black)
                .padding(.leading)
            
            Spacer()
            
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .padding(.trailing)
        }
        .frame(height: 40)
        .background(Color(.white))
    }
}

#Preview {
    UploadOptionButtonView(icon: "ic_copy", title: "TEST")
}
