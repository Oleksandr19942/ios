//
//  KeyboardToolbarTextField.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 13.12.2024.
//

import SwiftUI

struct KeyboardToolbarTextField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var textColor: UIColor = .gray

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.textColor = textColor
        textField.keyboardType = .phonePad
        textField.textAlignment = .right 
        textField.delegate = context.coordinator
        textField.inputAccessoryView = context.coordinator.createToolbar()
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: KeyboardToolbarTextField

        init(_ parent: KeyboardToolbarTextField) {
            self.parent = parent
        }

        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }

        func createToolbar() -> UIToolbar {
            let toolbar = UIToolbar()
            toolbar.sizeToFit()

            let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(dismissKeyboard))
            doneButton.tintColor = UIColor(named: "blue43")

            let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)

            toolbar.items = [spacer, doneButton]
            return toolbar
        }

        @objc func dismissKeyboard() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
