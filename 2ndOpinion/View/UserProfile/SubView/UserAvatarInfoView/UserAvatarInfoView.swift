//
//  UserAvatarInfoView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct UserAvatarInfoView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var selectedImage: UIImage?
    @Binding var isShowingPhotoPicker: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                if let avatar = userViewModel.user?.avatar?.toImage() {
                    Image(uiImage: avatar)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                } else {
                    ZStack {
                        Image(.rectangle)
                            .resizable()
                            .frame(width: 96, height: 96)
                        
                        Text(userViewModel.user?.initials ?? "")
                            .foregroundColor(.grey153)
                            .customFont(style: .h1Regular)
                    }
                }
                
                Image(.pencil)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .padding(3)
            }
            .onTapGesture {
                isShowingPhotoPicker.toggle()
            }
            
            Text(userViewModel.user?.displayableName ?? "")
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .customFont(style: .h2Semi)
                .padding(.horizontal)
            
            Text({
                switch userViewModel.user?.accountType {
                case .child:
                    return "ChildAccount".localized
                case .main, .none:
                    return "MainAccount".localized
                }
            }())
            .customFont(style: .bodyLRegular)
            .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .onChange(of: selectedImage) { newImage in
            if let newAvatar = newImage {
                if let avatarString = newAvatar.toPngString() {
                    Task {
                        await updateUserAvatar(with: avatarString)
                    }
                }
            }
        }
    }
    
    private func updateUserAvatar(with avatarString: String) async {
        guard var user = userViewModel.user else { return }
        user.avatar = avatarString
        await userViewModel.updateUser(user: user)
    }
}
