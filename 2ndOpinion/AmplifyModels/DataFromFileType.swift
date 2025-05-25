// swiftlint:disable all
import Amplify
import Foundation

public enum DataFromFileType: String, EnumPersistable {
  case pdf
  case png
  case jpeg
  case jpg
  case txt
  case docx
}