//
//  NotesFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2025.
//

import SwiftUI

struct NotesFilterView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var withNotes: Bool?

    var body: some View {
        VStack {
            List {
                Button {
                    withNotes = (withNotes == true) ? nil : true
                } label: {
                    HStack {
                        Text("With notes".localized)
                        Spacer()
                        Image(systemName: withNotes == true ? "checkmark.square.fill" : "square")
                            .foregroundColor(withNotes == true ? .blue43 : .grey224)
                    }
                }
                .foregroundColor(.primary)
                .listRowSeparator(.hidden)

                Button {
                    withNotes = (withNotes == false) ? nil : false
                } label: {
                    HStack {
                        Text("No notes".localized)
                        Spacer()
                        Image(systemName: withNotes == false ? "checkmark.square.fill" : "square")
                            .foregroundColor(withNotes == false ? .blue43 : .grey224)
                    }
                }
                .foregroundColor(.primary)
                .listRowSeparator(.hidden)
            }
            .listStyle(PlainListStyle())
            .padding(.top, 8)

            ApplyButton(isEnabled: withNotes != nil) {
                presentationMode.wrappedValue.dismiss()
            }
            .padding(.horizontal)
        }
        .navigationTitle("Notes".localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundColor(.blue43)
                }
            }
            if withNotes != nil {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset".localized) {
                        withNotes = nil
                    }
                    .foregroundColor(.blue43)
                }
            }
        }
    }
}

#Preview {
    NotesFilterView(withNotes: .constant(true))
}
