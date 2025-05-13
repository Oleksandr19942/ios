//
//  UserProfileItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct UserProfileItemView: View {
    let user: UserDataModel
    @ObservedObject var userViewModel: UserViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack(spacing: 16) {
                    let avatarImage = user.avatar?.toImage() ?? .avatarNotSet
                    Image(uiImage: avatarImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                    let displayName = user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")"
                    Text(displayName)
                        .font(.headline)
                        .lineLimit(1)
                        .foregroundColor(Color(hex: "#333333"))
                    
                    Spacer()
                    
                    if user.id == userViewModel.activeAccount?.id {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding(.vertical)
    }
}
