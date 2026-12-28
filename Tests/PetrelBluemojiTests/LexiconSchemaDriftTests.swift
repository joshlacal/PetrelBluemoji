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

    /// Every constraint declared across `lexicons/blue/moji/**/*.json` that has a
    /// corresponding `BluemojiValidatable` rule and unit test in `ValidationTests.swift`.
    /// Adding or modifying a constraint in any lexicon JSON without updating validation
    /// and this registry will fail `allDeclaredLexiconConstraintsAreCovered()`.
    private static let coveredConstraints: Set<String> = [
        // blue.moji.collection.defs (5)
        "blue.moji.collection.defs :: defs.collectionView.properties.name :: minLength",
        "blue.moji.collection.defs :: defs.collectionView.properties.name :: maxLength",
        "blue.moji.collection.defs :: defs.collectionView.properties.description :: maxLength",
        "blue.moji.collection.defs :: defs.collectionView.properties.description :: maxGraphemes",
        "blue.moji.collection.defs :: defs.collectionView.properties.collectionItemCount :: minimum",

        // blue.moji.collection.item (12)
        "blue.moji.collection.item :: defs.main.record.properties.fallbackText :: maxGraphemes",
        "blue.moji.collection.item :: defs.main.record.properties.fallbackText :: maxLength",
        "blue.moji.collection.item :: defs.itemView.properties.fallbackText :: maxGraphemes",
        "blue.moji.collection.item :: defs.itemView.properties.fallbackText :: maxLength",
        "blue.moji.collection.item :: defs.formats_v0.properties.original :: maxSize",
        "blue.moji.collection.item :: defs.formats_v0.properties.original :: accept",
        "blue.moji.collection.item :: defs.formats_v1.properties.original :: maxSize",
        "blue.moji.collection.item :: defs.formats_v1.properties.original :: accept",
        "blue.moji.collection.item :: defs.blob_sticker :: maxSize",
        "blue.moji.collection.item :: defs.blob_v1 :: maxSize",
        "blue.moji.collection.item :: defs.blob_v0 :: maxSize",
        "blue.moji.collection.item :: defs.bytes_v0 :: maxLength",

        // blue.moji.collection.listCollection (2)
        "blue.moji.collection.listCollection :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.collection.listCollection :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.collection.saveToCollection (1)
        "blue.moji.collection.saveToCollection :: defs.main.input.schema.properties.name :: maxLength",

        // blue.moji.collection.searchItems (4)
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.q :: minLength",
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.q :: maxLength",
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.collection.searchItems :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.collection.transcodeAnimation (3)
        "blue.moji.collection.transcodeAnimation :: defs.main.input.schema.properties.data :: maxLength",
        "blue.moji.collection.transcodeAnimation :: defs.main.output.schema.properties.webp128 :: maxLength",
        "blue.moji.collection.transcodeAnimation :: defs.main.output.schema.properties.webp512 :: maxLength",

        // blue.moji.feed.defs (1)
        "blue.moji.feed.defs :: defs.reactionGroup.properties.count :: minimum",

        // blue.moji.feed.getReactionCounts (1)
        "blue.moji.feed.getReactionCounts :: defs.main.parameters.properties.uris :: maxLength",

        // blue.moji.feed.getReactions (2)
        "blue.moji.feed.getReactions :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.feed.getReactions :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.feed.getTrending (2)
        "blue.moji.feed.getTrending :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.feed.getTrending :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.packs.defs (10)
        "blue.moji.packs.defs :: defs.packViewBasic.properties.name :: minLength",
        "blue.moji.packs.defs :: defs.packViewBasic.properties.name :: maxLength",
        "blue.moji.packs.defs :: defs.packViewBasic.properties.description :: maxLength",
        "blue.moji.packs.defs :: defs.packViewBasic.properties.description :: maxGraphemes",
        "blue.moji.packs.defs :: defs.packViewBasic.properties.itemCount :: minimum",
        "blue.moji.packs.defs :: defs.packView.properties.name :: minLength",
        "blue.moji.packs.defs :: defs.packView.properties.name :: maxLength",
        "blue.moji.packs.defs :: defs.packView.properties.description :: maxLength",
        "blue.moji.packs.defs :: defs.packView.properties.description :: maxGraphemes",
        "blue.moji.packs.defs :: defs.packView.properties.packItemCount :: minimum",

        // blue.moji.packs.getActorPacks (2)
        "blue.moji.packs.getActorPacks :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.packs.getActorPacks :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.packs.getPack (2)
        "blue.moji.packs.getPack :: defs.main.parameters.properties.limit :: minimum",
        "blue.moji.packs.getPack :: defs.main.parameters.properties.limit :: maximum",

        // blue.moji.packs.getPacks (1)
        "blue.moji.packs.getPacks :: defs.main.parameters.properties.uris :: maxLength",

        // blue.moji.packs.pack (6)
        "blue.moji.packs.pack :: defs.main.record.properties.name :: minLength",
        "blue.moji.packs.pack :: defs.main.record.properties.name :: maxLength",
        "blue.moji.packs.pack :: defs.main.record.properties.description :: maxLength",
        "blue.moji.packs.pack :: defs.main.record.properties.description :: maxGraphemes",
        "blue.moji.packs.pack :: defs.main.record.properties.icon :: maxSize",
        "blue.moji.packs.pack :: defs.main.record.properties.icon :: accept",
    ]

    private static func lexiconsRootURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // PetrelBluemojiTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // package root
            .appendingPathComponent("lexicons/blue/moji", isDirectory: true)
    }

    private static func collectConstraints(
        in value: Any,
        path: String,
        lexiconId: String,
        into results: inout Set<String>
    ) {
        if let dict = value as? [String: Any] {
            for key in constraintKeys where dict[key] != nil {
                results.insert("\(lexiconId) :: \(path) :: \(key)")
            }
            for (key, child) in dict {
                let nextPath = path.isEmpty ? key : "\(path).\(key)"
                collectConstraints(in: child, path: nextPath, lexiconId: lexiconId, into: &results)
            }
        } else if let array = value as? [Any] {
            for (index, child) in array.enumerated() {
                collectConstraints(in: child, path: "\(path)[\(index)]", lexiconId: lexiconId, into: &results)
            }
        }
    }

    @Test("Every constraint declared in lexicons/blue/moji/*.json has validation coverage")
    func allDeclaredLexiconConstraintsAreCovered() throws {
        let root = Self.lexiconsRootURL()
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

        var discovered: Set<String> = []
        for fileURL in jsonFiles {
            let data = try Data(contentsOf: fileURL)
            let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            let lexiconId = try #require(object["id"] as? String)
            Self.collectConstraints(in: object, path: "", lexiconId: lexiconId, into: &discovered)
        }

        let missingCoverage = discovered.subtracting(Self.coveredConstraints).sorted()
        let staleCoverage = Self.coveredConstraints.subtracting(discovered).sorted()
        #expect(missingCoverage.isEmpty, "Uncovered lexicon constraints: \(missingCoverage)")
        #expect(staleCoverage.isEmpty, "Stale constraint entries no longer in schemas: \(staleCoverage)")
        #expect(discovered.count == 54)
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
