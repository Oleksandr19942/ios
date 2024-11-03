//
//  UserProfileHeaderView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.10.2024.
//

import SwiftUI

struct UserProfileHeaderView: View {
    @Binding var selectedImage: UIImage?
    @Binding var isShowingPhotoPicker: Bool
    var user: UserModelData
    var onAvatarChanged: (UIImage?) -> Void
    
    var body: some View {
        VStack {
            VStack {
                Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                
                Text("Edit")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(.blue)
            }
            .onTapGesture {
                isShowingPhotoPicker = true
            }
            
            Spacer().frame(height: 8)
            
            Text(user.getFullName())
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
            onAvatarChanged(newImage)
        }
    }
}
