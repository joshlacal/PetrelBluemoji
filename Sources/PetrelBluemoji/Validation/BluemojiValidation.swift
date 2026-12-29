import Foundation
import Petrel

/// A PetrelBluemoji model, record, or XRPC parameter type that can be checked
/// against the constraints declared in its AT Protocol Lexicon schema.
///
/// Validation is intentionally explicit rather than running inside `Codable`
/// initializers so callers can still inspect historical records that violate
/// newer bounds while rejecting unsafe inputs before rendering or uploading.
public protocol BluemojiValidatable: Sendable {
  /// Validates all AT Protocol Lexicon constraints declared for this value.
  ///
  /// - Throws: ``BluemojiValidationError`` describing the first violated constraint.
  func validate() throws
}

/// Structured errors thrown when a Bluemoji value violates a constraint
/// declared in its AT Protocol Lexicon schema.
public enum BluemojiValidationError: Error, Equatable, Sendable, LocalizedError,
  CustomStringConvertible
{
  /// A string's UTF-8 byte length is below the schema's `minLength`.
  case stringTooShort(field: String, minLength: Int, actual: Int)
  /// A string's UTF-8 byte length exceeds the schema's `maxLength`.
  case stringTooLong(field: String, maxLength: Int, actual: Int)
  /// A string's Unicode extended grapheme cluster count exceeds the schema's `maxGraphemes`.
  case tooManyGraphemes(field: String, maxGraphemes: Int, actual: Int)
  /// A `Bytes` payload's byte count exceeds the schema's `maxLength`.
  case bytesTooLong(field: String, maxLength: Int, actual: Int)
  /// An array's element count exceeds the schema's `maxLength`.
  case arrayTooLong(field: String, maxLength: Int, actual: Int)
  /// An integer is below the schema's `minimum`.
  case integerTooSmall(field: String, minimum: Int, actual: Int)
  /// An integer exceeds the schema's `maximum`.
  case integerTooLarge(field: String, maximum: Int, actual: Int)
  /// A `Blob`'s declared byte size is negative.
  case invalidBlobSize(field: String, actual: Int)
  /// A `Blob`'s declared byte size exceeds the schema's `maxSize`.
  case blobTooLarge(field: String, maxSize: Int, actual: Int)
  /// A `Blob`'s `mimeType` does not match any pattern in the schema's `accept` list.
  case blobMimeTypeNotAccepted(field: String, mimeType: String, accepted: [String])
  /// A string field expected to contain an AT Protocol DID is malformed.
  case invalidDID(field: String, value: String)
  /// A string field expected to contain an AT Protocol Handle is malformed.
  case invalidHandle(field: String, value: String)

  public var description: String {
    switch self {
    case .stringTooShort(let field, let minLength, let actual):
      return "\(field) UTF-8 byte length \(actual) is below minimum \(minLength)"
    case .stringTooLong(let field, let maxLength, let actual):
      return "\(field) UTF-8 byte length \(actual) exceeds maximum \(maxLength)"
    case .tooManyGraphemes(let field, let maxGraphemes, let actual):
      return "\(field) grapheme count \(actual) exceeds maximum \(maxGraphemes)"
    case .bytesTooLong(let field, let maxLength, let actual):
      return "\(field) byte length \(actual) exceeds maximum \(maxLength)"
    case .arrayTooLong(let field, let maxLength, let actual):
      return "\(field) element count \(actual) exceeds maximum \(maxLength)"
    case .integerTooSmall(let field, let minimum, let actual):
      return "\(field) value \(actual) is below minimum \(minimum)"
    case .integerTooLarge(let field, let maximum, let actual):
      return "\(field) value \(actual) exceeds maximum \(maximum)"
    case .invalidBlobSize(let field, let actual):
      return "\(field) blob size \(actual) must not be negative"
    case .blobTooLarge(let field, let maxSize, let actual):
      return "\(field) blob size \(actual) exceeds maximum \(maxSize)"
    case .blobMimeTypeNotAccepted(let field, let mimeType, let accepted):
      return
        "\(field) blob MIME type '\(mimeType)' is not accepted (expected: \(accepted.joined(separator: ", ")))"
    case .invalidDID(let field, let value):
      return "\(field) value '\(value)' is not a valid AT Protocol DID"
    case .invalidHandle(let field, let value):
      return "\(field) value '\(value)' is not a valid AT Protocol Handle"
    }
  }

  public var errorDescription: String? {
    description
  }
}

