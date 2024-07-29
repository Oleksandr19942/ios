//  This file was automatically generated and should not be edited.

#if canImport(AWSAPIPlugin)
import Foundation

public protocol GraphQLInputValue {
}

public struct GraphQLVariable {
  let name: String
  
  public init(_ name: String) {
    self.name = name
  }
}

extension GraphQLVariable: GraphQLInputValue {
}

extension JSONEncodable {
  public func evaluate(with variables: [String: JSONEncodable]?) throws -> Any {
    return jsonValue
  }
}

public typealias GraphQLMap = [String: JSONEncodable?]

extension Dictionary where Key == String, Value == JSONEncodable? {
  public var withNilValuesRemoved: Dictionary<String, JSONEncodable> {
    var filtered = Dictionary<String, JSONEncodable>(minimumCapacity: count)
    for (key, value) in self {
      if value != nil {
        filtered[key] = value
      }
    }
    return filtered
  }
}

public protocol GraphQLMapConvertible: JSONEncodable {
  var graphQLMap: GraphQLMap { get }
}

public extension GraphQLMapConvertible {
  var jsonValue: Any {
    return graphQLMap.withNilValuesRemoved.jsonValue
  }
}

public typealias GraphQLID = String

public protocol APISwiftGraphQLOperation: AnyObject {
  
  static var operationString: String { get }
  static var requestString: String { get }
  static var operationIdentifier: String? { get }
  
  var variables: GraphQLMap? { get }
  
  associatedtype Data: GraphQLSelectionSet
}

public extension APISwiftGraphQLOperation {
  static var requestString: String {
    return operationString
  }

  static var operationIdentifier: String? {
    return nil
  }

  var variables: GraphQLMap? {
    return nil
  }
}

public protocol GraphQLQuery: APISwiftGraphQLOperation {}

public protocol GraphQLMutation: APISwiftGraphQLOperation {}

public protocol GraphQLSubscription: APISwiftGraphQLOperation {}

public protocol GraphQLFragment: GraphQLSelectionSet {
  static var possibleTypes: [String] { get }
}

public typealias Snapshot = [String: Any?]

public protocol GraphQLSelectionSet: Decodable {
  static var selections: [GraphQLSelection] { get }
  
  var snapshot: Snapshot { get }
  init(snapshot: Snapshot)
}

extension GraphQLSelectionSet {
    public init(from decoder: Decoder) throws {
        if let jsonObject = try? APISwiftJSONValue(from: decoder) {
            let encoder = JSONEncoder()
            let jsonData = try encoder.encode(jsonObject)
            let decodedDictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as! [String: Any]
            let optionalDictionary = decodedDictionary.mapValues { $0 as Any? }

            self.init(snapshot: optionalDictionary)
        } else {
            self.init(snapshot: [:])
        }
    }
}

enum APISwiftJSONValue: Codable {
    case array([APISwiftJSONValue])
    case boolean(Bool)
    case number(Double)
    case object([String: APISwiftJSONValue])
    case string(String)
    case null
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let value = try? container.decode([String: APISwiftJSONValue].self) {
            self = .object(value)
        } else if let value = try? container.decode([APISwiftJSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .boolean(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else {
            self = .null
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch self {
        case .array(let value):
            try container.encode(value)
        case .boolean(let value):
            try container.encode(value)
        case .number(let value):
            try container.encode(value)
        case .object(let value):
            try container.encode(value)
        case .string(let value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}

public protocol GraphQLSelection {
}

public struct GraphQLField: GraphQLSelection {
  let name: String
  let alias: String?
  let arguments: [String: GraphQLInputValue]?
  
  var responseKey: String {
    return alias ?? name
  }
  
  let type: GraphQLOutputType
  
  public init(_ name: String, alias: String? = nil, arguments: [String: GraphQLInputValue]? = nil, type: GraphQLOutputType) {
    self.name = name
    self.alias = alias
    
    self.arguments = arguments
    
    self.type = type
  }
}

public indirect enum GraphQLOutputType {
  case scalar(JSONDecodable.Type)
  case object([GraphQLSelection])
  case nonNull(GraphQLOutputType)
  case list(GraphQLOutputType)
  
  var namedType: GraphQLOutputType {
    switch self {
    case .nonNull(let innerType), .list(let innerType):
      return innerType.namedType
    case .scalar, .object:
      return self
    }
  }
}

public struct GraphQLBooleanCondition: GraphQLSelection {
  let variableName: String
  let inverted: Bool
  let selections: [GraphQLSelection]
  
  public init(variableName: String, inverted: Bool, selections: [GraphQLSelection]) {
    self.variableName = variableName
    self.inverted = inverted;
    self.selections = selections;
  }
}

public struct GraphQLTypeCondition: GraphQLSelection {
  let possibleTypes: [String]
  let selections: [GraphQLSelection]
  
  public init(possibleTypes: [String], selections: [GraphQLSelection]) {
    self.possibleTypes = possibleTypes
    self.selections = selections;
  }
}

public struct GraphQLFragmentSpread: GraphQLSelection {
  let fragment: GraphQLFragment.Type
  
  public init(_ fragment: GraphQLFragment.Type) {
    self.fragment = fragment
  }
}

public struct GraphQLTypeCase: GraphQLSelection {
  let variants: [String: [GraphQLSelection]]
  let `default`: [GraphQLSelection]
  
  public init(variants: [String: [GraphQLSelection]], default: [GraphQLSelection]) {
    self.variants = variants
    self.default = `default`;
  }
}

public typealias JSONObject = [String: Any]

public protocol JSONDecodable {
  init(jsonValue value: Any) throws
}

public protocol JSONEncodable: GraphQLInputValue {
  var jsonValue: Any { get }
}

public enum JSONDecodingError: Error, LocalizedError {
  case missingValue
  case nullValue
  case wrongType
  case couldNotConvert(value: Any, to: Any.Type)
  
  public var errorDescription: String? {
    switch self {
    case .missingValue:
      return "Missing value"
    case .nullValue:
      return "Unexpected null value"
    case .wrongType:
      return "Wrong type"
    case .couldNotConvert(let value, let expectedType):
      return "Could not convert \"\(value)\" to \(expectedType)"
    }
  }
}

extension String: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let string = value as? String else {
      throw JSONDecodingError.couldNotConvert(value: value, to: String.self)
    }
    self = string
  }

  public var jsonValue: Any {
    return self
  }
}

extension Int: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let number = value as? NSNumber else {
      throw JSONDecodingError.couldNotConvert(value: value, to: Int.self)
    }
    self = number.intValue
  }

  public var jsonValue: Any {
    return self
  }
}

extension Float: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let number = value as? NSNumber else {
      throw JSONDecodingError.couldNotConvert(value: value, to: Float.self)
    }
    self = number.floatValue
  }

  public var jsonValue: Any {
    return self
  }
}

extension Double: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let number = value as? NSNumber else {
      throw JSONDecodingError.couldNotConvert(value: value, to: Double.self)
    }
    self = number.doubleValue
  }

  public var jsonValue: Any {
    return self
  }
}

extension Bool: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let bool = value as? Bool else {
        throw JSONDecodingError.couldNotConvert(value: value, to: Bool.self)
    }
    self = bool
  }

  public var jsonValue: Any {
    return self
  }
}

extension RawRepresentable where RawValue: JSONDecodable {
  public init(jsonValue value: Any) throws {
    let rawValue = try RawValue(jsonValue: value)
    if let tempSelf = Self(rawValue: rawValue) {
      self = tempSelf
    } else {
      throw JSONDecodingError.couldNotConvert(value: value, to: Self.self)
    }
  }
}

extension RawRepresentable where RawValue: JSONEncodable {
  public var jsonValue: Any {
    return rawValue.jsonValue
  }
}

extension Optional where Wrapped: JSONDecodable {
  public init(jsonValue value: Any) throws {
    if value is NSNull {
      self = .none
    } else {
      self = .some(try Wrapped(jsonValue: value))
    }
  }
}

extension Optional: JSONEncodable {
  public var jsonValue: Any {
    switch self {
    case .none:
      return NSNull()
    case .some(let wrapped as JSONEncodable):
      return wrapped.jsonValue
    default:
      fatalError("Optional is only JSONEncodable if Wrapped is")
    }
  }
}

extension Dictionary: JSONEncodable {
  public var jsonValue: Any {
    return jsonObject
  }
  
  public var jsonObject: JSONObject {
    var jsonObject = JSONObject(minimumCapacity: count)
    for (key, value) in self {
      if case let (key as String, value as JSONEncodable) = (key, value) {
        jsonObject[key] = value.jsonValue
      } else {
        fatalError("Dictionary is only JSONEncodable if Value is (and if Key is String)")
      }
    }
    return jsonObject
  }
}

extension Array: JSONEncodable {
  public var jsonValue: Any {
    return map() { element -> (Any) in
      if case let element as JSONEncodable = element {
        return element.jsonValue
      } else {
        fatalError("Array is only JSONEncodable if Element is")
      }
    }
  }
}

extension URL: JSONDecodable, JSONEncodable {
  public init(jsonValue value: Any) throws {
    guard let string = value as? String else {
      throw JSONDecodingError.couldNotConvert(value: value, to: URL.self)
    }
    self.init(string: string)!
  }

  public var jsonValue: Any {
    return self.absoluteString
  }
}

extension Dictionary {
  static func += (lhs: inout Dictionary, rhs: Dictionary) {
    lhs.merge(rhs) { (_, new) in new }
  }
}

#elseif canImport(AWSAppSync)
import AWSAppSync
#endif

public struct ModelAppleHealthConditionInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelAppleHealthConditionInput?]? = nil, appleHealthUserId: ModelIDInput? = nil, createdAt: ModelStringInput? = nil, data: ModelStringInput? = nil, not: ModelAppleHealthConditionInput? = nil, or: [ModelAppleHealthConditionInput?]? = nil, updatedAt: ModelStringInput? = nil) {
    graphQLMap = ["and": and, "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "not": not, "or": or, "updatedAt": updatedAt]
  }

