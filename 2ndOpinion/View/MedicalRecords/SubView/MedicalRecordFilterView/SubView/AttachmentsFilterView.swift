//
//  AttachmentsFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2025.
//

import SwiftUI

struct AttachmentsFilterView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var selectedTypes: Set<AttachmentType>

    var body: some View {
        VStack {
            List {
                ForEach(AttachmentType.allCases) { type in
                    Button {
                        if selectedTypes.contains(type) {
                            selectedTypes.remove(type)
                        } else {
                            selectedTypes.insert(type)
                        }
                    } label: {
                        HStack {
                            Text(type.rawValue.localized)
                            Spacer()
                            if selectedTypes.contains(type) {
                                Image(systemName: "checkmark.square.fill")
                                    .foregroundColor(.blue43)
                            } else {
                                Image(systemName: "square")
                                    .foregroundColor(.grey224)
                            }
                        }
                    }
                    .foregroundColor(.primary)
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(PlainListStyle())
            .padding(.top, 8)

            ApplyButton(isEnabled: !selectedTypes.isEmpty) {
                presentationMode.wrappedValue.dismiss()
            }
            .padding(.horizontal)
        }
        .navigationTitle("Attachments".localized)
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

            if !selectedTypes.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset".localized) {
                        selectedTypes.removeAll()
                    }
                    .foregroundColor(.blue43)
                }
            }
        }
    }
}

#Preview {
    StatefulPreviewWrapper(Set<AttachmentType>([.media, .files])) { binding in
        AttachmentsFilterView(selectedTypes: binding)
    }
}

struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    var content: (Binding<Value>) -> Content

    init(_ initialValue: Value, content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: initialValue)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}

