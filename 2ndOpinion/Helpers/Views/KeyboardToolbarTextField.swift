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
        textField.keyboardType = .decimalPad
        textField.textAlignment = .right
        textField.delegate = context.coordinator
        textField.inputAccessoryView = context.coordinator.createToolbar()
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        if text == "0" || text.isEmpty {
            uiView.text = ""
        } else {
            uiView.text = text
        }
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
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            let allowedCharacters = CharacterSet(charactersIn: "0123456789.,")
            guard string.rangeOfCharacter(from: allowedCharacters.inverted) == nil else { return false }
            
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            let separators = CharacterSet(charactersIn: ".,")
            let components = updatedText.components(separatedBy: separators)
            
            let integerPart = components.first ?? ""
            if integerPart.count > 3 {
                return false
            }
            if components.count == 2 {
                let fractionPart = components[1]
                return fractionPart.count <= 2
            }
            
            if components.count > 2 {
                return false
            }
            
            return true
        }

        func createToolbar() -> UIView {
            let container = UIView()
            container.backgroundColor = .clear
            container.isOpaque = false
            container.translatesAutoresizingMaskIntoConstraints = false
            container.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)

            let button = UIButton(type: .system)
            button.setTitle("Done", for: .normal)
            button.setTitleColor(UIColor(named: "blue43"), for: .normal)
            button.titleLabel?.font = UIFont(name: "bodyLRegular", size: 17)
            button.backgroundColor = UIColor(named: "grey")
            button.layer.cornerRadius = 12
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(named: "grey224")?.cgColor
            button.translatesAutoresizingMaskIntoConstraints = false
            button.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

            container.addSubview(button)

            NSLayoutConstraint.activate([
                button.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor),
                button.trailingAnchor.constraint(equalTo: container.layoutMarginsGuide.trailingAnchor),
                button.topAnchor.constraint(equalTo: container.layoutMarginsGuide.topAnchor),
                button.bottomAnchor.constraint(equalTo: container.layoutMarginsGuide.bottomAnchor),
                button.heightAnchor.constraint(equalToConstant: 44)
            ])

            return container
        }

        @objc func doneTapped() {
            parent.onDone?()
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
