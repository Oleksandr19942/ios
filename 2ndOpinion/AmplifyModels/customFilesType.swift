// swiftlint:disable all
import Amplify
import Foundation

public struct customFilesType: Embeddable {
  var link: String? // origin
  var name: String?
  var thumbnail: String? // 500/500
  var avatar: String? // 100/100
  var type: String?
}
