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
public enum BluemojiValidationError: Error, Equatable, Sendable, LocalizedError, CustomStringConvertible {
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
        case let .stringTooShort(field, minLength, actual):
            return "\(field) UTF-8 byte length \(actual) is below minimum \(minLength)"
        case let .stringTooLong(field, maxLength, actual):
            return "\(field) UTF-8 byte length \(actual) exceeds maximum \(maxLength)"
        case let .tooManyGraphemes(field, maxGraphemes, actual):
            return "\(field) grapheme count \(actual) exceeds maximum \(maxGraphemes)"
        case let .bytesTooLong(field, maxLength, actual):
            return "\(field) byte length \(actual) exceeds maximum \(maxLength)"
        case let .arrayTooLong(field, maxLength, actual):
            return "\(field) element count \(actual) exceeds maximum \(maxLength)"
        case let .integerTooSmall(field, minimum, actual):
            return "\(field) value \(actual) is below minimum \(minimum)"
        case let .integerTooLarge(field, maximum, actual):
            return "\(field) value \(actual) exceeds maximum \(maximum)"
        case let .blobTooLarge(field, maxSize, actual):
            return "\(field) blob size \(actual) exceeds maximum \(maxSize)"
        case let .blobMimeTypeNotAccepted(field, mimeType, accepted):
            return "\(field) blob MIME type '\(mimeType)' is not accepted (expected: \(accepted.joined(separator: ", ")))"
        case let .invalidDID(field, value):
            return "\(field) value '\(value)' is not a valid AT Protocol DID"
        case let .invalidHandle(field, value):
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
    /// (for example `; charset=utf-8`). Both the MIME type and each pattern must have a
    /// non-empty `type` and `subtype` separated by a single `/`.
    public static func isAcceptedMimeType(_ mimeType: String, patterns: [String]) -> Bool {
        guard let (type, subtype) = parseMimeType(mimeType) else {
            return false
        }
        for pattern in patterns {
            guard let (patternType, patternSubtype) = parseMimeType(pattern) else {
                continue
            }
            if patternType == "*" && patternSubtype == "*" {
                return true
            }
            if patternSubtype == "*" {
                if type == patternType {
                    return true
                }
            } else if type == patternType && subtype == patternSubtype {
                return true
            }
        }
        return false
    }

    private static func parseMimeType(_ raw: String) -> (String, String)? {
        let base = raw.split(separator: ";", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""
        let trimmed = base.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }
        let type = String(parts[0])
        let subtype = String(parts[1])
        guard !type.isEmpty, !subtype.isEmpty else { return nil }
        guard !type.contains(where: \.isWhitespace), !subtype.contains(where: \.isWhitespace) else {
            return nil
        }
        return (type, subtype)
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
