import Foundation
import Testing

@Suite("Lexicon Schema Drift")
struct LexiconSchemaDriftTests {
    private static let constraintKeys: Set<String> = [
        "maxSize",
        "accept",
        "minLength",
        "maxLength",
        "maxGraphemes",
        "minGraphemes",
        "minimum",
        "maximum",
    ]

    enum ConstraintValue: Equatable, CustomStringConvertible {
        case int(Int)
        case stringArray([String])
        case other(String)

        var description: String {
            switch self {
            case let .int(value):
                "\(value)"
            case let .stringArray(values):
                "[\(values.map { "\"\($0)\"" }.joined(separator: ", "))]"
            case let .other(raw):
                raw
            }
        }
    }

    struct ConstraintDrift: Equatable {
        let missingCoverage: [String]
        let staleCoverage: [String]
        let mismatchedValues: [String]
    }

    /// Every constraint declared across `lexicons/blue/moji/**/*.json` along with its
    /// expected value, backed by a corresponding `BluemojiValidatable` rule and unit test
    /// in `ValidationTests.swift`. Adding, removing, or changing any constraint value in
    /// any lexicon JSON without updating validation and this registry will fail
    /// `allDeclaredLexiconConstraintsAreCovered()`.
    private static let coveredConstraints: [String: ConstraintValue] = [
        // blue.moji.collection.defs (5)
        "blue.moji.collection.defs :: defs.collectionView.properties.name :: minLength": .int(1),
        "blue.moji.collection.defs :: defs.collectionView.properties.name :: maxLength": .int(64),
        "blue.moji.collection.defs :: defs.collectionView.properties.description :: maxLength": .int(3000),
        "blue.moji.collection.defs :: defs.collectionView.properties.description :: maxGraphemes": .int(300),
        "blue.moji.collection.defs :: defs.collectionView.properties.collectionItemCount :: minimum": .int(0),

        // blue.moji.collection.item (12)
        "blue.moji.collection.item :: defs.main.record.properties.fallbackText :: maxGraphemes": .int(1),
        "blue.moji.collection.item :: defs.main.record.properties.fallbackText :: maxLength": .int(64),
        "blue.moji.collection.item :: defs.itemView.properties.fallbackText :: maxGraphemes": .int(1),
        "blue.moji.collection.item :: defs.itemView.properties.fallbackText :: maxLength": .int(64),
        "blue.moji.collection.item :: defs.formats_v0.properties.original :: maxSize": .int(1_000_000),
        "blue.moji.collection.item :: defs.formats_v0.properties.original :: accept": .stringArray(["image/*", "application/lottie+zip"]),
        "blue.moji.collection.item :: defs.formats_v1.properties.original :: maxSize": .int(1_000_000),
        "blue.moji.collection.item :: defs.formats_v1.properties.original :: accept": .stringArray(["image/*", "application/lottie+zip"]),
        "blue.moji.collection.item :: defs.blob_sticker :: maxSize": .int(512_000),
        "blue.moji.collection.item :: defs.blob_v1 :: maxSize": .int(128_000),
        "blue.moji.collection.item :: defs.blob_v0 :: maxSize": .int(262_144),
        "blue.moji.collection.item :: defs.bytes_v0 :: maxLength": .int(65_536),

        // blue.moji.collection.listCollection (2)
        "blue.moji.collection.listCollection :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.collection.listCollection :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.collection.saveToCollection (1)
        "blue.moji.collection.saveToCollection :: defs.main.input.schema.properties.name :: maxLength": .int(512),

        // blue.moji.collection.searchItems (4)
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.q :: minLength": .int(1),
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.q :: maxLength": .int(100),
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.collection.transcodeAnimation (3)
        "blue.moji.collection.transcodeAnimation :: defs.main.input.schema.properties.data :: maxLength": .int(1_333_336),
        "blue.moji.collection.transcodeAnimation :: defs.main.output.schema.properties.webp128 :: maxLength": .int(170_668),
        "blue.moji.collection.transcodeAnimation :: defs.main.output.schema.properties.webp512 :: maxLength": .int(682_668),

        // blue.moji.feed.defs (1)
        "blue.moji.feed.defs :: defs.reactionGroup.properties.count :: minimum": .int(0),

        // blue.moji.feed.getReactionCounts (1)
        "blue.moji.feed.getReactionCounts :: defs.main.parameters.properties.uris :: maxLength": .int(50),

        // blue.moji.feed.getReactions (2)
        "blue.moji.feed.getReactions :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.feed.getReactions :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.feed.getTrending (2)
        "blue.moji.feed.getTrending :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.feed.getTrending :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.packs.defs (10)
        "blue.moji.packs.defs :: defs.packViewBasic.properties.name :: minLength": .int(1),
        "blue.moji.packs.defs :: defs.packViewBasic.properties.name :: maxLength": .int(64),
        "blue.moji.packs.defs :: defs.packViewBasic.properties.description :: maxLength": .int(3000),
        "blue.moji.packs.defs :: defs.packViewBasic.properties.description :: maxGraphemes": .int(300),
        "blue.moji.packs.defs :: defs.packViewBasic.properties.itemCount :: minimum": .int(0),
        "blue.moji.packs.defs :: defs.packView.properties.name :: minLength": .int(1),
        "blue.moji.packs.defs :: defs.packView.properties.name :: maxLength": .int(64),
        "blue.moji.packs.defs :: defs.packView.properties.description :: maxLength": .int(3000),
        "blue.moji.packs.defs :: defs.packView.properties.description :: maxGraphemes": .int(300),
        "blue.moji.packs.defs :: defs.packView.properties.packItemCount :: minimum": .int(0),

        // blue.moji.packs.getActorPacks (2)
        "blue.moji.packs.getActorPacks :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.packs.getActorPacks :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.packs.getPack (2)
        "blue.moji.packs.getPack :: defs.main.parameters.properties.limit :: minimum": .int(1),
        "blue.moji.packs.getPack :: defs.main.parameters.properties.limit :: maximum": .int(100),

        // blue.moji.packs.getPacks (1)
        "blue.moji.packs.getPacks :: defs.main.parameters.properties.uris :: maxLength": .int(25),

        // blue.moji.packs.pack (6)
        "blue.moji.packs.pack :: defs.main.record.properties.name :: minLength": .int(1),
        "blue.moji.packs.pack :: defs.main.record.properties.name :: maxLength": .int(64),
        "blue.moji.packs.pack :: defs.main.record.properties.description :: maxLength": .int(3000),
        "blue.moji.packs.pack :: defs.main.record.properties.description :: maxGraphemes": .int(300),
        "blue.moji.packs.pack :: defs.main.record.properties.icon :: maxSize": .int(1_000_000),
        "blue.moji.packs.pack :: defs.main.record.properties.icon :: accept": .stringArray(["image/png", "image/jpeg"]),
    ]

    private static func lexiconsRootURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // PetrelBluemojiTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // package root
            .appendingPathComponent("lexicons/blue/moji", isDirectory: true)
    }

    private enum JSONValue: Decodable, Equatable {
        case object([String: JSONValue])
        case array([JSONValue])
        case string(String)
        case int(Int)
        case double(Double)
        case bool(Bool)
        case null

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if container.decodeNil() {
                self = .null
            } else if let bool = try? container.decode(Bool.self) {
                self = .bool(bool)
            } else if let int = try? container.decode(Int.self) {
                self = .int(int)
            } else if let double = try? container.decode(Double.self) {
                self = .double(double)
            } else if let string = try? container.decode(String.self) {
                self = .string(string)
            } else if let array = try? container.decode([JSONValue].self) {
                self = .array(array)
            } else if let object = try? container.decode([String: JSONValue].self) {
                self = .object(object)
            } else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value")
            }
        }
    }

    private static func parseConstraintValue(_ rawValue: JSONValue) -> ConstraintValue {
        switch rawValue {
        case let .int(intValue):
            return .int(intValue)
        case let .array(elements):
            let strings = elements.compactMap { element -> String? in
                if case let .string(value) = element {
                    return value
                }
                return nil
            }
            if strings.count == elements.count {
                return .stringArray(strings)
            }
            return .other(String(describing: rawValue))
        default:
            return .other(String(describing: rawValue))
        }
    }

    private static func collectConstraints(
        in value: JSONValue,
        path: String,
        lexiconId: String,
        into results: inout [String: ConstraintValue]
    ) {
        switch value {
        case let .object(dict):
            for key in constraintKeys {
                if let rawValue = dict[key] {
                    results["\(lexiconId) :: \(path) :: \(key)"] = parseConstraintValue(rawValue)
                }
            }
            for (key, child) in dict {
                let nextPath = path.isEmpty ? key : "\(path).\(key)"
                collectConstraints(in: child, path: nextPath, lexiconId: lexiconId, into: &results)
            }
        case let .array(array):
            for (index, child) in array.enumerated() {
                collectConstraints(in: child, path: "\(path)[\(index)]", lexiconId: lexiconId, into: &results)
            }
        default:
            break
        }
    }

    private static func loadLexiconDocuments(at root: URL) throws -> [(id: String, value: JSONValue)] {
        let enumerator = try #require(
            FileManager.default.enumerator(
                at: root,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            )
        )

        var jsonFiles: [URL] = []
        for case let fileURL as URL in enumerator where fileURL.pathExtension == "json" {
            jsonFiles.append(fileURL)
        }
        #expect(!jsonFiles.isEmpty)

        let decoder = JSONDecoder()
        return try jsonFiles.map { fileURL in
            let data = try Data(contentsOf: fileURL)
            let decoded = try decoder.decode(JSONValue.self, from: data)
            guard case let .object(dict) = decoded, case let .string(lexiconId) = dict["id"] else {
                Issue.record("Missing string id in \(fileURL.path)")
                return (id: "", value: decoded)
            }
            return (id: lexiconId, value: decoded)
        }
    }

    private static func replacingValue(
        in root: JSONValue,
        at path: [String],
        with newValue: JSONValue
    ) -> JSONValue {
        guard let first = path.first else {
            return newValue
        }
        guard case var .object(dict) = root, let child = dict[first] else {
            Issue.record("Missing JSON path segment: \(first)")
            return root
        }
        dict[first] = replacingValue(in: child, at: Array(path.dropFirst()), with: newValue)
        return .object(dict)
    }

    private static func detectDrift(
        discovered: [String: ConstraintValue],
        expected: [String: ConstraintValue]
    ) -> ConstraintDrift {
        let discoveredKeys = Set(discovered.keys)
        let expectedKeys = Set(expected.keys)
        let missingCoverage = discoveredKeys.subtracting(expectedKeys).sorted()
        let staleCoverage = expectedKeys.subtracting(discoveredKeys).sorted()
        let mismatchedValues = discoveredKeys.intersection(expectedKeys).sorted().compactMap { key -> String? in
            guard let actual = discovered[key], let expectedValue = expected[key], actual != expectedValue else {
                return nil
            }
            return "\(key) (expected \(expectedValue), got \(actual))"
        }
        return ConstraintDrift(
            missingCoverage: missingCoverage,
            staleCoverage: staleCoverage,
            mismatchedValues: mismatchedValues
        )
    }

    @Test("Every constraint declared in lexicons/blue/moji/*.json matches expected path, key, and value")
    func allDeclaredLexiconConstraintsAreCovered() throws {
        let documents = try Self.loadLexiconDocuments(at: Self.lexiconsRootURL())
        #expect(documents.count == 21)

        var discovered: [String: ConstraintValue] = [:]
        for document in documents {
            Self.collectConstraints(in: document.value, path: "", lexiconId: document.id, into: &discovered)
        }

        let drift = Self.detectDrift(discovered: discovered, expected: Self.coveredConstraints)
        #expect(drift.missingCoverage.isEmpty, "Uncovered lexicon constraints: \(drift.missingCoverage)")
        #expect(drift.staleCoverage.isEmpty, "Stale constraint entries no longer in schemas: \(drift.staleCoverage)")
        #expect(drift.mismatchedValues.isEmpty, "Lexicon constraint value drift: \(drift.mismatchedValues)")
        #expect(discovered.count == 54)
    }

    @Test("In-place numeric bound and MIME accept array changes are detected as value drift")
    func inPlaceConstraintValueChangeIsDetected() throws {
        let documents = try Self.loadLexiconDocuments(at: Self.lexiconsRootURL())

        // Mutate blue.moji.collection.item -> defs.main.record.properties.fallbackText.maxLength (64 -> 65)
        // and defs.formats_v0.properties.original.accept in memory without changing any constraint path or key.
        var mutatedDiscovered: [String: ConstraintValue] = [:]
        for document in documents {
            var value = document.value
            if document.id == "blue.moji.collection.item" {
                value = Self.replacingValue(
                    in: value,
                    at: ["defs", "main", "record", "properties", "fallbackText", "maxLength"],
                    with: .int(65)
                )
                value = Self.replacingValue(
                    in: value,
                    at: ["defs", "formats_v0", "properties", "original", "accept"],
                    with: .array([.string("image/*")])
                )
            }
            Self.collectConstraints(in: value, path: "", lexiconId: document.id, into: &mutatedDiscovered)
        }

        let drift = Self.detectDrift(discovered: mutatedDiscovered, expected: Self.coveredConstraints)
        #expect(mutatedDiscovered.count == Self.coveredConstraints.count)
        #expect(drift.missingCoverage.isEmpty)
        #expect(drift.staleCoverage.isEmpty)
        #expect(drift.mismatchedValues == [
            "blue.moji.collection.item :: defs.formats_v0.properties.original :: accept (expected [\"image/*\", \"application/lottie+zip\"], got [\"image/*\"])",
            "blue.moji.collection.item :: defs.main.record.properties.fallbackText :: maxLength (expected 64, got 65)",
        ])
    }

    @Test("Every string default declared in lexicons satisfies its own length and grapheme constraints")
    func stringDefaultsSatisfyDeclaredConstraints() throws {
        let root = Self.lexiconsRootURL()
        let enumerator = try #require(
            FileManager.default.enumerator(
                at: root,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            )
        )

        var checkedDefaults = 0

        func inspect(_ value: Any, path: String) {
            if let dict = value as? [String: Any] {
                if dict["type"] as? String == "string", let defaultValue = dict["default"] as? String {
                    checkedDefaults += 1
                    if let minLength = dict["minLength"] as? Int {
                        #expect(defaultValue.utf8.count >= minLength, "\(path): default UTF-8 length below minLength")
                    }
                    if let maxLength = dict["maxLength"] as? Int {
                        #expect(defaultValue.utf8.count <= maxLength, "\(path): default UTF-8 length exceeds maxLength")
                    }
                    if let maxGraphemes = dict["maxGraphemes"] as? Int {
                        #expect(defaultValue.count <= maxGraphemes, "\(path): default grapheme count exceeds maxGraphemes")
                    }
                }
                for (key, child) in dict {
                    inspect(child, path: path.isEmpty ? key : "\(path).\(key)")
                }
            } else if let array = value as? [Any] {
                for (index, child) in array.enumerated() {
                    inspect(child, path: "\(path)[\(index)]")
                }
            }
        }

        for case let fileURL as URL in enumerator where fileURL.pathExtension == "json" {
            let data = try Data(contentsOf: fileURL)
            let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            let lexiconId = try #require(object["id"] as? String)
            inspect(object, path: lexiconId)
        }

        #expect(checkedDefaults >= 2)
    }
}