/// Runtime validation helpers matching AT Protocol Lexicon constraint semantics.
///
/// Per the AT Protocol Lexicon specification:
/// - `minLength` and `maxLength` on strings measure UTF-8 byte length.
/// - `maxGraphemes` on strings measures Unicode extended grapheme clusters.
/// - `maxLength` on `bytes` measures raw byte count.
/// - `maxLength` on `array` measures element count.
/// - `accept` on `blob` matches MIME types with exact `type/subtype`, `type/*`, or `*/*` patterns.
public enum BluemojiValidation {
  /// Returns `true` when `mimeType` matches at least one AT Protocol `accept` pattern.
  ///
  /// Matching is case-insensitive on `type/subtype` and ignores optional MIME parameters
  /// (for example `; charset=utf-8`), while rejecting ASCII control characters anywhere in
  /// `mimeType`. Concrete MIME types must use valid RFC 6838 restricted names for both
  /// `type` and `subtype` (wildcards are rejected in `mimeType`). Each `accept` pattern
  /// must be `*/*`, `<type>/*`, or `<type>/<subtype>`.
  public static func isAcceptedMimeType(_ mimeType: String, patterns: [String]) -> Bool {
    guard let (type, subtype) = parseConcreteMimeType(mimeType) else {
      return false
    }
    for pattern in patterns {
      guard let parsedPattern = parseMimePattern(pattern) else {
        continue
      }
      switch parsedPattern {
      case .any:
        return true
      case .typeWildcard(let patternType):
        if type == patternType {
          return true
        }
      case .exact(let patternType, let patternSubtype):
        if type == patternType && subtype == patternSubtype {
          return true
        }
      }
    }
    return false
  }

  private enum MimePattern {
    case any
    case typeWildcard(String)
    case exact(type: String, subtype: String)
  }

