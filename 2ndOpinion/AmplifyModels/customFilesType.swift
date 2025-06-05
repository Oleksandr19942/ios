// swiftlint:disable all
import Amplify
import Foundation

public struct customFilesType: Embeddable {
  var fileId: String?
  var link: String?
  var name: String?
  var thumbnail: String?
  var avatar: String?
  var type: String?
  var kind: CustomFilesTypeKind?
  var informationType: String?
  var structuredInformation: String?
  var description: String?
}