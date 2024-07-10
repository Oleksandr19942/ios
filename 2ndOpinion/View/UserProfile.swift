//
//  UserProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI
import SwiftData

struct UserProfile: View {
    @Environment(\.presentationMode) var presentationMode
    
    var user: User?
    
    var body: some View {
        let user = user ?? User(firstName: "", lastName: "")
        ScrollView {
            
            Spacer().frame(height: 16)
            
            HStack {
                Button(action: {
                    // Back action
                }) {
                    HStack {
                        Image("arrow_left")
                        Text("Back")
                    }
                    .onTapGesture {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(.blue)
                .padding(.leading)
                
                Spacer()
            }
            
            VStack(spacing: 16) {
                
                VStack {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                    
                    Button(action: {
                        // Edit action
                    }) {
                        Text("Edit")
                            .foregroundColor(.blue)
                    }
                }
                
                Text("\(user.firstName) \(user.lastName)")
                    .font(.title)
                    .fontWeight(.bold)
                
                VStack(spacing: 1) {
                    UserDetailRow(label: "Email", value: "alex@startupsoft.com", circleTop: true)
                    UserDetailRow(label: "Subscription", value: "Premium", valueColor: .green)
                    UserDetailRow(label: "Phone Number", value: "647-223-8427", circleBottom: true)
                    
                    Spacer().frame(height: 15)
                    
                    UserDetailRow(label: "Apple Health", value: "Connected", valueColor: .green, circleTop: true, circleBottom: true)
                }
                
                Text("About")
                    .font(.headline)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 1) {
                    UserDetailRow(label: "Date of birth", value: "27-09-1989", circleTop: true)
                    UserDetailRow(label: "Gender assigned at birth", value: "Male", actionTitle: "Gender", actionMessage: "Select your gender assigned at birth.", actions: ["Male", "Female", "Prefare not to say"])
                    UserDetailRow(label: "Height", value: "180 cm")
                    UserDetailRow(label: "Weight", value: "72 Kg")
                    UserDetailRow(label: "Smoking", value: "smoker")
                    UserDetailRow(label: "Alcohol Consumption", value: "Occasionally")
                    UserDetailRow(label: "Activity Level", value: "active")
                    UserDetailRow(label: "Medical Conditions", value: "something")
                    UserDetailRow(label: "Medications", value: "nothing")
                    UserDetailRow(label: "Allergies", value: "no", circleBottom: true)
                }
                
                Spacer()
            }
            .padding()
        }
        .background(Color(UIColor.systemGray5).edgesIgnoringSafeArea(.all))
    }
}

struct UserDetailRow: View {
    var label: String
    @State var value: String
    var valueColor: Color = .black
    var circleTop = false
    var circleBottom = false
    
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
        .padding(.vertical, 8)
        .padding(.horizontal)
        .background(Color.white)
        .clipShape(
            .rect(
                topLeadingRadius: circleTop ? 10 : 0,
                bottomLeadingRadius: circleBottom ? 10 : 0,
                bottomTrailingRadius: circleBottom ? 10 : 0,
                topTrailingRadius: circleTop ? 10: 0
            )
        )
        .onTapGesture {
            showingActionSheet = !actions.isEmpty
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