  private static func parseConcreteMimeType(_ raw: String) -> (type: String, subtype: String)? {
    guard !containsASCIIControl(raw) else { return nil }
    let base = raw.split(separator: ";", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""
    let trimmed = trimASCIISpaces(base)
    let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
    guard parts.count == 2 else { return nil }
    let type = parts[0]
    let subtype = parts[1]
    guard isValidRestrictedName(type), isValidRestrictedName(subtype) else {
      return nil
    }
    return (type.lowercased(), subtype.lowercased())
  }

  private static func parseMimePattern(_ raw: String) -> MimePattern? {
    guard !containsASCIIControl(raw) else { return nil }
    let trimmed = trimASCIISpaces(raw[...])
    let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
    guard parts.count == 2 else { return nil }
    let type = parts[0]
    let subtype = parts[1]
    if type == "*" && subtype == "*" {
      return .any
    }
    guard isValidRestrictedName(type) else { return nil }
    if subtype == "*" {
      return .typeWildcard(type.lowercased())
    }
    guard isValidRestrictedName(subtype) else { return nil }
    return .exact(type: type.lowercased(), subtype: subtype.lowercased())
  }

  private static func containsASCIIControl(_ value: String) -> Bool {
    value.unicodeScalars.contains { $0.value <= 0x1F || $0.value == 0x7F }
  }

  private static func trimASCIISpaces(_ value: Substring) -> Substring {
    var start = value.startIndex
    var end = value.endIndex
    while start < end && value[start] == " " {
      start = value.index(after: start)
    }
    while end > start && value[value.index(before: end)] == " " {
      end = value.index(before: end)
    }
    return value[start..<end]
  }

  /// Validates a MIME type or subtype against RFC 6838 section 4.2 `restricted-name`.
  private static func isValidRestrictedName(_ name: Substring) -> Bool {
    let bytes = name.utf8
    guard let first = bytes.first, bytes.count <= 127 else {
      return false
    }
    guard isASCIIAlphanumeric(first) else {
      return false
    }
    return bytes.allSatisfy(isRestrictedNameByte)
  }

  private static func isASCIIAlphanumeric(_ byte: UInt8) -> Bool {
    (0x30...0x39).contains(byte)
      || (0x41...0x5A).contains(byte)
      || (0x61...0x7A).contains(byte)
  }

  private static func isRestrictedNameByte(_ byte: UInt8) -> Bool {
    if isASCIIAlphanumeric(byte) {
      return true
    }
    switch byte {
    case 0x21,  // !
      0x23,  // #
      0x24,  // $
      0x26,  // &
      0x2B,  // +
      0x2D,  // -
      0x2E,  // .
      0x5E,  // ^
      0x5F:  // _
      return true
    default:
      return false
    }
  }

  static func validateString(
    _ value: String,
    field: String,
    minLength: Int? = nil,
    maxLength: Int? = nil,
    maxGraphemes: Int? = nil
  ) throws {
    let utf8Count = value.utf8.count
    if let minLength, utf8Count < minLength {
      throw BluemojiValidationError.stringTooShort(
        field: field,
        minLength: minLength,
        actual: utf8Count
      )
    }
    if let maxLength, utf8Count > maxLength {
      throw BluemojiValidationError.stringTooLong(
        field: field,
        maxLength: maxLength,
        actual: utf8Count
      )
    }
    if let maxGraphemes {
      let graphemeCount = value.count
      if graphemeCount > maxGraphemes {
        throw BluemojiValidationError.tooManyGraphemes(
          field: field,
          maxGraphemes: maxGraphemes,
          actual: graphemeCount
        )
      }
    }
  }

  static func validateOptionalString(
    _ value: String?,
    field: String,
    minLength: Int? = nil,
    maxLength: Int? = nil,
    maxGraphemes: Int? = nil
  ) throws {
    guard let value else { return }
    try validateString(
      value,
      field: field,
      minLength: minLength,
      maxLength: maxLength,
      maxGraphemes: maxGraphemes
    )
  }

  static func validateBytes(
    _ value: Bytes?,
    field: String,
    maxLength: Int
  ) throws {
    guard let value else { return }
    let count = value.data.count
    if count > maxLength {
      throw BluemojiValidationError.bytesTooLong(
        field: field,
        maxLength: maxLength,
        actual: count
      )
    }
  }

  static func validateArray<T>(
    _ value: [T],
    field: String,
    maxLength: Int
  ) throws {
    if value.count > maxLength {
      throw BluemojiValidationError.arrayTooLong(
        field: field,
        maxLength: maxLength,
        actual: value.count
      )
    }
  }

  static func validateInteger(
    _ value: Int,
    field: String,
    minimum: Int? = nil,
    maximum: Int? = nil
  ) throws {
    if let minimum, value < minimum {
      throw BluemojiValidationError.integerTooSmall(
        field: field,
        minimum: minimum,
        actual: value
      )
    }
    if let maximum, value > maximum {
      throw BluemojiValidationError.integerTooLarge(
        field: field,
        maximum: maximum,
        actual: value
      )
    }
  }

  static func validateOptionalInteger(
    _ value: Int?,
    field: String,
    minimum: Int? = nil,
    maximum: Int? = nil
  ) throws {
    guard let value else { return }
    try validateInteger(value, field: field, minimum: minimum, maximum: maximum)
  }

  static func validateBlob(
    _ value: Blob?,
    field: String,
    maxSize: Int? = nil,
    accept: [String]? = nil
  ) throws {
    guard let value else { return }
    if value.size < 0 {
      throw BluemojiValidationError.invalidBlobSize(
        field: field,
        actual: value.size
      )
    }
    if let maxSize, value.size > maxSize {
      throw BluemojiValidationError.blobTooLarge(
        field: field,
        maxSize: maxSize,
        actual: value.size
      )
    }
    if let accept, !isAcceptedMimeType(value.mimeType, patterns: accept) {
      throw BluemojiValidationError.blobMimeTypeNotAccepted(
        field: field,
        mimeType: value.mimeType,
        accepted: accept
      )
    }
  }

  static func validateDID(_ value: String, field: String) throws {
    do {
      _ = try DID(didString: value)
    } catch {
      throw BluemojiValidationError.invalidDID(field: field, value: value)
    }
  }

  static func validateHandle(_ value: String, field: String) throws {
    do {
      _ = try Handle(handleString: value)
    } catch {
      throw BluemojiValidationError.invalidHandle(field: field, value: value)
    }
  }
}
