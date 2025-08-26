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
    var onDone: (() -> Void)? = nil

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
            toolbar.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44 + 8)
            
            if #available(iOS 13.0, *) {
                let appearance = UIToolbarAppearance()
                appearance.configureWithTransparentBackground()
                appearance.shadowColor = nil
                toolbar.standardAppearance = appearance
                toolbar.scrollEdgeAppearance = appearance
            } else {
                toolbar.setBackgroundImage(UIImage(), forToolbarPosition: .any, barMetrics: .default)
                toolbar.backgroundColor = .clear
            }
            
            let button = UIButton(type: .system)
            button.setTitle("Done", for: .normal)
            button.setTitleColor(UIColor(named: "blue43"), for: .normal)
            button.titleLabel?.font = UIFont(name: "bodyLRegular", size: 17)
            button.backgroundColor = UIColor(named: "grey")
            button.layer.cornerRadius = 12
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(named: "grey224")?.cgColor
            
            let screenWidth = UIScreen.main.bounds.width
            button.frame = CGRect(x: 0, y: 16, width: screenWidth - 32, height: 44)
            
            button.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
            
            let customButtonItem = UIBarButtonItem(customView: button)
            let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            
            toolbar.items = [spacer, customButtonItem, spacer]
            return toolbar
        }

        @objc func doneTapped() {
            parent.onDone?()
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
