import Foundation
import CryptoKit

struct AIKeyDecryptor {
    func decrypt(encrypted: String, iv: String, authTag: String) -> String {
        guard let keyData = decodeHex(Secrets.mobileEncryptionKey), keyData.count == 32 else {
            return ""
        }

        guard let ivData = Data(base64Encoded: iv),
              let cipherData = Data(base64Encoded: encrypted),
              let tagData = Data(base64Encoded: authTag),
              let nonce = try? AES.GCM.Nonce(data: ivData),
              let sealedBox = try? AES.GCM.SealedBox(nonce: nonce, ciphertext: cipherData, tag: tagData),
              let decrypted = try? AES.GCM.open(sealedBox, using: SymmetricKey(data: keyData)),
              let result = String(data: decrypted, encoding: .utf8) else {
            return ""
        }

        return result
    }

    private func decodeHex(_ hex: String) -> Data? {
        let value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.count.isMultiple(of: 2) else { return nil }

        var data = Data(capacity: value.count / 2)
        var index = value.startIndex
        while index < value.endIndex {
            let next = value.index(index, offsetBy: 2)
            guard let byte = UInt8(value[index..<next], radix: 16) else { return nil }
            data.append(byte)
            index = next
        }
        return data
    }
}
