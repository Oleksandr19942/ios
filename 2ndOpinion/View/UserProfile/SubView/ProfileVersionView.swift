//
//  ProfileVersionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.08.2025.
//

import SwiftUI

struct ProfileVersionView: View {
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
    var body: some View {
        VStack(spacing: 2) {
            Image(.logo2NdProfile)
                .resizable()
                .frame(width: 48, height: 24)
            
            Text("2ND Opinion \(appVersion)")
                .customFont(style: .bodyLRegular)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 24)
    }
}
