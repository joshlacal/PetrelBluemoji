import Foundation
import Petrel
import PetrelBluemoji
import Testing

// MARK: - Test Fixtures

private enum ModerationFixtures {
  static let did = "did:plc:kmzpsik7s5y5fwu7nnkngfx4"
  static let handle = "alice.bsky.social"
  static let cid = "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm"
  static let date = "2026-07-08T19:13:10.369Z"
  static let itemURI = "at://\(did)/blue.moji.collection.item/wave"
  static let collectionURI = "at://\(did)/blue.moji.collection.defs/main"
  static let packURI = "at://\(did)/blue.moji.packs.pack/3l2pack"
  static let packItemURI = "at://\(did)/blue.moji.packs.packitem/3l2item"
  static let reactionURI = "at://\(did)/blue.moji.feed.reaction/3l2react"
  static let postURI = "at://\(did)/app.bsky.feed.post/3l2post"
  static let imageURL = "https://example.com/sticker.png"

  static let blob = """
    {"$type":"blob","ref":{"$link":"\(cid)"},"mimeType":"image/png","size":21278}
    """

  static let profile = """
    {"did":"\(did)","handle":"\(handle)"}
    """

  static let itemFormatsV1 = """
    {"$type":"blue.moji.collection.item#formats_v1","png_128":\(blob)}
    """

  static let facetFormatsV1 = """
    {"$type":"blue.moji.richtext.facet#formats_v1","png_128":"\(cid)"}
    """

  static let validLabelArray = """
    [{"src":"\(did)","uri":"\(itemURI)","val":"nudity","cts":"\(date)"}]
    """

  static let validSelfLabels = """
    {"$type":"com.atproto.label.defs#selfLabels","values":[{"val":"spoiler"}]}
    """

  static let malformedLabelArray = """
    [{"val":"warn"}]
    """

  static let malformedSelfLabels = """
    "not-a-labels-object"
    """

  static let malformedAdultOnly = """
    "yes"
    """

  static func decode<T: Decodable>(_ type: T.Type, json: String) throws -> T {
    try JSONDecoder().decode(T.self, from: Data(json.utf8))
  }

