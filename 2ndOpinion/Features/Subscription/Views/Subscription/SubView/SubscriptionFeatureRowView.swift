//
//  SubscriptionFeatureRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SubscriptionFeatureRowView: View {
    let imageName: String
    let title: String
    let subtitle: String?

    init(imageName: String, title: String, subtitle: String? = nil) {
        self.imageName = imageName
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .customFont(style: TypographyStyle.h5Semi)
                    .foregroundColor(.black)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(.gray)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
            }

            Spacer()

//            if title == "Advanced model" {
//                Image(.arrowRightGray)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 24, height: 24)
//            }
        }
        .padding(16)
    }
}

#Preview {
    SubscriptionFeatureRowView(imageName: "wave", title: "Test", subtitle: "Test")
}