  public var and: [ModelAppleHealthConditionInput?]? {
    get {
      return graphQLMap["and"] as! [ModelAppleHealthConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var appleHealthUserId: ModelIDInput? {
    get {
      return graphQLMap["appleHealthUserId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "appleHealthUserId")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var data: ModelStringInput? {
    get {
      return graphQLMap["data"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "data")
    }
  }

  public var not: ModelAppleHealthConditionInput? {
    get {
      return graphQLMap["not"] as! ModelAppleHealthConditionInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelAppleHealthConditionInput?]? {
    get {
      return graphQLMap["or"] as! [ModelAppleHealthConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelIDInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(attributeExists: Bool? = nil, attributeType: ModelAttributeTypes? = nil, beginsWith: GraphQLID? = nil, between: [GraphQLID?]? = nil, contains: GraphQLID? = nil, eq: GraphQLID? = nil, ge: GraphQLID? = nil, gt: GraphQLID? = nil, le: GraphQLID? = nil, lt: GraphQLID? = nil, ne: GraphQLID? = nil, notContains: GraphQLID? = nil, size: ModelSizeInput? = nil) {
    graphQLMap = ["attributeExists": attributeExists, "attributeType": attributeType, "beginsWith": beginsWith, "between": between, "contains": contains, "eq": eq, "ge": ge, "gt": gt, "le": le, "lt": lt, "ne": ne, "notContains": notContains, "size": size]
  }

  public var attributeExists: Bool? {
    get {
      return graphQLMap["attributeExists"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeExists")
    }
  }

  public var attributeType: ModelAttributeTypes? {
    get {
      return graphQLMap["attributeType"] as! ModelAttributeTypes?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeType")
    }
  }

  public var beginsWith: GraphQLID? {
    get {
      return graphQLMap["beginsWith"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "beginsWith")
    }
  }

  public var between: [GraphQLID?]? {
    get {
      return graphQLMap["between"] as! [GraphQLID?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "between")
    }
  }

  public var contains: GraphQLID? {
    get {
      return graphQLMap["contains"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "contains")
    }
  }

  public var eq: GraphQLID? {
    get {
      return graphQLMap["eq"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ge: GraphQLID? {
    get {
      return graphQLMap["ge"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ge")
    }
  }

  public var gt: GraphQLID? {
    get {
      return graphQLMap["gt"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gt")
    }
  }

  public var le: GraphQLID? {
    get {
      return graphQLMap["le"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "le")
    }
  }

  public var lt: GraphQLID? {
    get {
      return graphQLMap["lt"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lt")
    }
  }

  public var ne: GraphQLID? {
    get {
      return graphQLMap["ne"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }

  public var notContains: GraphQLID? {
    get {
      return graphQLMap["notContains"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notContains")
    }
  }

  public var size: ModelSizeInput? {
    get {
      return graphQLMap["size"] as! ModelSizeInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "size")
    }
  }
}

public enum ModelAttributeTypes: RawRepresentable, Equatable, JSONDecodable, JSONEncodable {
  public typealias RawValue = String
  case null
  case binary
  case binarySet
  case bool
  case list
  case map
  case number
  case numberSet
  case string
  case stringSet
  /// Auto generated constant for unknown enum values
  case unknown(RawValue)

  public init?(rawValue: RawValue) {
    switch rawValue {
      case "_null": self = .null
      case "binary": self = .binary
      case "binarySet": self = .binarySet
      case "bool": self = .bool
      case "list": self = .list
      case "map": self = .map
      case "number": self = .number
      case "numberSet": self = .numberSet
      case "string": self = .string
      case "stringSet": self = .stringSet
      default: self = .unknown(rawValue)
    }
  }

  public var rawValue: RawValue {
    switch self {
      case .null: return "_null"
      case .binary: return "binary"
      case .binarySet: return "binarySet"
      case .bool: return "bool"
      case .list: return "list"
      case .map: return "map"
      case .number: return "number"
      case .numberSet: return "numberSet"
      case .string: return "string"
      case .stringSet: return "stringSet"
      case .unknown(let value): return value
    }
  }

  public static func == (lhs: ModelAttributeTypes, rhs: ModelAttributeTypes) -> Bool {
    switch (lhs, rhs) {
      case (.null, .null): return true
      case (.binary, .binary): return true
      case (.binarySet, .binarySet): return true
      case (.bool, .bool): return true
      case (.list, .list): return true
      case (.map, .map): return true
      case (.number, .number): return true
      case (.numberSet, .numberSet): return true
      case (.string, .string): return true
      case (.stringSet, .stringSet): return true
      case (.unknown(let lhsValue), .unknown(let rhsValue)): return lhsValue == rhsValue
      default: return false
    }
  }
}

public struct ModelSizeInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(between: [Int?]? = nil, eq: Int? = nil, ge: Int? = nil, gt: Int? = nil, le: Int? = nil, lt: Int? = nil, ne: Int? = nil) {
    graphQLMap = ["between": between, "eq": eq, "ge": ge, "gt": gt, "le": le, "lt": lt, "ne": ne]
  }

  public var between: [Int?]? {
    get {
      return graphQLMap["between"] as! [Int?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "between")
    }
  }

  public var eq: Int? {
    get {
      return graphQLMap["eq"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ge: Int? {
    get {
      return graphQLMap["ge"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ge")
    }
  }

  public var gt: Int? {
    get {
      return graphQLMap["gt"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gt")
    }
  }

  public var le: Int? {
    get {
      return graphQLMap["le"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "le")
    }
  }

  public var lt: Int? {
    get {
      return graphQLMap["lt"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lt")
    }
  }

  public var ne: Int? {
    get {
      return graphQLMap["ne"] as! Int?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }
}

public struct ModelStringInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(attributeExists: Bool? = nil, attributeType: ModelAttributeTypes? = nil, beginsWith: String? = nil, between: [String?]? = nil, contains: String? = nil, eq: String? = nil, ge: String? = nil, gt: String? = nil, le: String? = nil, lt: String? = nil, ne: String? = nil, notContains: String? = nil, size: ModelSizeInput? = nil) {
    graphQLMap = ["attributeExists": attributeExists, "attributeType": attributeType, "beginsWith": beginsWith, "between": between, "contains": contains, "eq": eq, "ge": ge, "gt": gt, "le": le, "lt": lt, "ne": ne, "notContains": notContains, "size": size]
  }

  public var attributeExists: Bool? {
    get {
      return graphQLMap["attributeExists"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeExists")
    }
  }

  public var attributeType: ModelAttributeTypes? {
    get {
      return graphQLMap["attributeType"] as! ModelAttributeTypes?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeType")
    }
  }

  public var beginsWith: String? {
    get {
      return graphQLMap["beginsWith"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "beginsWith")
    }
  }

  public var between: [String?]? {
    get {
      return graphQLMap["between"] as! [String?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "between")
    }
  }

  public var contains: String? {
    get {
      return graphQLMap["contains"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "contains")
    }
  }

  public var eq: String? {
    get {
      return graphQLMap["eq"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ge: String? {
    get {
      return graphQLMap["ge"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ge")
    }
  }

  public var gt: String? {
    get {
      return graphQLMap["gt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gt")
    }
  }

  public var le: String? {
    get {
      return graphQLMap["le"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "le")
    }
  }

  public var lt: String? {
    get {
      return graphQLMap["lt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lt")
    }
  }

  public var ne: String? {
    get {
      return graphQLMap["ne"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }

  public var notContains: String? {
    get {
      return graphQLMap["notContains"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notContains")
    }
  }

  public var size: ModelSizeInput? {
    get {
      return graphQLMap["size"] as! ModelSizeInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "size")
    }
  }
}

public struct CreateAppleHealthInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID? = nil) {
    graphQLMap = ["appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id]
  }

  public var appleHealthUserId: GraphQLID? {
    get {
      return graphQLMap["appleHealthUserId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "appleHealthUserId")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var data: String? {
    get {
      return graphQLMap["data"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "data")
    }
  }

  public var id: GraphQLID? {
    get {
      return graphQLMap["id"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct ModelChatConditionInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelChatConditionInput?]? = nil, createdAt: ModelStringInput? = nil, not: ModelChatConditionInput? = nil, or: [ModelChatConditionInput?]? = nil, topic: ModelStringInput? = nil, updatedAt: ModelStringInput? = nil, userChatsId: ModelIDInput? = nil) {
    graphQLMap = ["and": and, "createdAt": createdAt, "not": not, "or": or, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId]
  }

  public var and: [ModelChatConditionInput?]? {
    get {
      return graphQLMap["and"] as! [ModelChatConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var not: ModelChatConditionInput? {
    get {
      return graphQLMap["not"] as! ModelChatConditionInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelChatConditionInput?]? {
    get {
      return graphQLMap["or"] as! [ModelChatConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var topic: ModelStringInput? {
    get {
      return graphQLMap["topic"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "topic")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }

  public var userChatsId: ModelIDInput? {
    get {
      return graphQLMap["userChatsId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userChatsId")
    }
  }
}

public struct CreateChatInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(createdAt: String? = nil, id: GraphQLID? = nil, topic: String? = nil, userChatsId: GraphQLID? = nil) {
    graphQLMap = ["createdAt": createdAt, "id": id, "topic": topic, "userChatsId": userChatsId]
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: GraphQLID? {
    get {
      return graphQLMap["id"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var topic: String? {
    get {
      return graphQLMap["topic"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "topic")
    }
  }

  public var userChatsId: GraphQLID? {
    get {
      return graphQLMap["userChatsId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userChatsId")
    }
  }
}

public struct ModelChatMessageConditionInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelChatMessageConditionInput?]? = nil, chatMessagesId: ModelIDInput? = nil, content: ModelStringInput? = nil, createdAt: ModelStringInput? = nil, isSave: ModelBooleanInput? = nil, isUser: ModelBooleanInput? = nil, not: ModelChatMessageConditionInput? = nil, or: [ModelChatMessageConditionInput?]? = nil, text: ModelStringInput? = nil, updatedAt: ModelStringInput? = nil) {
    graphQLMap = ["and": and, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "isSave": isSave, "isUser": isUser, "not": not, "or": or, "text": text, "updatedAt": updatedAt]
  }

  public var and: [ModelChatMessageConditionInput?]? {
    get {
      return graphQLMap["and"] as! [ModelChatMessageConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var chatMessagesId: ModelIDInput? {
    get {
      return graphQLMap["chatMessagesId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "chatMessagesId")
    }
  }

  public var content: ModelStringInput? {
    get {
      return graphQLMap["content"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "content")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var isSave: ModelBooleanInput? {
    get {
      return graphQLMap["isSave"] as! ModelBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isSave")
    }
  }

  public var isUser: ModelBooleanInput? {
    get {
      return graphQLMap["isUser"] as! ModelBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isUser")
    }
  }

  public var not: ModelChatMessageConditionInput? {
    get {
      return graphQLMap["not"] as! ModelChatMessageConditionInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelChatMessageConditionInput?]? {
    get {
      return graphQLMap["or"] as! [ModelChatMessageConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var text: ModelStringInput? {
    get {
      return graphQLMap["text"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "text")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelBooleanInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(attributeExists: Bool? = nil, attributeType: ModelAttributeTypes? = nil, eq: Bool? = nil, ne: Bool? = nil) {
    graphQLMap = ["attributeExists": attributeExists, "attributeType": attributeType, "eq": eq, "ne": ne]
  }

  public var attributeExists: Bool? {
    get {
      return graphQLMap["attributeExists"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeExists")
    }
  }

  public var attributeType: ModelAttributeTypes? {
    get {
      return graphQLMap["attributeType"] as! ModelAttributeTypes?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "attributeType")
    }
  }

  public var eq: Bool? {
    get {
      return graphQLMap["eq"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ne: Bool? {
    get {
      return graphQLMap["ne"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }
}

public struct CreateChatMessageInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID? = nil, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil) {
    graphQLMap = ["chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text]
  }

  public var chatMessagesId: GraphQLID? {
    get {
      return graphQLMap["chatMessagesId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "chatMessagesId")
    }
  }

  public var content: String? {
    get {
      return graphQLMap["content"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "content")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: GraphQLID? {
    get {
      return graphQLMap["id"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var isSave: Bool? {
    get {
      return graphQLMap["isSave"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isSave")
    }
  }

  public var isUser: Bool? {
    get {
      return graphQLMap["isUser"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isUser")
    }
  }

  public var text: String? {
    get {
      return graphQLMap["text"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "text")
    }
  }
}

public struct ModelUserConditionInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(ageGroup: ModelStringInput? = nil, and: [ModelUserConditionInput?]? = nil, avatar: ModelStringInput? = nil, createdAt: ModelStringInput? = nil, email: ModelStringInput? = nil, firstName: ModelStringInput? = nil, gender: ModelStringInput? = nil, lastName: ModelStringInput? = nil, not: ModelUserConditionInput? = nil, or: [ModelUserConditionInput?]? = nil, updatedAt: ModelStringInput? = nil, userAppleHealthId: ModelIDInput? = nil) {
    graphQLMap = ["ageGroup": ageGroup, "and": and, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "lastName": lastName, "not": not, "or": or, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId]
  }

  public var ageGroup: ModelStringInput? {
    get {
      return graphQLMap["ageGroup"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ageGroup")
    }
  }

  public var and: [ModelUserConditionInput?]? {
    get {
      return graphQLMap["and"] as! [ModelUserConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var avatar: ModelStringInput? {
    get {
      return graphQLMap["avatar"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "avatar")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var email: ModelStringInput? {
    get {
      return graphQLMap["email"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "email")
    }
  }

  public var firstName: ModelStringInput? {
    get {
      return graphQLMap["firstName"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "firstName")
    }
  }

  public var gender: ModelStringInput? {
    get {
      return graphQLMap["gender"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gender")
    }
  }

  public var lastName: ModelStringInput? {
    get {
      return graphQLMap["lastName"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lastName")
    }
  }

  public var not: ModelUserConditionInput? {
    get {
      return graphQLMap["not"] as! ModelUserConditionInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelUserConditionInput?]? {
    get {
      return graphQLMap["or"] as! [ModelUserConditionInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }

  public var userAppleHealthId: ModelIDInput? {
    get {
      return graphQLMap["userAppleHealthId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userAppleHealthId")
    }
  }
}

public struct CreateUserInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID? = nil, lastName: String? = nil, userAppleHealthId: GraphQLID? = nil) {
    graphQLMap = ["ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "userAppleHealthId": userAppleHealthId]
  }

  public var ageGroup: String? {
    get {
      return graphQLMap["ageGroup"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ageGroup")
    }
  }

  public var avatar: String? {
    get {
      return graphQLMap["avatar"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "avatar")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var email: String? {
    get {
      return graphQLMap["email"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "email")
    }
  }

  public var firstName: String? {
    get {
      return graphQLMap["firstName"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "firstName")
    }
  }

  public var gender: String? {
    get {
      return graphQLMap["gender"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gender")
    }
  }

  public var id: GraphQLID? {
    get {
      return graphQLMap["id"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var lastName: String? {
    get {
      return graphQLMap["lastName"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lastName")
    }
  }

  public var userAppleHealthId: GraphQLID? {
    get {
      return graphQLMap["userAppleHealthId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userAppleHealthId")
    }
  }
}

public struct DeleteAppleHealthInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(id: GraphQLID) {
    graphQLMap = ["id": id]
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct DeleteChatInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(id: GraphQLID) {
    graphQLMap = ["id": id]
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct DeleteChatMessageInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(id: GraphQLID) {
    graphQLMap = ["id": id]
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct DeleteUserInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(id: GraphQLID) {
    graphQLMap = ["id": id]
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct UpdateAppleHealthInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID) {
    graphQLMap = ["appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id]
  }

  public var appleHealthUserId: GraphQLID? {
    get {
      return graphQLMap["appleHealthUserId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "appleHealthUserId")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var data: String? {
    get {
      return graphQLMap["data"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "data")
    }
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }
}

public struct UpdateChatInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, userChatsId: GraphQLID? = nil) {
    graphQLMap = ["createdAt": createdAt, "id": id, "topic": topic, "userChatsId": userChatsId]
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var topic: String? {
    get {
      return graphQLMap["topic"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "topic")
    }
  }

  public var userChatsId: GraphQLID? {
    get {
      return graphQLMap["userChatsId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userChatsId")
    }
  }
}

public struct UpdateChatMessageInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil) {
    graphQLMap = ["chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text]
  }

  public var chatMessagesId: GraphQLID? {
    get {
      return graphQLMap["chatMessagesId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "chatMessagesId")
    }
  }

  public var content: String? {
    get {
      return graphQLMap["content"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "content")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var isSave: Bool? {
    get {
      return graphQLMap["isSave"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isSave")
    }
  }

  public var isUser: Bool? {
    get {
      return graphQLMap["isUser"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isUser")
    }
  }

  public var text: String? {
    get {
      return graphQLMap["text"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "text")
    }
  }
}

public struct UpdateUserInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, userAppleHealthId: GraphQLID? = nil) {
    graphQLMap = ["ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "userAppleHealthId": userAppleHealthId]
  }

  public var ageGroup: String? {
    get {
      return graphQLMap["ageGroup"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ageGroup")
    }
  }

  public var avatar: String? {
    get {
      return graphQLMap["avatar"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "avatar")
    }
  }

  public var createdAt: String? {
    get {
      return graphQLMap["createdAt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var email: String? {
    get {
      return graphQLMap["email"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "email")
    }
  }

  public var firstName: String? {
    get {
      return graphQLMap["firstName"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "firstName")
    }
  }

  public var gender: String? {
    get {
      return graphQLMap["gender"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gender")
    }
  }

  public var id: GraphQLID {
    get {
      return graphQLMap["id"] as! GraphQLID
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var lastName: String? {
    get {
      return graphQLMap["lastName"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lastName")
    }
  }

  public var userAppleHealthId: GraphQLID? {
    get {
      return graphQLMap["userAppleHealthId"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userAppleHealthId")
    }
  }
}

public struct ModelAppleHealthFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelAppleHealthFilterInput?]? = nil, appleHealthUserId: ModelIDInput? = nil, createdAt: ModelStringInput? = nil, data: ModelStringInput? = nil, id: ModelIDInput? = nil, not: ModelAppleHealthFilterInput? = nil, or: [ModelAppleHealthFilterInput?]? = nil, updatedAt: ModelStringInput? = nil) {
    graphQLMap = ["and": and, "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "not": not, "or": or, "updatedAt": updatedAt]
  }

  public var and: [ModelAppleHealthFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelAppleHealthFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var appleHealthUserId: ModelIDInput? {
    get {
      return graphQLMap["appleHealthUserId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "appleHealthUserId")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var data: ModelStringInput? {
    get {
      return graphQLMap["data"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "data")
    }
  }

  public var id: ModelIDInput? {
    get {
      return graphQLMap["id"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var not: ModelAppleHealthFilterInput? {
    get {
      return graphQLMap["not"] as! ModelAppleHealthFilterInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelAppleHealthFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelAppleHealthFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelChatMessageFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelChatMessageFilterInput?]? = nil, chatMessagesId: ModelIDInput? = nil, content: ModelStringInput? = nil, createdAt: ModelStringInput? = nil, id: ModelIDInput? = nil, isSave: ModelBooleanInput? = nil, isUser: ModelBooleanInput? = nil, not: ModelChatMessageFilterInput? = nil, or: [ModelChatMessageFilterInput?]? = nil, text: ModelStringInput? = nil, updatedAt: ModelStringInput? = nil) {
    graphQLMap = ["and": and, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "not": not, "or": or, "text": text, "updatedAt": updatedAt]
  }

  public var and: [ModelChatMessageFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelChatMessageFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var chatMessagesId: ModelIDInput? {
    get {
      return graphQLMap["chatMessagesId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "chatMessagesId")
    }
  }

  public var content: ModelStringInput? {
    get {
      return graphQLMap["content"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "content")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: ModelIDInput? {
    get {
      return graphQLMap["id"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var isSave: ModelBooleanInput? {
    get {
      return graphQLMap["isSave"] as! ModelBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isSave")
    }
  }

  public var isUser: ModelBooleanInput? {
    get {
      return graphQLMap["isUser"] as! ModelBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isUser")
    }
  }

  public var not: ModelChatMessageFilterInput? {
    get {
      return graphQLMap["not"] as! ModelChatMessageFilterInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelChatMessageFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelChatMessageFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var text: ModelStringInput? {
    get {
      return graphQLMap["text"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "text")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelChatFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelChatFilterInput?]? = nil, createdAt: ModelStringInput? = nil, id: ModelIDInput? = nil, not: ModelChatFilterInput? = nil, or: [ModelChatFilterInput?]? = nil, topic: ModelStringInput? = nil, updatedAt: ModelStringInput? = nil, userChatsId: ModelIDInput? = nil) {
    graphQLMap = ["and": and, "createdAt": createdAt, "id": id, "not": not, "or": or, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId]
  }

  public var and: [ModelChatFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelChatFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: ModelIDInput? {
    get {
      return graphQLMap["id"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var not: ModelChatFilterInput? {
    get {
      return graphQLMap["not"] as! ModelChatFilterInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelChatFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelChatFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var topic: ModelStringInput? {
    get {
      return graphQLMap["topic"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "topic")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }

  public var userChatsId: ModelIDInput? {
    get {
      return graphQLMap["userChatsId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userChatsId")
    }
  }
}

public struct ModelUserFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(ageGroup: ModelStringInput? = nil, and: [ModelUserFilterInput?]? = nil, avatar: ModelStringInput? = nil, createdAt: ModelStringInput? = nil, email: ModelStringInput? = nil, firstName: ModelStringInput? = nil, gender: ModelStringInput? = nil, id: ModelIDInput? = nil, lastName: ModelStringInput? = nil, not: ModelUserFilterInput? = nil, or: [ModelUserFilterInput?]? = nil, updatedAt: ModelStringInput? = nil, userAppleHealthId: ModelIDInput? = nil) {
    graphQLMap = ["ageGroup": ageGroup, "and": and, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "not": not, "or": or, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId]
  }

  public var ageGroup: ModelStringInput? {
    get {
      return graphQLMap["ageGroup"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ageGroup")
    }
  }

  public var and: [ModelUserFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelUserFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var avatar: ModelStringInput? {
    get {
      return graphQLMap["avatar"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "avatar")
    }
  }

  public var createdAt: ModelStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var email: ModelStringInput? {
    get {
      return graphQLMap["email"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "email")
    }
  }

  public var firstName: ModelStringInput? {
    get {
      return graphQLMap["firstName"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "firstName")
    }
  }

  public var gender: ModelStringInput? {
    get {
      return graphQLMap["gender"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gender")
    }
  }

  public var id: ModelIDInput? {
    get {
      return graphQLMap["id"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var lastName: ModelStringInput? {
    get {
      return graphQLMap["lastName"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lastName")
    }
  }

  public var not: ModelUserFilterInput? {
    get {
      return graphQLMap["not"] as! ModelUserFilterInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "not")
    }
  }

  public var or: [ModelUserFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelUserFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }

  public var userAppleHealthId: ModelIDInput? {
    get {
      return graphQLMap["userAppleHealthId"] as! ModelIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userAppleHealthId")
    }
  }
}

public struct ModelSubscriptionAppleHealthFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelSubscriptionAppleHealthFilterInput?]? = nil, appleHealthUserId: ModelSubscriptionIDInput? = nil, createdAt: ModelSubscriptionStringInput? = nil, data: ModelSubscriptionStringInput? = nil, id: ModelSubscriptionIDInput? = nil, or: [ModelSubscriptionAppleHealthFilterInput?]? = nil, updatedAt: ModelSubscriptionStringInput? = nil) {
    graphQLMap = ["and": and, "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "or": or, "updatedAt": updatedAt]
  }

  public var and: [ModelSubscriptionAppleHealthFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelSubscriptionAppleHealthFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var appleHealthUserId: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["appleHealthUserId"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "appleHealthUserId")
    }
  }

  public var createdAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var data: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["data"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "data")
    }
  }

  public var id: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["id"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var or: [ModelSubscriptionAppleHealthFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelSubscriptionAppleHealthFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelSubscriptionIDInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(beginsWith: GraphQLID? = nil, between: [GraphQLID?]? = nil, contains: GraphQLID? = nil, eq: GraphQLID? = nil, ge: GraphQLID? = nil, gt: GraphQLID? = nil, `in`: [GraphQLID?]? = nil, le: GraphQLID? = nil, lt: GraphQLID? = nil, ne: GraphQLID? = nil, notContains: GraphQLID? = nil, notIn: [GraphQLID?]? = nil) {
    graphQLMap = ["beginsWith": beginsWith, "between": between, "contains": contains, "eq": eq, "ge": ge, "gt": gt, "in": `in`, "le": le, "lt": lt, "ne": ne, "notContains": notContains, "notIn": notIn]
  }

  public var beginsWith: GraphQLID? {
    get {
      return graphQLMap["beginsWith"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "beginsWith")
    }
  }

  public var between: [GraphQLID?]? {
    get {
      return graphQLMap["between"] as! [GraphQLID?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "between")
    }
  }

  public var contains: GraphQLID? {
    get {
      return graphQLMap["contains"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "contains")
    }
  }

  public var eq: GraphQLID? {
    get {
      return graphQLMap["eq"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ge: GraphQLID? {
    get {
      return graphQLMap["ge"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ge")
    }
  }

  public var gt: GraphQLID? {
    get {
      return graphQLMap["gt"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gt")
    }
  }

  public var `in`: [GraphQLID?]? {
    get {
      return graphQLMap["in"] as! [GraphQLID?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "in")
    }
  }

  public var le: GraphQLID? {
    get {
      return graphQLMap["le"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "le")
    }
  }

  public var lt: GraphQLID? {
    get {
      return graphQLMap["lt"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lt")
    }
  }

  public var ne: GraphQLID? {
    get {
      return graphQLMap["ne"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }

  public var notContains: GraphQLID? {
    get {
      return graphQLMap["notContains"] as! GraphQLID?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notContains")
    }
  }

  public var notIn: [GraphQLID?]? {
    get {
      return graphQLMap["notIn"] as! [GraphQLID?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notIn")
    }
  }
}

public struct ModelSubscriptionStringInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(beginsWith: String? = nil, between: [String?]? = nil, contains: String? = nil, eq: String? = nil, ge: String? = nil, gt: String? = nil, `in`: [String?]? = nil, le: String? = nil, lt: String? = nil, ne: String? = nil, notContains: String? = nil, notIn: [String?]? = nil) {
    graphQLMap = ["beginsWith": beginsWith, "between": between, "contains": contains, "eq": eq, "ge": ge, "gt": gt, "in": `in`, "le": le, "lt": lt, "ne": ne, "notContains": notContains, "notIn": notIn]
  }

  public var beginsWith: String? {
    get {
      return graphQLMap["beginsWith"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "beginsWith")
    }
  }

  public var between: [String?]? {
    get {
      return graphQLMap["between"] as! [String?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "between")
    }
  }

  public var contains: String? {
    get {
      return graphQLMap["contains"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "contains")
    }
  }

  public var eq: String? {
    get {
      return graphQLMap["eq"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ge: String? {
    get {
      return graphQLMap["ge"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ge")
    }
  }

  public var gt: String? {
    get {
      return graphQLMap["gt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gt")
    }
  }

  public var `in`: [String?]? {
    get {
      return graphQLMap["in"] as! [String?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "in")
    }
  }

  public var le: String? {
    get {
      return graphQLMap["le"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "le")
    }
  }

  public var lt: String? {
    get {
      return graphQLMap["lt"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lt")
    }
  }

  public var ne: String? {
    get {
      return graphQLMap["ne"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }

  public var notContains: String? {
    get {
      return graphQLMap["notContains"] as! String?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notContains")
    }
  }

  public var notIn: [String?]? {
    get {
      return graphQLMap["notIn"] as! [String?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "notIn")
    }
  }
}

public struct ModelSubscriptionChatFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelSubscriptionChatFilterInput?]? = nil, chatMessagesId: ModelSubscriptionIDInput? = nil, createdAt: ModelSubscriptionStringInput? = nil, id: ModelSubscriptionIDInput? = nil, or: [ModelSubscriptionChatFilterInput?]? = nil, topic: ModelSubscriptionStringInput? = nil, updatedAt: ModelSubscriptionStringInput? = nil) {
    graphQLMap = ["and": and, "chatMessagesId": chatMessagesId, "createdAt": createdAt, "id": id, "or": or, "topic": topic, "updatedAt": updatedAt]
  }

  public var and: [ModelSubscriptionChatFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelSubscriptionChatFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var chatMessagesId: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["chatMessagesId"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "chatMessagesId")
    }
  }

  public var createdAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["id"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var or: [ModelSubscriptionChatFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelSubscriptionChatFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var topic: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["topic"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "topic")
    }
  }

  public var updatedAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelSubscriptionChatMessageFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(and: [ModelSubscriptionChatMessageFilterInput?]? = nil, content: ModelSubscriptionStringInput? = nil, createdAt: ModelSubscriptionStringInput? = nil, id: ModelSubscriptionIDInput? = nil, isSave: ModelSubscriptionBooleanInput? = nil, isUser: ModelSubscriptionBooleanInput? = nil, or: [ModelSubscriptionChatMessageFilterInput?]? = nil, text: ModelSubscriptionStringInput? = nil, updatedAt: ModelSubscriptionStringInput? = nil) {
    graphQLMap = ["and": and, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "or": or, "text": text, "updatedAt": updatedAt]
  }

  public var and: [ModelSubscriptionChatMessageFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelSubscriptionChatMessageFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var content: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["content"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "content")
    }
  }

  public var createdAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var id: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["id"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var isSave: ModelSubscriptionBooleanInput? {
    get {
      return graphQLMap["isSave"] as! ModelSubscriptionBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isSave")
    }
  }

  public var isUser: ModelSubscriptionBooleanInput? {
    get {
      return graphQLMap["isUser"] as! ModelSubscriptionBooleanInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "isUser")
    }
  }

  public var or: [ModelSubscriptionChatMessageFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelSubscriptionChatMessageFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var text: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["text"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "text")
    }
  }

  public var updatedAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }
}

public struct ModelSubscriptionBooleanInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(eq: Bool? = nil, ne: Bool? = nil) {
    graphQLMap = ["eq": eq, "ne": ne]
  }

  public var eq: Bool? {
    get {
      return graphQLMap["eq"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "eq")
    }
  }

  public var ne: Bool? {
    get {
      return graphQLMap["ne"] as! Bool?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ne")
    }
  }
}

public struct ModelSubscriptionUserFilterInput: GraphQLMapConvertible {
  public var graphQLMap: GraphQLMap

  public init(ageGroup: ModelSubscriptionStringInput? = nil, and: [ModelSubscriptionUserFilterInput?]? = nil, avatar: ModelSubscriptionStringInput? = nil, createdAt: ModelSubscriptionStringInput? = nil, email: ModelSubscriptionStringInput? = nil, firstName: ModelSubscriptionStringInput? = nil, gender: ModelSubscriptionStringInput? = nil, id: ModelSubscriptionIDInput? = nil, lastName: ModelSubscriptionStringInput? = nil, or: [ModelSubscriptionUserFilterInput?]? = nil, updatedAt: ModelSubscriptionStringInput? = nil, userAppleHealthId: ModelSubscriptionIDInput? = nil, userChatsId: ModelSubscriptionIDInput? = nil) {
    graphQLMap = ["ageGroup": ageGroup, "and": and, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "or": or, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId, "userChatsId": userChatsId]
  }

  public var ageGroup: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["ageGroup"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "ageGroup")
    }
  }

  public var and: [ModelSubscriptionUserFilterInput?]? {
    get {
      return graphQLMap["and"] as! [ModelSubscriptionUserFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "and")
    }
  }

  public var avatar: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["avatar"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "avatar")
    }
  }

  public var createdAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["createdAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "createdAt")
    }
  }

  public var email: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["email"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "email")
    }
  }

  public var firstName: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["firstName"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "firstName")
    }
  }

  public var gender: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["gender"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "gender")
    }
  }

  public var id: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["id"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "id")
    }
  }

  public var lastName: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["lastName"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "lastName")
    }
  }

  public var or: [ModelSubscriptionUserFilterInput?]? {
    get {
      return graphQLMap["or"] as! [ModelSubscriptionUserFilterInput?]?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "or")
    }
  }

  public var updatedAt: ModelSubscriptionStringInput? {
    get {
      return graphQLMap["updatedAt"] as! ModelSubscriptionStringInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "updatedAt")
    }
  }

  public var userAppleHealthId: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["userAppleHealthId"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userAppleHealthId")
    }
  }

  public var userChatsId: ModelSubscriptionIDInput? {
    get {
      return graphQLMap["userChatsId"] as! ModelSubscriptionIDInput?
    }
    set {
      graphQLMap.updateValue(newValue, forKey: "userChatsId")
    }
  }
}

public final class CreateAppleHealthMutation: GraphQLMutation {
  public static let operationString =
    "mutation CreateAppleHealth($condition: ModelAppleHealthConditionInput, $input: CreateAppleHealthInput!) {\n  createAppleHealth(condition: $condition, input: $input) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var condition: ModelAppleHealthConditionInput?
  public var input: CreateAppleHealthInput

  public init(condition: ModelAppleHealthConditionInput? = nil, input: CreateAppleHealthInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("createAppleHealth", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(CreateAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(createAppleHealth: CreateAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "createAppleHealth": createAppleHealth.flatMap { $0.snapshot }])
    }

    public var createAppleHealth: CreateAppleHealth? {
      get {
        return (snapshot["createAppleHealth"] as? Snapshot).flatMap { CreateAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "createAppleHealth")
      }
    }

    public struct CreateAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class CreateChatMutation: GraphQLMutation {
  public static let operationString =
    "mutation CreateChat($condition: ModelChatConditionInput, $input: CreateChatInput!) {\n  createChat(condition: $condition, input: $input) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var condition: ModelChatConditionInput?
  public var input: CreateChatInput

  public init(condition: ModelChatConditionInput? = nil, input: CreateChatInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("createChat", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(CreateChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(createChat: CreateChat? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "createChat": createChat.flatMap { $0.snapshot }])
    }

    public var createChat: CreateChat? {
      get {
        return (snapshot["createChat"] as? Snapshot).flatMap { CreateChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "createChat")
      }
    }

    public struct CreateChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class CreateChatMessageMutation: GraphQLMutation {
  public static let operationString =
    "mutation CreateChatMessage($condition: ModelChatMessageConditionInput, $input: CreateChatMessageInput!) {\n  createChatMessage(condition: $condition, input: $input) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var condition: ModelChatMessageConditionInput?
  public var input: CreateChatMessageInput

  public init(condition: ModelChatMessageConditionInput? = nil, input: CreateChatMessageInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("createChatMessage", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(CreateChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(createChatMessage: CreateChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "createChatMessage": createChatMessage.flatMap { $0.snapshot }])
    }

    public var createChatMessage: CreateChatMessage? {
      get {
        return (snapshot["createChatMessage"] as? Snapshot).flatMap { CreateChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "createChatMessage")
      }
    }

    public struct CreateChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class CreateUserMutation: GraphQLMutation {
  public static let operationString =
    "mutation CreateUser($condition: ModelUserConditionInput, $input: CreateUserInput!) {\n  createUser(condition: $condition, input: $input) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var condition: ModelUserConditionInput?
  public var input: CreateUserInput

  public init(condition: ModelUserConditionInput? = nil, input: CreateUserInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("createUser", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(CreateUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(createUser: CreateUser? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "createUser": createUser.flatMap { $0.snapshot }])
    }

    public var createUser: CreateUser? {
      get {
        return (snapshot["createUser"] as? Snapshot).flatMap { CreateUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "createUser")
      }
    }

    public struct CreateUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class DeleteAppleHealthMutation: GraphQLMutation {
  public static let operationString =
    "mutation DeleteAppleHealth($condition: ModelAppleHealthConditionInput, $input: DeleteAppleHealthInput!) {\n  deleteAppleHealth(condition: $condition, input: $input) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var condition: ModelAppleHealthConditionInput?
  public var input: DeleteAppleHealthInput

  public init(condition: ModelAppleHealthConditionInput? = nil, input: DeleteAppleHealthInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("deleteAppleHealth", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(DeleteAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(deleteAppleHealth: DeleteAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "deleteAppleHealth": deleteAppleHealth.flatMap { $0.snapshot }])
    }

    public var deleteAppleHealth: DeleteAppleHealth? {
      get {
        return (snapshot["deleteAppleHealth"] as? Snapshot).flatMap { DeleteAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "deleteAppleHealth")
      }
    }

    public struct DeleteAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class DeleteChatMutation: GraphQLMutation {
  public static let operationString =
    "mutation DeleteChat($condition: ModelChatConditionInput, $input: DeleteChatInput!) {\n  deleteChat(condition: $condition, input: $input) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var condition: ModelChatConditionInput?
  public var input: DeleteChatInput

  public init(condition: ModelChatConditionInput? = nil, input: DeleteChatInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("deleteChat", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(DeleteChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(deleteChat: DeleteChat? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "deleteChat": deleteChat.flatMap { $0.snapshot }])
    }

    public var deleteChat: DeleteChat? {
      get {
        return (snapshot["deleteChat"] as? Snapshot).flatMap { DeleteChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "deleteChat")
      }
    }

    public struct DeleteChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class DeleteChatMessageMutation: GraphQLMutation {
  public static let operationString =
    "mutation DeleteChatMessage($condition: ModelChatMessageConditionInput, $input: DeleteChatMessageInput!) {\n  deleteChatMessage(condition: $condition, input: $input) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var condition: ModelChatMessageConditionInput?
  public var input: DeleteChatMessageInput

  public init(condition: ModelChatMessageConditionInput? = nil, input: DeleteChatMessageInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("deleteChatMessage", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(DeleteChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(deleteChatMessage: DeleteChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "deleteChatMessage": deleteChatMessage.flatMap { $0.snapshot }])
    }

    public var deleteChatMessage: DeleteChatMessage? {
      get {
        return (snapshot["deleteChatMessage"] as? Snapshot).flatMap { DeleteChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "deleteChatMessage")
      }
    }

    public struct DeleteChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class DeleteUserMutation: GraphQLMutation {
  public static let operationString =
    "mutation DeleteUser($condition: ModelUserConditionInput, $input: DeleteUserInput!) {\n  deleteUser(condition: $condition, input: $input) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var condition: ModelUserConditionInput?
  public var input: DeleteUserInput

  public init(condition: ModelUserConditionInput? = nil, input: DeleteUserInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("deleteUser", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(DeleteUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(deleteUser: DeleteUser? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "deleteUser": deleteUser.flatMap { $0.snapshot }])
    }

    public var deleteUser: DeleteUser? {
      get {
        return (snapshot["deleteUser"] as? Snapshot).flatMap { DeleteUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "deleteUser")
      }
    }

    public struct DeleteUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class UpdateAppleHealthMutation: GraphQLMutation {
  public static let operationString =
    "mutation UpdateAppleHealth($condition: ModelAppleHealthConditionInput, $input: UpdateAppleHealthInput!) {\n  updateAppleHealth(condition: $condition, input: $input) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var condition: ModelAppleHealthConditionInput?
  public var input: UpdateAppleHealthInput

  public init(condition: ModelAppleHealthConditionInput? = nil, input: UpdateAppleHealthInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("updateAppleHealth", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(UpdateAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(updateAppleHealth: UpdateAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "updateAppleHealth": updateAppleHealth.flatMap { $0.snapshot }])
    }

    public var updateAppleHealth: UpdateAppleHealth? {
      get {
        return (snapshot["updateAppleHealth"] as? Snapshot).flatMap { UpdateAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "updateAppleHealth")
      }
    }

    public struct UpdateAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class UpdateChatMutation: GraphQLMutation {
  public static let operationString =
    "mutation UpdateChat($condition: ModelChatConditionInput, $input: UpdateChatInput!) {\n  updateChat(condition: $condition, input: $input) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var condition: ModelChatConditionInput?
  public var input: UpdateChatInput

  public init(condition: ModelChatConditionInput? = nil, input: UpdateChatInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("updateChat", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(UpdateChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(updateChat: UpdateChat? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "updateChat": updateChat.flatMap { $0.snapshot }])
    }

    public var updateChat: UpdateChat? {
      get {
        return (snapshot["updateChat"] as? Snapshot).flatMap { UpdateChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "updateChat")
      }
    }

    public struct UpdateChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class UpdateChatMessageMutation: GraphQLMutation {
  public static let operationString =
    "mutation UpdateChatMessage($condition: ModelChatMessageConditionInput, $input: UpdateChatMessageInput!) {\n  updateChatMessage(condition: $condition, input: $input) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var condition: ModelChatMessageConditionInput?
  public var input: UpdateChatMessageInput

  public init(condition: ModelChatMessageConditionInput? = nil, input: UpdateChatMessageInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("updateChatMessage", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(UpdateChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(updateChatMessage: UpdateChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "updateChatMessage": updateChatMessage.flatMap { $0.snapshot }])
    }

    public var updateChatMessage: UpdateChatMessage? {
      get {
        return (snapshot["updateChatMessage"] as? Snapshot).flatMap { UpdateChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "updateChatMessage")
      }
    }

    public struct UpdateChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class UpdateUserMutation: GraphQLMutation {
  public static let operationString =
    "mutation UpdateUser($condition: ModelUserConditionInput, $input: UpdateUserInput!) {\n  updateUser(condition: $condition, input: $input) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var condition: ModelUserConditionInput?
  public var input: UpdateUserInput

  public init(condition: ModelUserConditionInput? = nil, input: UpdateUserInput) {
    self.condition = condition
    self.input = input
  }

  public var variables: GraphQLMap? {
    return ["condition": condition, "input": input]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Mutation"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("updateUser", arguments: ["condition": GraphQLVariable("condition"), "input": GraphQLVariable("input")], type: .object(UpdateUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(updateUser: UpdateUser? = nil) {
      self.init(snapshot: ["__typename": "Mutation", "updateUser": updateUser.flatMap { $0.snapshot }])
    }

    public var updateUser: UpdateUser? {
      get {
        return (snapshot["updateUser"] as? Snapshot).flatMap { UpdateUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "updateUser")
      }
    }

    public struct UpdateUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class GetAppleHealthQuery: GraphQLQuery {
  public static let operationString =
    "query GetAppleHealth($id: ID!) {\n  getAppleHealth(id: $id) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var id: GraphQLID

  public init(id: GraphQLID) {
    self.id = id
  }

  public var variables: GraphQLMap? {
    return ["id": id]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("getAppleHealth", arguments: ["id": GraphQLVariable("id")], type: .object(GetAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(getAppleHealth: GetAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Query", "getAppleHealth": getAppleHealth.flatMap { $0.snapshot }])
    }

    public var getAppleHealth: GetAppleHealth? {
      get {
        return (snapshot["getAppleHealth"] as? Snapshot).flatMap { GetAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "getAppleHealth")
      }
    }

    public struct GetAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class GetChatQuery: GraphQLQuery {
  public static let operationString =
    "query GetChat($id: ID!) {\n  getChat(id: $id) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var id: GraphQLID

  public init(id: GraphQLID) {
    self.id = id
  }

  public var variables: GraphQLMap? {
    return ["id": id]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("getChat", arguments: ["id": GraphQLVariable("id")], type: .object(GetChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(getChat: GetChat? = nil) {
      self.init(snapshot: ["__typename": "Query", "getChat": getChat.flatMap { $0.snapshot }])
    }

    public var getChat: GetChat? {
      get {
        return (snapshot["getChat"] as? Snapshot).flatMap { GetChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "getChat")
      }
    }

    public struct GetChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class GetChatMessageQuery: GraphQLQuery {
  public static let operationString =
    "query GetChatMessage($id: ID!) {\n  getChatMessage(id: $id) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var id: GraphQLID

  public init(id: GraphQLID) {
    self.id = id
  }

  public var variables: GraphQLMap? {
    return ["id": id]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("getChatMessage", arguments: ["id": GraphQLVariable("id")], type: .object(GetChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(getChatMessage: GetChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Query", "getChatMessage": getChatMessage.flatMap { $0.snapshot }])
    }

    public var getChatMessage: GetChatMessage? {
      get {
        return (snapshot["getChatMessage"] as? Snapshot).flatMap { GetChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "getChatMessage")
      }
    }

    public struct GetChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class GetUserQuery: GraphQLQuery {
  public static let operationString =
    "query GetUser($id: ID!) {\n  getUser(id: $id) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var id: GraphQLID

  public init(id: GraphQLID) {
    self.id = id
  }

  public var variables: GraphQLMap? {
    return ["id": id]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("getUser", arguments: ["id": GraphQLVariable("id")], type: .object(GetUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(getUser: GetUser? = nil) {
      self.init(snapshot: ["__typename": "Query", "getUser": getUser.flatMap { $0.snapshot }])
    }

    public var getUser: GetUser? {
      get {
        return (snapshot["getUser"] as? Snapshot).flatMap { GetUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "getUser")
      }
    }

    public struct GetUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class ListAppleHealthsQuery: GraphQLQuery {
  public static let operationString =
    "query ListAppleHealths($filter: ModelAppleHealthFilterInput, $limit: Int, $nextToken: String) {\n  listAppleHealths(filter: $filter, limit: $limit, nextToken: $nextToken) {\n    __typename\n    items {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    nextToken\n  }\n}"

  public var filter: ModelAppleHealthFilterInput?
  public var limit: Int?
  public var nextToken: String?

  public init(filter: ModelAppleHealthFilterInput? = nil, limit: Int? = nil, nextToken: String? = nil) {
    self.filter = filter
    self.limit = limit
    self.nextToken = nextToken
  }

  public var variables: GraphQLMap? {
    return ["filter": filter, "limit": limit, "nextToken": nextToken]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("listAppleHealths", arguments: ["filter": GraphQLVariable("filter"), "limit": GraphQLVariable("limit"), "nextToken": GraphQLVariable("nextToken")], type: .object(ListAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(listAppleHealths: ListAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Query", "listAppleHealths": listAppleHealths.flatMap { $0.snapshot }])
    }

    public var listAppleHealths: ListAppleHealth? {
      get {
        return (snapshot["listAppleHealths"] as? Snapshot).flatMap { ListAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "listAppleHealths")
      }
    }

    public struct ListAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["ModelAppleHealthConnection"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("items", type: .nonNull(.list(.object(Item.selections)))),
        GraphQLField("nextToken", type: .scalar(String.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(items: [Item?], nextToken: String? = nil) {
        self.init(snapshot: ["__typename": "ModelAppleHealthConnection", "items": items.map { $0.flatMap { $0.snapshot } }, "nextToken": nextToken])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var items: [Item?] {
        get {
          return (snapshot["items"] as! [Snapshot?]).map { $0.flatMap { Item(snapshot: $0) } }
        }
        set {
          snapshot.updateValue(newValue.map { $0.flatMap { $0.snapshot } }, forKey: "items")
        }
      }

      public var nextToken: String? {
        get {
          return snapshot["nextToken"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "nextToken")
        }
      }

      public struct Item: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }
    }
  }
}

public final class ListChatMessagesQuery: GraphQLQuery {
  public static let operationString =
    "query ListChatMessages($filter: ModelChatMessageFilterInput, $limit: Int, $nextToken: String) {\n  listChatMessages(filter: $filter, limit: $limit, nextToken: $nextToken) {\n    __typename\n    items {\n      __typename\n      chatMessagesId\n      content\n      createdAt\n      id\n      isSave\n      isUser\n      text\n      updatedAt\n    }\n    nextToken\n  }\n}"

  public var filter: ModelChatMessageFilterInput?
  public var limit: Int?
  public var nextToken: String?

  public init(filter: ModelChatMessageFilterInput? = nil, limit: Int? = nil, nextToken: String? = nil) {
    self.filter = filter
    self.limit = limit
    self.nextToken = nextToken
  }

  public var variables: GraphQLMap? {
    return ["filter": filter, "limit": limit, "nextToken": nextToken]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("listChatMessages", arguments: ["filter": GraphQLVariable("filter"), "limit": GraphQLVariable("limit"), "nextToken": GraphQLVariable("nextToken")], type: .object(ListChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(listChatMessages: ListChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Query", "listChatMessages": listChatMessages.flatMap { $0.snapshot }])
    }

    public var listChatMessages: ListChatMessage? {
      get {
        return (snapshot["listChatMessages"] as? Snapshot).flatMap { ListChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "listChatMessages")
      }
    }

    public struct ListChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ModelChatMessageConnection"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("items", type: .nonNull(.list(.object(Item.selections)))),
        GraphQLField("nextToken", type: .scalar(String.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(items: [Item?], nextToken: String? = nil) {
        self.init(snapshot: ["__typename": "ModelChatMessageConnection", "items": items.map { $0.flatMap { $0.snapshot } }, "nextToken": nextToken])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var items: [Item?] {
        get {
          return (snapshot["items"] as! [Snapshot?]).map { $0.flatMap { Item(snapshot: $0) } }
        }
        set {
          snapshot.updateValue(newValue.map { $0.flatMap { $0.snapshot } }, forKey: "items")
        }
      }

      public var nextToken: String? {
        get {
          return snapshot["nextToken"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "nextToken")
        }
      }

      public struct Item: GraphQLSelectionSet {
        public static let possibleTypes = ["ChatMessage"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
          GraphQLField("content", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("isSave", type: .scalar(Bool.self)),
          GraphQLField("isUser", type: .scalar(Bool.self)),
          GraphQLField("text", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
          self.init(snapshot: ["__typename": "ChatMessage", "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var chatMessagesId: GraphQLID? {
          get {
            return snapshot["chatMessagesId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "chatMessagesId")
          }
        }

        public var content: String? {
          get {
            return snapshot["content"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "content")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var isSave: Bool? {
          get {
            return snapshot["isSave"] as? Bool
          }
          set {
            snapshot.updateValue(newValue, forKey: "isSave")
          }
        }

        public var isUser: Bool? {
          get {
            return snapshot["isUser"] as? Bool
          }
          set {
            snapshot.updateValue(newValue, forKey: "isUser")
          }
        }

        public var text: String? {
          get {
            return snapshot["text"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "text")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }
    }
  }
}

public final class ListChatsQuery: GraphQLQuery {
  public static let operationString =
    "query ListChats($filter: ModelChatFilterInput, $limit: Int, $nextToken: String) {\n  listChats(filter: $filter, limit: $limit, nextToken: $nextToken) {\n    __typename\n    items {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    nextToken\n  }\n}"

  public var filter: ModelChatFilterInput?
  public var limit: Int?
  public var nextToken: String?

  public init(filter: ModelChatFilterInput? = nil, limit: Int? = nil, nextToken: String? = nil) {
    self.filter = filter
    self.limit = limit
    self.nextToken = nextToken
  }

  public var variables: GraphQLMap? {
    return ["filter": filter, "limit": limit, "nextToken": nextToken]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("listChats", arguments: ["filter": GraphQLVariable("filter"), "limit": GraphQLVariable("limit"), "nextToken": GraphQLVariable("nextToken")], type: .object(ListChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(listChats: ListChat? = nil) {
      self.init(snapshot: ["__typename": "Query", "listChats": listChats.flatMap { $0.snapshot }])
    }

    public var listChats: ListChat? {
      get {
        return (snapshot["listChats"] as? Snapshot).flatMap { ListChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "listChats")
      }
    }

    public struct ListChat: GraphQLSelectionSet {
      public static let possibleTypes = ["ModelChatConnection"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("items", type: .nonNull(.list(.object(Item.selections)))),
        GraphQLField("nextToken", type: .scalar(String.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(items: [Item?], nextToken: String? = nil) {
        self.init(snapshot: ["__typename": "ModelChatConnection", "items": items.map { $0.flatMap { $0.snapshot } }, "nextToken": nextToken])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var items: [Item?] {
        get {
          return (snapshot["items"] as! [Snapshot?]).map { $0.flatMap { Item(snapshot: $0) } }
        }
        set {
          snapshot.updateValue(newValue.map { $0.flatMap { $0.snapshot } }, forKey: "items")
        }
      }

      public var nextToken: String? {
        get {
          return snapshot["nextToken"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "nextToken")
        }
      }

      public struct Item: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class ListUsersQuery: GraphQLQuery {
  public static let operationString =
    "query ListUsers($filter: ModelUserFilterInput, $limit: Int, $nextToken: String) {\n  listUsers(filter: $filter, limit: $limit, nextToken: $nextToken) {\n    __typename\n    items {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    nextToken\n  }\n}"

  public var filter: ModelUserFilterInput?
  public var limit: Int?
  public var nextToken: String?

  public init(filter: ModelUserFilterInput? = nil, limit: Int? = nil, nextToken: String? = nil) {
    self.filter = filter
    self.limit = limit
    self.nextToken = nextToken
  }

  public var variables: GraphQLMap? {
    return ["filter": filter, "limit": limit, "nextToken": nextToken]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Query"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("listUsers", arguments: ["filter": GraphQLVariable("filter"), "limit": GraphQLVariable("limit"), "nextToken": GraphQLVariable("nextToken")], type: .object(ListUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(listUsers: ListUser? = nil) {
      self.init(snapshot: ["__typename": "Query", "listUsers": listUsers.flatMap { $0.snapshot }])
    }

    public var listUsers: ListUser? {
      get {
        return (snapshot["listUsers"] as? Snapshot).flatMap { ListUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "listUsers")
      }
    }

    public struct ListUser: GraphQLSelectionSet {
      public static let possibleTypes = ["ModelUserConnection"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("items", type: .nonNull(.list(.object(Item.selections)))),
        GraphQLField("nextToken", type: .scalar(String.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(items: [Item?], nextToken: String? = nil) {
        self.init(snapshot: ["__typename": "ModelUserConnection", "items": items.map { $0.flatMap { $0.snapshot } }, "nextToken": nextToken])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var items: [Item?] {
        get {
          return (snapshot["items"] as! [Snapshot?]).map { $0.flatMap { Item(snapshot: $0) } }
        }
        set {
          snapshot.updateValue(newValue.map { $0.flatMap { $0.snapshot } }, forKey: "items")
        }
      }

      public var nextToken: String? {
        get {
          return snapshot["nextToken"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "nextToken")
        }
      }

      public struct Item: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnCreateAppleHealthSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnCreateAppleHealth($filter: ModelSubscriptionAppleHealthFilterInput) {\n  onCreateAppleHealth(filter: $filter) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var filter: ModelSubscriptionAppleHealthFilterInput?

  public init(filter: ModelSubscriptionAppleHealthFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onCreateAppleHealth", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnCreateAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onCreateAppleHealth: OnCreateAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onCreateAppleHealth": onCreateAppleHealth.flatMap { $0.snapshot }])
    }

    public var onCreateAppleHealth: OnCreateAppleHealth? {
      get {
        return (snapshot["onCreateAppleHealth"] as? Snapshot).flatMap { OnCreateAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onCreateAppleHealth")
      }
    }

    public struct OnCreateAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnCreateChatSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnCreateChat($filter: ModelSubscriptionChatFilterInput) {\n  onCreateChat(filter: $filter) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var filter: ModelSubscriptionChatFilterInput?

  public init(filter: ModelSubscriptionChatFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onCreateChat", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnCreateChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onCreateChat: OnCreateChat? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onCreateChat": onCreateChat.flatMap { $0.snapshot }])
    }

    public var onCreateChat: OnCreateChat? {
      get {
        return (snapshot["onCreateChat"] as? Snapshot).flatMap { OnCreateChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onCreateChat")
      }
    }

    public struct OnCreateChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnCreateChatMessageSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnCreateChatMessage($filter: ModelSubscriptionChatMessageFilterInput) {\n  onCreateChatMessage(filter: $filter) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var filter: ModelSubscriptionChatMessageFilterInput?

  public init(filter: ModelSubscriptionChatMessageFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onCreateChatMessage", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnCreateChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onCreateChatMessage: OnCreateChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onCreateChatMessage": onCreateChatMessage.flatMap { $0.snapshot }])
    }

    public var onCreateChatMessage: OnCreateChatMessage? {
      get {
        return (snapshot["onCreateChatMessage"] as? Snapshot).flatMap { OnCreateChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onCreateChatMessage")
      }
    }

    public struct OnCreateChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class OnCreateUserSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnCreateUser($filter: ModelSubscriptionUserFilterInput) {\n  onCreateUser(filter: $filter) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var filter: ModelSubscriptionUserFilterInput?

  public init(filter: ModelSubscriptionUserFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onCreateUser", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnCreateUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onCreateUser: OnCreateUser? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onCreateUser": onCreateUser.flatMap { $0.snapshot }])
    }

    public var onCreateUser: OnCreateUser? {
      get {
        return (snapshot["onCreateUser"] as? Snapshot).flatMap { OnCreateUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onCreateUser")
      }
    }

    public struct OnCreateUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class OnDeleteAppleHealthSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnDeleteAppleHealth($filter: ModelSubscriptionAppleHealthFilterInput) {\n  onDeleteAppleHealth(filter: $filter) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var filter: ModelSubscriptionAppleHealthFilterInput?

  public init(filter: ModelSubscriptionAppleHealthFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onDeleteAppleHealth", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnDeleteAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onDeleteAppleHealth: OnDeleteAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onDeleteAppleHealth": onDeleteAppleHealth.flatMap { $0.snapshot }])
    }

    public var onDeleteAppleHealth: OnDeleteAppleHealth? {
      get {
        return (snapshot["onDeleteAppleHealth"] as? Snapshot).flatMap { OnDeleteAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onDeleteAppleHealth")
      }
    }

    public struct OnDeleteAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnDeleteChatSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnDeleteChat($filter: ModelSubscriptionChatFilterInput) {\n  onDeleteChat(filter: $filter) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var filter: ModelSubscriptionChatFilterInput?

  public init(filter: ModelSubscriptionChatFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onDeleteChat", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnDeleteChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onDeleteChat: OnDeleteChat? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onDeleteChat": onDeleteChat.flatMap { $0.snapshot }])
    }

    public var onDeleteChat: OnDeleteChat? {
      get {
        return (snapshot["onDeleteChat"] as? Snapshot).flatMap { OnDeleteChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onDeleteChat")
      }
    }

    public struct OnDeleteChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnDeleteChatMessageSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnDeleteChatMessage($filter: ModelSubscriptionChatMessageFilterInput) {\n  onDeleteChatMessage(filter: $filter) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var filter: ModelSubscriptionChatMessageFilterInput?

  public init(filter: ModelSubscriptionChatMessageFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onDeleteChatMessage", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnDeleteChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onDeleteChatMessage: OnDeleteChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onDeleteChatMessage": onDeleteChatMessage.flatMap { $0.snapshot }])
    }

    public var onDeleteChatMessage: OnDeleteChatMessage? {
      get {
        return (snapshot["onDeleteChatMessage"] as? Snapshot).flatMap { OnDeleteChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onDeleteChatMessage")
      }
    }

    public struct OnDeleteChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class OnDeleteUserSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnDeleteUser($filter: ModelSubscriptionUserFilterInput) {\n  onDeleteUser(filter: $filter) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var filter: ModelSubscriptionUserFilterInput?

  public init(filter: ModelSubscriptionUserFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onDeleteUser", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnDeleteUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onDeleteUser: OnDeleteUser? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onDeleteUser": onDeleteUser.flatMap { $0.snapshot }])
    }

    public var onDeleteUser: OnDeleteUser? {
      get {
        return (snapshot["onDeleteUser"] as? Snapshot).flatMap { OnDeleteUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onDeleteUser")
      }
    }

    public struct OnDeleteUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}

public final class OnUpdateAppleHealthSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnUpdateAppleHealth($filter: ModelSubscriptionAppleHealthFilterInput) {\n  onUpdateAppleHealth(filter: $filter) {\n    __typename\n    appleHealthUserId\n    createdAt\n    data\n    id\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n  }\n}"

  public var filter: ModelSubscriptionAppleHealthFilterInput?

  public init(filter: ModelSubscriptionAppleHealthFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onUpdateAppleHealth", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnUpdateAppleHealth.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onUpdateAppleHealth: OnUpdateAppleHealth? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onUpdateAppleHealth": onUpdateAppleHealth.flatMap { $0.snapshot }])
    }

    public var onUpdateAppleHealth: OnUpdateAppleHealth? {
      get {
        return (snapshot["onUpdateAppleHealth"] as? Snapshot).flatMap { OnUpdateAppleHealth(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onUpdateAppleHealth")
      }
    }

    public struct OnUpdateAppleHealth: GraphQLSelectionSet {
      public static let possibleTypes = ["AppleHealth"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("data", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String, user: User? = nil) {
        self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var appleHealthUserId: GraphQLID? {
        get {
          return snapshot["appleHealthUserId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "appleHealthUserId")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var data: String? {
        get {
          return snapshot["data"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "data")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnUpdateChatSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnUpdateChat($filter: ModelSubscriptionChatFilterInput) {\n  onUpdateChat(filter: $filter) {\n    __typename\n    createdAt\n    id\n    messages {\n      __typename\n      nextToken\n    }\n    topic\n    updatedAt\n    user {\n      __typename\n      ageGroup\n      avatar\n      createdAt\n      email\n      firstName\n      gender\n      id\n      lastName\n      updatedAt\n      userAppleHealthId\n    }\n    userChatsId\n  }\n}"

  public var filter: ModelSubscriptionChatFilterInput?

  public init(filter: ModelSubscriptionChatFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onUpdateChat", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnUpdateChat.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onUpdateChat: OnUpdateChat? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onUpdateChat": onUpdateChat.flatMap { $0.snapshot }])
    }

    public var onUpdateChat: OnUpdateChat? {
      get {
        return (snapshot["onUpdateChat"] as? Snapshot).flatMap { OnUpdateChat(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onUpdateChat")
      }
    }

    public struct OnUpdateChat: GraphQLSelectionSet {
      public static let possibleTypes = ["Chat"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("messages", type: .object(Message.selections)),
        GraphQLField("topic", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("user", type: .object(User.selections)),
        GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(createdAt: String? = nil, id: GraphQLID, messages: Message? = nil, topic: String? = nil, updatedAt: String, user: User? = nil, userChatsId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "messages": messages.flatMap { $0.snapshot }, "topic": topic, "updatedAt": updatedAt, "user": user.flatMap { $0.snapshot }, "userChatsId": userChatsId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var messages: Message? {
        get {
          return (snapshot["messages"] as? Snapshot).flatMap { Message(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "messages")
        }
      }

      public var topic: String? {
        get {
          return snapshot["topic"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "topic")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var user: User? {
        get {
          return (snapshot["user"] as? Snapshot).flatMap { User(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "user")
        }
      }

      public var userChatsId: GraphQLID? {
        get {
          return snapshot["userChatsId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userChatsId")
        }
      }

      public struct Message: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatMessageConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatMessageConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }

      public struct User: GraphQLSelectionSet {
        public static let possibleTypes = ["User"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("ageGroup", type: .scalar(String.self)),
          GraphQLField("avatar", type: .scalar(String.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("email", type: .scalar(String.self)),
          GraphQLField("firstName", type: .scalar(String.self)),
          GraphQLField("gender", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("lastName", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(ageGroup: String? = nil, avatar: String? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "avatar": avatar, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var ageGroup: String? {
          get {
            return snapshot["ageGroup"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "ageGroup")
          }
        }

        public var avatar: String? {
          get {
            return snapshot["avatar"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "avatar")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var email: String? {
          get {
            return snapshot["email"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "email")
          }
        }

        public var firstName: String? {
          get {
            return snapshot["firstName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "firstName")
          }
        }

        public var gender: String? {
          get {
            return snapshot["gender"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "gender")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var lastName: String? {
          get {
            return snapshot["lastName"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "lastName")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userAppleHealthId: GraphQLID? {
          get {
            return snapshot["userAppleHealthId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userAppleHealthId")
          }
        }
      }
    }
  }
}

public final class OnUpdateChatMessageSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnUpdateChatMessage($filter: ModelSubscriptionChatMessageFilterInput) {\n  onUpdateChatMessage(filter: $filter) {\n    __typename\n    chat {\n      __typename\n      createdAt\n      id\n      topic\n      updatedAt\n      userChatsId\n    }\n    chatMessagesId\n    content\n    createdAt\n    id\n    isSave\n    isUser\n    text\n    updatedAt\n  }\n}"

  public var filter: ModelSubscriptionChatMessageFilterInput?

  public init(filter: ModelSubscriptionChatMessageFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onUpdateChatMessage", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnUpdateChatMessage.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onUpdateChatMessage: OnUpdateChatMessage? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onUpdateChatMessage": onUpdateChatMessage.flatMap { $0.snapshot }])
    }

    public var onUpdateChatMessage: OnUpdateChatMessage? {
      get {
        return (snapshot["onUpdateChatMessage"] as? Snapshot).flatMap { OnUpdateChatMessage(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onUpdateChatMessage")
      }
    }

    public struct OnUpdateChatMessage: GraphQLSelectionSet {
      public static let possibleTypes = ["ChatMessage"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("chat", type: .object(Chat.selections)),
        GraphQLField("chatMessagesId", type: .scalar(GraphQLID.self)),
        GraphQLField("content", type: .scalar(String.self)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("isSave", type: .scalar(Bool.self)),
        GraphQLField("isUser", type: .scalar(Bool.self)),
        GraphQLField("text", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(chat: Chat? = nil, chatMessagesId: GraphQLID? = nil, content: String? = nil, createdAt: String? = nil, id: GraphQLID, isSave: Bool? = nil, isUser: Bool? = nil, text: String? = nil, updatedAt: String) {
        self.init(snapshot: ["__typename": "ChatMessage", "chat": chat.flatMap { $0.snapshot }, "chatMessagesId": chatMessagesId, "content": content, "createdAt": createdAt, "id": id, "isSave": isSave, "isUser": isUser, "text": text, "updatedAt": updatedAt])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var chat: Chat? {
        get {
          return (snapshot["chat"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chat")
        }
      }

      public var chatMessagesId: GraphQLID? {
        get {
          return snapshot["chatMessagesId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "chatMessagesId")
        }
      }

      public var content: String? {
        get {
          return snapshot["content"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "content")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var isSave: Bool? {
        get {
          return snapshot["isSave"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isSave")
        }
      }

      public var isUser: Bool? {
        get {
          return snapshot["isUser"] as? Bool
        }
        set {
          snapshot.updateValue(newValue, forKey: "isUser")
        }
      }

      public var text: String? {
        get {
          return snapshot["text"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "text")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["Chat"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("topic", type: .scalar(String.self)),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
          GraphQLField("userChatsId", type: .scalar(GraphQLID.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(createdAt: String? = nil, id: GraphQLID, topic: String? = nil, updatedAt: String, userChatsId: GraphQLID? = nil) {
          self.init(snapshot: ["__typename": "Chat", "createdAt": createdAt, "id": id, "topic": topic, "updatedAt": updatedAt, "userChatsId": userChatsId])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var topic: String? {
          get {
            return snapshot["topic"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "topic")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }

        public var userChatsId: GraphQLID? {
          get {
            return snapshot["userChatsId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "userChatsId")
          }
        }
      }
    }
  }
}

public final class OnUpdateUserSubscription: GraphQLSubscription {
  public static let operationString =
    "subscription OnUpdateUser($filter: ModelSubscriptionUserFilterInput) {\n  onUpdateUser(filter: $filter) {\n    __typename\n    ageGroup\n    appleHealth {\n      __typename\n      appleHealthUserId\n      createdAt\n      data\n      id\n      updatedAt\n    }\n    avatar\n    chats {\n      __typename\n      nextToken\n    }\n    createdAt\n    email\n    firstName\n    gender\n    id\n    lastName\n    updatedAt\n    userAppleHealthId\n  }\n}"

  public var filter: ModelSubscriptionUserFilterInput?

  public init(filter: ModelSubscriptionUserFilterInput? = nil) {
    self.filter = filter
  }

  public var variables: GraphQLMap? {
    return ["filter": filter]
  }

  public struct Data: GraphQLSelectionSet {
    public static let possibleTypes = ["Subscription"]

    public static let selections: [GraphQLSelection] = [
      GraphQLField("onUpdateUser", arguments: ["filter": GraphQLVariable("filter")], type: .object(OnUpdateUser.selections)),
    ]

    public var snapshot: Snapshot

    public init(snapshot: Snapshot) {
      self.snapshot = snapshot
    }

    public init(onUpdateUser: OnUpdateUser? = nil) {
      self.init(snapshot: ["__typename": "Subscription", "onUpdateUser": onUpdateUser.flatMap { $0.snapshot }])
    }

    public var onUpdateUser: OnUpdateUser? {
      get {
        return (snapshot["onUpdateUser"] as? Snapshot).flatMap { OnUpdateUser(snapshot: $0) }
      }
      set {
        snapshot.updateValue(newValue?.snapshot, forKey: "onUpdateUser")
      }
    }

    public struct OnUpdateUser: GraphQLSelectionSet {
      public static let possibleTypes = ["User"]

      public static let selections: [GraphQLSelection] = [
        GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
        GraphQLField("ageGroup", type: .scalar(String.self)),
        GraphQLField("appleHealth", type: .object(AppleHealth.selections)),
        GraphQLField("avatar", type: .scalar(String.self)),
        GraphQLField("chats", type: .object(Chat.selections)),
        GraphQLField("createdAt", type: .scalar(String.self)),
        GraphQLField("email", type: .scalar(String.self)),
        GraphQLField("firstName", type: .scalar(String.self)),
        GraphQLField("gender", type: .scalar(String.self)),
        GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
        GraphQLField("lastName", type: .scalar(String.self)),
        GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        GraphQLField("userAppleHealthId", type: .scalar(GraphQLID.self)),
      ]

      public var snapshot: Snapshot

      public init(snapshot: Snapshot) {
        self.snapshot = snapshot
      }

      public init(ageGroup: String? = nil, appleHealth: AppleHealth? = nil, avatar: String? = nil, chats: Chat? = nil, createdAt: String? = nil, email: String? = nil, firstName: String? = nil, gender: String? = nil, id: GraphQLID, lastName: String? = nil, updatedAt: String, userAppleHealthId: GraphQLID? = nil) {
        self.init(snapshot: ["__typename": "User", "ageGroup": ageGroup, "appleHealth": appleHealth.flatMap { $0.snapshot }, "avatar": avatar, "chats": chats.flatMap { $0.snapshot }, "createdAt": createdAt, "email": email, "firstName": firstName, "gender": gender, "id": id, "lastName": lastName, "updatedAt": updatedAt, "userAppleHealthId": userAppleHealthId])
      }

      public var __typename: String {
        get {
          return snapshot["__typename"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "__typename")
        }
      }

      public var ageGroup: String? {
        get {
          return snapshot["ageGroup"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "ageGroup")
        }
      }

      public var appleHealth: AppleHealth? {
        get {
          return (snapshot["appleHealth"] as? Snapshot).flatMap { AppleHealth(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "appleHealth")
        }
      }

      public var avatar: String? {
        get {
          return snapshot["avatar"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "avatar")
        }
      }

      public var chats: Chat? {
        get {
          return (snapshot["chats"] as? Snapshot).flatMap { Chat(snapshot: $0) }
        }
        set {
          snapshot.updateValue(newValue?.snapshot, forKey: "chats")
        }
      }

      public var createdAt: String? {
        get {
          return snapshot["createdAt"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "createdAt")
        }
      }

      public var email: String? {
        get {
          return snapshot["email"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "email")
        }
      }

      public var firstName: String? {
        get {
          return snapshot["firstName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "firstName")
        }
      }

      public var gender: String? {
        get {
          return snapshot["gender"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "gender")
        }
      }

      public var id: GraphQLID {
        get {
          return snapshot["id"]! as! GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "id")
        }
      }

      public var lastName: String? {
        get {
          return snapshot["lastName"] as? String
        }
        set {
          snapshot.updateValue(newValue, forKey: "lastName")
        }
      }

      public var updatedAt: String {
        get {
          return snapshot["updatedAt"]! as! String
        }
        set {
          snapshot.updateValue(newValue, forKey: "updatedAt")
        }
      }

      public var userAppleHealthId: GraphQLID? {
        get {
          return snapshot["userAppleHealthId"] as? GraphQLID
        }
        set {
          snapshot.updateValue(newValue, forKey: "userAppleHealthId")
        }
      }

      public struct AppleHealth: GraphQLSelectionSet {
        public static let possibleTypes = ["AppleHealth"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("appleHealthUserId", type: .scalar(GraphQLID.self)),
          GraphQLField("createdAt", type: .scalar(String.self)),
          GraphQLField("data", type: .scalar(String.self)),
          GraphQLField("id", type: .nonNull(.scalar(GraphQLID.self))),
          GraphQLField("updatedAt", type: .nonNull(.scalar(String.self))),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(appleHealthUserId: GraphQLID? = nil, createdAt: String? = nil, data: String? = nil, id: GraphQLID, updatedAt: String) {
          self.init(snapshot: ["__typename": "AppleHealth", "appleHealthUserId": appleHealthUserId, "createdAt": createdAt, "data": data, "id": id, "updatedAt": updatedAt])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var appleHealthUserId: GraphQLID? {
          get {
            return snapshot["appleHealthUserId"] as? GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "appleHealthUserId")
          }
        }

        public var createdAt: String? {
          get {
            return snapshot["createdAt"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "createdAt")
          }
        }

        public var data: String? {
          get {
            return snapshot["data"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "data")
          }
        }

        public var id: GraphQLID {
          get {
            return snapshot["id"]! as! GraphQLID
          }
          set {
            snapshot.updateValue(newValue, forKey: "id")
          }
        }

        public var updatedAt: String {
          get {
            return snapshot["updatedAt"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "updatedAt")
          }
        }
      }

      public struct Chat: GraphQLSelectionSet {
        public static let possibleTypes = ["ModelChatConnection"]

        public static let selections: [GraphQLSelection] = [
          GraphQLField("__typename", type: .nonNull(.scalar(String.self))),
          GraphQLField("nextToken", type: .scalar(String.self)),
        ]

        public var snapshot: Snapshot

        public init(snapshot: Snapshot) {
          self.snapshot = snapshot
        }

        public init(nextToken: String? = nil) {
          self.init(snapshot: ["__typename": "ModelChatConnection", "nextToken": nextToken])
        }

        public var __typename: String {
          get {
            return snapshot["__typename"]! as! String
          }
          set {
            snapshot.updateValue(newValue, forKey: "__typename")
          }
        }

        public var nextToken: String? {
          get {
            return snapshot["nextToken"] as? String
          }
          set {
            snapshot.updateValue(newValue, forKey: "nextToken")
          }
        }
      }
    }
  }
}