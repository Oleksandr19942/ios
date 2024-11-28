//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Binding var selectedImage: UIImage?
    @Binding var isShowingPhotoPicker: Bool
    var user: User

    var body: some View {
        VStack {
            VStack {
                Image(uiImage: userViewModel.user?.avatar?.toImage() ?? .avatarNotSet)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                
                Text("Edit")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(Color(hex: "#2B99D2"))
            }
            .onTapGesture {
                isShowingPhotoPicker = true
            }
            
            Spacer().frame(height: 8)
            
            Text(user.displayName ?? "")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.black)
            
            Spacer().frame(height: 8)
            
            Text(user.email ?? "")
                .font(.system(size: 16, weight: .light))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .background(Color("grey242"))
        .sheet(isPresented: $isShowingPhotoPicker) {
            PhotoPicker(selectedImage: $selectedImage)
                .edgesIgnoringSafeArea(.all)
        }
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
