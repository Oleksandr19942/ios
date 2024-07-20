//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI
import SwiftData
import Amplify

struct UserProfile: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    
    var user: User?
    @State private var selectedImage: UIImage?
    @State private var isShowingPhotoPicker = false
    @State private var openLogIn = false
    @State private var date = Date.now
    
    var body: some View {
        let user = user ?? User(firstName: "", lastName: "")
        NavigationStack {
            VStack {
                Image(uiImage: selectedImage ?? UIImage(systemName: "person.crop.circle.fill")!)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                
                Text("Edit")
                    .foregroundColor(.blue)
                
                Text("\(user.firstName) \(user.lastName)")
                    .font(.title)
                    .fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .background(Color("grey242"))
            .onTapGesture {
                isShowingPhotoPicker = true
            }
            .sheet(isPresented: $isShowingPhotoPicker) {
                PhotoPicker(selectedImage: $selectedImage)
            }
            
            Form {
                Section {
                    UserDetailRow(label: "Email", value: user.email ?? "")
                    UserDetailRow(label: "Subscription", value: "Premium", valueColor: .green)
                    UserDetailRow(label: "Phone Number")
                }
                
                UserDetailRow(label: "Apple Health", value: "Connected", valueColor: .green)
                
                Section {
                    DatePicker("Picker", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .transition(.slide)
                    UserDetailRow(label: "Gender assigned at birth", value: "Male", actionTitle: "Gender", actionMessage: "Select your gender assigned at birth.", actions: ["Male", "Female", "Prefare not to say"])
                    UserDetailRow(label: "Height", value: "180 cm")
                    UserDetailRow(label: "Weight", value: "72 Kg")
                    UserDetailRow(label: "Smoking", value: "Smoker", actionTitle: "Smoking", actionMessage: "Select smoking status", actions: ["Non-smoke", "Smoker", "Former smoker"])
                    UserDetailRow(label: "Alcohol Consumption", value: "Occasionally", actionTitle: "Alcohol Consumption", actionMessage: "Select alcohol consumption frequency", actions: ["Never", "Occasionally", "Socially", "Regularly", "Heavy"])
                    UserDetailRow(label: "Activity Level", value: "Active", actionTitle: "Activity Level", actionMessage: "Select activity level", actions: ["Sedentary", "Active", "Very active"])
                    UserDetailRow(label: "Medical Conditions", value: "something")
                    UserDetailRow(label: "Medications", value: "nothing")
                    UserDetailRow(label: "Allergies", value: "no")
                } header: {
                    Text("About")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                
                Section {
                    UserDetailRow(label: "Help Center")
                    UserDetailRow(label: "Terms of Service", onRowTap: {
                        guard let url = URL(string: "http://2ndopinions.ai/terms") else { return }
                        UIApplication.shared.open(url)
                    })
                    UserDetailRow(label: "Privacy Policy", onRowTap: {
                        guard let url = URL(string: "http://2ndopinions.ai/privacy") else { return }
                        UIApplication.shared.open(url)
                    })
                } header: {
                    Text("Setting")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                
                UserDetailRow(label: "Log Out", onRowTap: logOut)
            }
            .navigationBarItems(leading: HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image("arrow_left")
                        Text("Back")
                    }
                }
                .foregroundColor(.blue)
            }, trailing: Text("Edit"))
        }
        .fullScreenCover(isPresented: $openLogIn) {
            LoginView()
        }
    }
    
    private func logOut() {
        let fetchUserDescriptor = FetchDescriptor<User>(sortBy: [SortDescriptor(\User.id)])
        let fetchChatDescriptor = FetchDescriptor<ChatMessage>(sortBy: [SortDescriptor(\ChatMessage.id)])
        let fetchSavedMessagesDescriptor = FetchDescriptor<SavedMessage>(sortBy: [SortDescriptor(\SavedMessage.id)])
        do {
            let users = try viewContext.fetch(fetchUserDescriptor)
            let chats = try viewContext.fetch(fetchChatDescriptor)
            let savedMessages = try viewContext.fetch(fetchSavedMessagesDescriptor)
            users.forEach { user in
                viewContext.delete(user)
            }
            chats.forEach { chat in
                viewContext.delete(chat)
            }
            savedMessages.forEach { message in
                viewContext.delete(message)
            }
            try viewContext.save()
            AuthManager().signOut()
            openLogIn = true
            print("User has been logged out")
        } catch {
            fatalError("Faild to logout: \(error)")
        }
    }
}

struct UserDetailRow: View {
    var label: String
    @State var value: String = ""
    var valueColor: Color = .black
    var onRowTap: () -> Void = { }
    
    var actionTitle = ""
    var actionMessage = ""
    var actions: [String] = []
    
    @State private var showingActionSheet = false
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.black)
            Spacer()
            Text(value)
                .foregroundColor(valueColor)
        }
        .background(Color.white)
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
                    value = text
                })
        }
        buttons.append(.cancel())
        return buttons
    }
}

#Preview {
    UserProfile()
}
