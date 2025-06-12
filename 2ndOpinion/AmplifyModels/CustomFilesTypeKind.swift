// swiftlint:disable all
import Amplify
import Foundation

public enum CustomFilesTypeKind: String, EnumPersistable {
  case media
  case audio
  case document
  case other
}