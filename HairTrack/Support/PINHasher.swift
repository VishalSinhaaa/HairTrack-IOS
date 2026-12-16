import Foundation
import CryptoKit

func hashPIN(_ pin: String) -> String {
    let digest = SHA256.hash(data: Data(pin.utf8))
    return digest.map { String(format: "%02x", $0) }.joined()
}