  static func collectionViewJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.collection.defs#collectionView",
      "uri": "\(collectionURI)",
      "cid": "\(cid)",
      "creator": \(profile),
      "name": "My Collection",
      "indexedAt": "\(date)"\(extra)
    }
    """
  }

  static func collectionItemJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.collection.item",
      "name": ":wave:",
      "createdAt": "\(date)",
      "formats": \(itemFormatsV1)\(extra)
    }
    """
  }

  static func itemViewJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.collection.item#itemView",
      "uri": "\(itemURI)",
      "cid": "\(cid)",
      "did": "\(did)",
      "name": ":wave:",
      "formats": \(itemFormatsV1)\(extra)
    }
    """
  }

  static func packViewBasicJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.packs.defs#packViewBasic",
      "uri": "\(packURI)",
      "cid": "\(cid)",
      "name": "Wave Pack"\(extra)
    }
    """
  }

  static func packViewJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.packs.defs#packView",
      "uri": "\(packURI)",
      "cid": "\(cid)",
      "creator": \(profile),
      "name": "Wave Pack",
      "indexedAt": "\(date)"\(extra)
    }
    """
  }

  static func packRecordJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.packs.pack",
      "name": "Wave Pack",
      "createdAt": "\(date)"\(extra)
    }
    """
  }

  static func emojiRefJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.feed.reaction#emojiRef",
      "uri": "\(itemURI)",
      "cid": "\(cid)",
      "name": ":wave:",
      "formats": \(facetFormatsV1)\(extra)
    }
    """
  }

  static func viewStickerJSON(extra: String = "") -> String {
    """
    {
      "$type": "blue.moji.embed.sticker#viewSticker",
      "fullsize": "\(imageURL)",
      "name": ":wave:"\(extra)
    }
    """
  }

  static func reactionGroupJSON(emojiExtra: String = "") -> String {
    """
    {
      "$type": "blue.moji.feed.defs#reactionGroup",
      "emoji": \(emojiRefJSON(extra: emojiExtra)),
      "count": 1
    }
    """
  }

  static func reactionViewJSON(emojiExtra: String = "") -> String {
    """
    {
      "$type": "blue.moji.feed.defs#reactionView",
      "uri": "\(reactionURI)",
      "actor": \(profile),
      "emoji": \(emojiRefJSON(extra: emojiExtra)),
      "createdAt": "\(date)"
    }
    """
  }

  static func packItemViewJSON(itemExtra: String = "") -> String {
    """
    {
      "$type": "blue.moji.packs.defs#packItemView",
      "uri": "\(packItemURI)",
      "subject": \(itemViewJSON(extra: itemExtra))
    }
    """
  }
}

// MARK: - Fail-Closed Moderation Validation Tests

@Suite("Fail-Closed Moderation Validation")
struct FailClosedModerationValidationTests {
  @Test("malformedField error description includes the Lexicon field path")
  func malformedFieldDescriptionIncludesFieldPath() {
    let error = BluemojiValidationError.malformedField(
      field: "blue.moji.collection.item#itemView.labels"
    )
    #expect(error.description.contains("blue.moji.collection.item#itemView.labels"))
    #expect(error.errorDescription == error.description)
  }

  @Test("All eight moderation-bearing models fail closed on malformed labels and adultOnly")
  func allModerationBearingModelsFailClosed() throws {
    // 1. BlueMojiCollectionDefs.CollectionView
    let badCollectionView = try ModerationFixtures.decode(
      BlueMojiCollectionDefs.CollectionView.self,
      json: ModerationFixtures.collectionViewJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badCollectionView.labels == nil)
    #expect(badCollectionView.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.defs#collectionView.labels"
      )
    ) {
      try badCollectionView.validate()
    }

    // 2. BlueMojiCollectionItem
    let badCollectionItemLabels = try ModerationFixtures.decode(
      BlueMojiCollectionItem.self,
      json: ModerationFixtures.collectionItemJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedSelfLabels)"
      )
    )
    #expect(badCollectionItemLabels.labels == nil)
    #expect(badCollectionItemLabels.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item.labels"
      )
    ) {
      try badCollectionItemLabels.validate()
    }

    let badCollectionItemAdultOnly = try ModerationFixtures.decode(
      BlueMojiCollectionItem.self,
      json: ModerationFixtures.collectionItemJSON(
        extra: ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"
      )
    )
    #expect(badCollectionItemAdultOnly.adultOnly == nil)
    #expect(badCollectionItemAdultOnly.extraFields["adultOnly"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item.adultOnly"
      )
    ) {
      try badCollectionItemAdultOnly.validate()
    }

    // 3. BlueMojiCollectionItem.ItemView
    let badItemViewLabels = try ModerationFixtures.decode(
      BlueMojiCollectionItem.ItemView.self,
      json: ModerationFixtures.itemViewJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badItemViewLabels.labels == nil)
    #expect(badItemViewLabels.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.labels"
      )
    ) {
      try badItemViewLabels.validate()
    }

    let badItemViewAdultOnly = try ModerationFixtures.decode(
      BlueMojiCollectionItem.ItemView.self,
      json: ModerationFixtures.itemViewJSON(
        extra: ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"
      )
    )
    #expect(badItemViewAdultOnly.adultOnly == nil)
    #expect(badItemViewAdultOnly.extraFields["adultOnly"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try badItemViewAdultOnly.validate()
    }

    // 4. BlueMojiPacksDefs.PackViewBasic
    let badPackViewBasic = try ModerationFixtures.decode(
      BlueMojiPacksDefs.PackViewBasic.self,
      json: ModerationFixtures.packViewBasicJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badPackViewBasic.labels == nil)
    #expect(badPackViewBasic.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.defs#packViewBasic.labels"
      )
    ) {
      try badPackViewBasic.validate()
    }

    // 5. BlueMojiPacksDefs.PackView
    let badPackView = try ModerationFixtures.decode(
      BlueMojiPacksDefs.PackView.self,
      json: ModerationFixtures.packViewJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badPackView.labels == nil)
    #expect(badPackView.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.defs#packView.labels"
      )
    ) {
      try badPackView.validate()
    }

    // 6. BlueMojiPacksPack
    let badPackRecordLabels = try ModerationFixtures.decode(
      BlueMojiPacksPack.self,
      json: ModerationFixtures.packRecordJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedSelfLabels)"
      )
    )
    #expect(badPackRecordLabels.labels == nil)
    #expect(badPackRecordLabels.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.pack.labels"
      )
    ) {
      try badPackRecordLabels.validate()
    }

    let badPackRecordAdultOnly = try ModerationFixtures.decode(
      BlueMojiPacksPack.self,
      json: ModerationFixtures.packRecordJSON(
        extra: ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"
      )
    )
    #expect(badPackRecordAdultOnly.adultOnly == nil)
    #expect(badPackRecordAdultOnly.extraFields["adultOnly"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.pack.adultOnly"
      )
    ) {
      try badPackRecordAdultOnly.validate()
    }

    // 7. BlueMojiFeedReaction.EmojiRef
    let badEmojiRefLabels = try ModerationFixtures.decode(
      BlueMojiFeedReaction.EmojiRef.self,
      json: ModerationFixtures.emojiRefJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badEmojiRefLabels.labels == nil)
    #expect(badEmojiRefLabels.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badEmojiRefLabels.validate()
    }

    let badEmojiRefAdultOnly = try ModerationFixtures.decode(
      BlueMojiFeedReaction.EmojiRef.self,
      json: ModerationFixtures.emojiRefJSON(
        extra: ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"
      )
    )
    #expect(badEmojiRefAdultOnly.adultOnly == nil)
    #expect(badEmojiRefAdultOnly.extraFields["adultOnly"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.adultOnly"
      )
    ) {
      try badEmojiRefAdultOnly.validate()
    }

    // 8. BlueMojiEmbedSticker.ViewSticker
    let badViewSticker = try ModerationFixtures.decode(
      BlueMojiEmbedSticker.ViewSticker.self,
      json: ModerationFixtures.viewStickerJSON(
        extra: ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
      )
    )
    #expect(badViewSticker.labels == nil)
    #expect(badViewSticker.extraFields["labels"] != nil)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.embed.sticker#viewSticker.labels"
      )
    ) {
      try badViewSticker.validate()
    }
  }

  @Test("Valid moderation fields and unrelated unknown extraFields pass validation")
  func validModerationAndUnknownExtraFieldsPass() throws {
    let validLabelsExtra =
      ", \"labels\": \(ModerationFixtures.validLabelArray), \"futureField\": \"ok\""
    let validSelfLabelsExtra =
      ", \"adultOnly\": true, \"labels\": \(ModerationFixtures.validSelfLabels)"
      + ", \"futureField\": \"ok\""
    let validAdultLabelsExtra =
      ", \"adultOnly\": true, \"labels\": \(ModerationFixtures.validLabelArray)"
      + ", \"futureField\": \"ok\""
    let validPackExtra =
      ", \"adultOnly\": false, \"labels\": \(ModerationFixtures.validSelfLabels)"
      + ", \"futureField\": \"ok\""

    let validCollectionView = try ModerationFixtures.decode(
      BlueMojiCollectionDefs.CollectionView.self,
      json: ModerationFixtures.collectionViewJSON(extra: validLabelsExtra)
    )
    #expect(validCollectionView.extraFields["futureField"] != nil)
    try validCollectionView.validate()

    let validCollectionItem = try ModerationFixtures.decode(
      BlueMojiCollectionItem.self,
      json: ModerationFixtures.collectionItemJSON(extra: validSelfLabelsExtra)
    )
    #expect(validCollectionItem.extraFields["futureField"] != nil)
    try validCollectionItem.validate()

    let validItemView = try ModerationFixtures.decode(
      BlueMojiCollectionItem.ItemView.self,
      json: ModerationFixtures.itemViewJSON(extra: validAdultLabelsExtra)
    )
    #expect(validItemView.extraFields["futureField"] != nil)
    try validItemView.validate()

    let validPackViewBasic = try ModerationFixtures.decode(
      BlueMojiPacksDefs.PackViewBasic.self,
      json: ModerationFixtures.packViewBasicJSON(extra: validLabelsExtra)
    )
    #expect(validPackViewBasic.extraFields["futureField"] != nil)
    try validPackViewBasic.validate()

    let validPackView = try ModerationFixtures.decode(
      BlueMojiPacksDefs.PackView.self,
      json: ModerationFixtures.packViewJSON(extra: validLabelsExtra)
    )
    #expect(validPackView.extraFields["futureField"] != nil)
    try validPackView.validate()

    let validPackRecord = try ModerationFixtures.decode(
      BlueMojiPacksPack.self,
      json: ModerationFixtures.packRecordJSON(extra: validPackExtra)
    )
    #expect(validPackRecord.extraFields["futureField"] != nil)
    try validPackRecord.validate()

    let validEmojiRef = try ModerationFixtures.decode(
      BlueMojiFeedReaction.EmojiRef.self,
      json: ModerationFixtures.emojiRefJSON(extra: validAdultLabelsExtra)
    )
    #expect(validEmojiRef.extraFields["futureField"] != nil)
    try validEmojiRef.validate()

    let validViewSticker = try ModerationFixtures.decode(
      BlueMojiEmbedSticker.ViewSticker.self,
      json: ModerationFixtures.viewStickerJSON(extra: validLabelsExtra)
    )
    #expect(validViewSticker.extraFields["futureField"] != nil)
    try validViewSticker.validate()
  }

  @Test("Container views propagate nested moderation validation errors")
  func containerViewsPropagateValidationErrors() throws {
    let badEmojiExtra = ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
    let badAdultExtra = ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"

    // BlueMojiFeedReaction
    let validReaction = try ModerationFixtures.decode(
      BlueMojiFeedReaction.self,
      json: """
        {
          "$type": "blue.moji.feed.reaction",
          "subject": "\(ModerationFixtures.postURI)",
          "emoji": \(ModerationFixtures.emojiRefJSON()),
          "createdAt": "\(ModerationFixtures.date)"
        }
        """
    )
    try validReaction.validate()

    let badReaction = try ModerationFixtures.decode(
      BlueMojiFeedReaction.self,
      json: """
        {
          "$type": "blue.moji.feed.reaction",
          "subject": "\(ModerationFixtures.postURI)",
          "emoji": \(ModerationFixtures.emojiRefJSON(extra: badEmojiExtra)),
          "createdAt": "\(ModerationFixtures.date)"
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badReaction.validate()
    }

    // BlueMojiFeedDefs.ReactionGroup
    let badGroup = try ModerationFixtures.decode(
      BlueMojiFeedDefs.ReactionGroup.self,
      json: ModerationFixtures.reactionGroupJSON(emojiExtra: badAdultExtra)
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.adultOnly"
      )
    ) {
      try badGroup.validate()
    }

    // BlueMojiFeedDefs.ReactionView
    let validReactionView = try ModerationFixtures.decode(
      BlueMojiFeedDefs.ReactionView.self,
      json: ModerationFixtures.reactionViewJSON()
    )
    try validReactionView.validate()

    let badReactionView = try ModerationFixtures.decode(
      BlueMojiFeedDefs.ReactionView.self,
      json: ModerationFixtures.reactionViewJSON(emojiExtra: badEmojiExtra)
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badReactionView.validate()
    }

    // BlueMojiEmbedSticker.View
    let validStickerView = try ModerationFixtures.decode(
      BlueMojiEmbedSticker.View.self,
      json: """
        {
          "$type": "blue.moji.embed.sticker#view",
          "sticker": \(ModerationFixtures.viewStickerJSON())
        }
        """
    )
    try validStickerView.validate()

    let badStickerView = try ModerationFixtures.decode(
      BlueMojiEmbedSticker.View.self,
      json: """
        {
          "$type": "blue.moji.embed.sticker#view",
          "sticker": \(ModerationFixtures.viewStickerJSON(extra: badEmojiExtra))
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.embed.sticker#viewSticker.labels"
      )
    ) {
      try badStickerView.validate()
    }
  }

  @Test("All eleven XRPC Input and Output wrappers validate nested models")
  func allElevenXRPCWrappersPropagateValidationErrors() throws {
    let badLabelsExtra = ", \"labels\": \(ModerationFixtures.malformedLabelArray)"
    let badAdultExtra = ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"

    // 1. BlueMojiCollectionPutItem.Input
    let validPutItem = try ModerationFixtures.decode(
      BlueMojiCollectionPutItem.Input.self,
      json: """
        {
          "repo": "\(ModerationFixtures.did)",
          "validate": true,
          "item": \(ModerationFixtures.itemViewJSON())
        }
        """
    )
    #expect(validPutItem.validate == true)
    try validPutItem.validate()

    let badPutItem = try ModerationFixtures.decode(
      BlueMojiCollectionPutItem.Input.self,
      json: """
        {
          "repo": "\(ModerationFixtures.did)",
          "validate": false,
          "item": \(ModerationFixtures.itemViewJSON(extra: badLabelsExtra))
        }
        """
    )
    #expect(badPutItem.validate == false)
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.labels"
      )
    ) {
      try badPutItem.validate()
    }

    // 2. BlueMojiCollectionGetItem.Output
    let validGetItem = try ModerationFixtures.decode(
      BlueMojiCollectionGetItem.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.itemURI)",
          "item": \(ModerationFixtures.itemViewJSON())
        }
        """
    )
    try validGetItem.validate()

    let badGetItem = try ModerationFixtures.decode(
      BlueMojiCollectionGetItem.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.itemURI)",
          "item": \(ModerationFixtures.itemViewJSON(extra: badAdultExtra))
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try badGetItem.validate()
    }

    // 3. BlueMojiCollectionListCollection.Output
    let validListCollection = try ModerationFixtures.decode(
      BlueMojiCollectionListCollection.Output.self,
      json: """
        {
          "items": [\(ModerationFixtures.itemViewJSON())]
        }
        """
    )
    try validListCollection.validate()

    let badListCollection = try ModerationFixtures.decode(
      BlueMojiCollectionListCollection.Output.self,
      json: """
        {
          "items": [\(ModerationFixtures.itemViewJSON(extra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.labels"
      )
    ) {
      try badListCollection.validate()
    }

    // 4. BlueMojiCollectionSaveToCollection.Output
    let validSaveToCollection = try ModerationFixtures.decode(
      BlueMojiCollectionSaveToCollection.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.itemURI)",
          "item": \(ModerationFixtures.itemViewJSON())
        }
        """
    )
    try validSaveToCollection.validate()

    let badSaveToCollection = try ModerationFixtures.decode(
      BlueMojiCollectionSaveToCollection.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.itemURI)",
          "item": \(ModerationFixtures.itemViewJSON(extra: badLabelsExtra))
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.labels"
      )
    ) {
      try badSaveToCollection.validate()
    }

    // 5. BlueMojiCollectionSearchItems.Output
    let validSearchItems = try ModerationFixtures.decode(
      BlueMojiCollectionSearchItems.Output.self,
      json: """
        {
          "items": [\(ModerationFixtures.itemViewJSON())]
        }
        """
    )
    try validSearchItems.validate()

    let badSearchItems = try ModerationFixtures.decode(
      BlueMojiCollectionSearchItems.Output.self,
      json: """
        {
          "items": [\(ModerationFixtures.itemViewJSON(extra: badAdultExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try badSearchItems.validate()
    }

    // 6. BlueMojiFeedGetReactionCounts.Output
    let validReactionCounts = try ModerationFixtures.decode(
      BlueMojiFeedGetReactionCounts.Output.self,
      json: """
        {
          "counts": [
            {
              "uri": "\(ModerationFixtures.postURI)",
              "groups": [\(ModerationFixtures.reactionGroupJSON())]
            }
          ]
        }
        """
    )
    try validReactionCounts.validate()

    let badReactionCounts = try ModerationFixtures.decode(
      BlueMojiFeedGetReactionCounts.Output.self,
      json: """
        {
          "counts": [
            {
              "uri": "\(ModerationFixtures.postURI)",
              "groups": [\(ModerationFixtures.reactionGroupJSON(emojiExtra: badLabelsExtra))]
            }
          ]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badReactionCounts.validate()
    }

    // 7. BlueMojiFeedGetReactions.Output (both groups and reactions)
    let validGetReactions = try ModerationFixtures.decode(
      BlueMojiFeedGetReactions.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.postURI)",
          "groups": [\(ModerationFixtures.reactionGroupJSON())],
          "reactions": [\(ModerationFixtures.reactionViewJSON())]
        }
        """
    )
    try validGetReactions.validate()

    let badGetReactionsGroup = try ModerationFixtures.decode(
      BlueMojiFeedGetReactions.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.postURI)",
          "groups": [\(ModerationFixtures.reactionGroupJSON(emojiExtra: badAdultExtra))],
          "reactions": [\(ModerationFixtures.reactionViewJSON())]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.adultOnly"
      )
    ) {
      try badGetReactionsGroup.validate()
    }

    let badGetReactionsView = try ModerationFixtures.decode(
      BlueMojiFeedGetReactions.Output.self,
      json: """
        {
          "uri": "\(ModerationFixtures.postURI)",
          "groups": [\(ModerationFixtures.reactionGroupJSON())],
          "reactions": [\(ModerationFixtures.reactionViewJSON(emojiExtra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badGetReactionsView.validate()
    }

    // 8. BlueMojiFeedGetTrending.Output
    let validGetTrending = try ModerationFixtures.decode(
      BlueMojiFeedGetTrending.Output.self,
      json: """
        {
          "period": "day",
          "items": [\(ModerationFixtures.reactionGroupJSON())]
        }
        """
    )
    try validGetTrending.validate()

    let badGetTrending = try ModerationFixtures.decode(
      BlueMojiFeedGetTrending.Output.self,
      json: """
        {
          "period": "day",
          "items": [\(ModerationFixtures.reactionGroupJSON(emojiExtra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.feed.reaction#emojiRef.labels"
      )
    ) {
      try badGetTrending.validate()
    }

    // 9. BlueMojiPacksGetActorPacks.Output
    let validGetActorPacks = try ModerationFixtures.decode(
      BlueMojiPacksGetActorPacks.Output.self,
      json: """
        {
          "packs": [\(ModerationFixtures.packViewBasicJSON())]
        }
        """
    )
    try validGetActorPacks.validate()

    let badGetActorPacks = try ModerationFixtures.decode(
      BlueMojiPacksGetActorPacks.Output.self,
      json: """
        {
          "packs": [\(ModerationFixtures.packViewBasicJSON(extra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.defs#packViewBasic.labels"
      )
    ) {
      try badGetActorPacks.validate()
    }

    // 10. BlueMojiPacksGetPack.Output (both pack and items)
    let validGetPack = try ModerationFixtures.decode(
      BlueMojiPacksGetPack.Output.self,
      json: """
        {
          "pack": \(ModerationFixtures.packViewJSON()),
          "items": [\(ModerationFixtures.packItemViewJSON())]
        }
        """
    )
    try validGetPack.validate()

    let badGetPackHeader = try ModerationFixtures.decode(
      BlueMojiPacksGetPack.Output.self,
      json: """
        {
          "pack": \(ModerationFixtures.packViewJSON(extra: badLabelsExtra)),
          "items": [\(ModerationFixtures.packItemViewJSON())]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.defs#packView.labels"
      )
    ) {
      try badGetPackHeader.validate()
    }

    let badGetPackItem = try ModerationFixtures.decode(
      BlueMojiPacksGetPack.Output.self,
      json: """
        {
          "pack": \(ModerationFixtures.packViewJSON()),
          "items": [\(ModerationFixtures.packItemViewJSON(itemExtra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.labels"
      )
    ) {
      try badGetPackItem.validate()
    }

    // 11. BlueMojiPacksGetPacks.Output
    let validGetPacks = try ModerationFixtures.decode(
      BlueMojiPacksGetPacks.Output.self,
      json: """
        {
          "packs": [\(ModerationFixtures.packViewBasicJSON())]
        }
        """
    )
    try validGetPacks.validate()

    let badGetPacks = try ModerationFixtures.decode(
      BlueMojiPacksGetPacks.Output.self,
      json: """
        {
          "packs": [\(ModerationFixtures.packViewBasicJSON(extra: badLabelsExtra))]
        }
        """
    )
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.packs.defs#packViewBasic.labels"
      )
    ) {
      try badGetPacks.validate()
    }
  }

  @Test("BlueMojiCollectionPutItem.Input keeps validate Bool and supports direct/generic validate")
  func putItemInputPreservesValidateBoolAndValidatesDirectlyAndGenerically() throws {
    func validateGeneric<T: BluemojiValidatable>(_ value: T) throws {
      try value.validate()
    }

    let validInput = try ModerationFixtures.decode(
      BlueMojiCollectionPutItem.Input.self,
      json: """
        {
          "repo": "\(ModerationFixtures.did)",
          "validate": true,
          "item": \(ModerationFixtures.itemViewJSON())
        }
        """
    )
    #expect(validInput.validate == true)
    try validInput.validate()
    try validateGeneric(validInput)

    let badAdultExtra = ", \"adultOnly\": \(ModerationFixtures.malformedAdultOnly)"
    let badInput = try ModerationFixtures.decode(
      BlueMojiCollectionPutItem.Input.self,
      json: """
        {
          "repo": "\(ModerationFixtures.did)",
          "validate": false,
          "item": \(ModerationFixtures.itemViewJSON(extra: badAdultExtra))
        }
        """
    )
    #expect(badInput.validate == false)

    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try badInput.validate()
    }

    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try validateGeneric(badInput)
    }

    let existential: any BluemojiValidatable = badInput
    #expect(
      throws: BluemojiValidationError.malformedField(
        field: "blue.moji.collection.item#itemView.adultOnly"
      )
    ) {
      try existential.validate()
    }
  }
}
