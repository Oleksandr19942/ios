//
//  Extensions+String.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import SwiftUI

extension String {
    private static let englishBundle: Bundle? = {
        guard let path = Bundle.main.path(forResource: "en", ofType: "lproj") else { return nil }
        return Bundle(path: path)
    }()

    var localized: String {
        guard let englishBundle = Self.englishBundle else {
            return NSLocalizedString(self, comment: "")
        }
        return NSLocalizedString(self, bundle: englishBundle, comment: "")
    }

    func localized(with args: CVarArg...) -> String {
        String(format: self.localized, arguments: args)
    }
    
    func toImage() -> UIImage? {
        if let data = Data(base64Encoded: self, options: .ignoreUnknownCharacters){
            return UIImage(data: data)
        }
        return nil
    }
    
    func formatPhoneNumber() -> String {
          let cleaned = self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
          let maxLength = 10
          let limited = String(cleaned.prefix(maxLength))
          
          let mask = "(XXX) XXX-XXXX"
          var result = ""
          var index = limited.startIndex
          
          for ch in mask where index < limited.endIndex {
              if ch == "X" {
                  result.append(limited[index])
                  index = limited.index(after: index)
              } else {
                  result.append(ch)
              }
          }
          return result
      }

      func isCompletePhoneNumber() -> Bool {
          let cleaned = self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
          return cleaned.count == 10
      }
    
    func limit(_ upper: Int) -> String {
        if self.count > upper {
            return String(self.prefix(upper))
        }
        return self
    }
}

extension String: @retroactive Identifiable {
    public var id: String { self }
}
