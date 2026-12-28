import Foundation
import Petrel
import PetrelBluemoji
import Testing

// MARK: - Shared Test Fixtures & Helpers

private enum Fixtures {
  static let did = "did:plc:kmzpsik7s5y5fwu7nnkngfx4"
  static let handle = "alice.bsky.social"
  static let cid = "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm"
  static let date = "2026-01-01T00:00:00.000Z"
  static let itemURI = "at://\(did)/blue.moji.collection.item/test1"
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

  static let facetFormatsV1 = """
    {"$type":"blue.moji.richtext.facet#formats_v1","png_128":"\(cid)"}
    """

  static let itemFormatsV1 = """
    {"$type":"blue.moji.collection.item#formats_v1","png_128":\(blob)}
    """

  static let stickerFormatsV0 = """
    {"$type":"blue.moji.embed.sticker#formats_v0","png_512":"\(cid)"}
    """

  static let itemView = """
    {
      "$type": "blue.moji.collection.item#itemView",
      "uri": "\(itemURI)",
      "cid": "\(cid)",
      "did": "\(did)",
      "name": ":wave:",
      "formats": \(itemFormatsV1),
      "futureField": "keep me"
    }
    """

  static let emojiRef = """
    {
      "$type": "blue.moji.feed.reaction#emojiRef",
      "uri": "\(itemURI)",
      "cid": "\(cid)",
      "name": ":wave:",
      "formats": \(facetFormatsV1),
      "futureField": "keep me"
    }
    """

  static let reactionGroup = """
    {
      "$type": "blue.moji.feed.defs#reactionGroup",
      "emoji": \(emojiRef),
      "count": 3,
      "futureField": "keep me"
    }
    """

  static let reactionView = """
    {
      "$type": "blue.moji.feed.defs#reactionView",
      "uri": "\(reactionURI)",
      "actor": \(profile),
      "emoji": \(emojiRef),
      "createdAt": "\(date)",
      "futureField": "keep me"
    }
    """

  static let packViewBasic = """
    {
      "$type": "blue.moji.packs.defs#packViewBasic",
      "uri": "\(packURI)",
      "cid": "\(cid)",
      "name": "Wave Pack",
      "futureField": "keep me"
    }
    """

  static let packView = """
    {
      "$type": "blue.moji.packs.defs#packView",
      "uri": "\(packURI)",
      "cid": "\(cid)",
      "creator": \(profile),
      "name": "Wave Pack",
      "indexedAt": "\(date)",
      "futureField": "keep me"
    }
    """

  static let packItemView = """
    {
      "$type": "blue.moji.packs.defs#packItemView",
      "uri": "\(packItemURI)",
      "subject": \(itemView),
      "futureField": "keep me"
    }
    """
}

private func assertRegisteredRoundTrip<T: ATProtocolValue>(
  _ type: T.Type,
  json: String,
  extraFields: KeyPath<T, [String: ATProtoData]>
) throws -> T {
  PetrelBluemojiLexicons.register()
  let value = try JSONDecoder().decode(ATProtocolUnknown.self, from: Data(json.utf8))
  let decoded = try #require(
    value.decoded(T.self), "Expected ATProtocolUnknown to decode \(T.self)")
  #expect(decoded[keyPath: extraFields]["futureField"] == .string("keep me"))

  let encoded = try JSONEncoder().encode(value)
  let roundTrip = try JSONDecoder().decode(ATProtocolUnknown.self, from: encoded)
  #expect(roundTrip.decoded(T.self) == decoded)
  return decoded
}

private func assertCodableRoundTrip<T: Codable>(
  _ type: T.Type,
  json: String
) throws -> T {
  let decoded = try JSONDecoder().decode(T.self, from: Data(json.utf8))
  let encoded = try JSONEncoder().encode(decoded)
  let roundTrip = try JSONDecoder().decode(T.self, from: encoded)
  let reencoded = try JSONEncoder().encode(roundTrip)
  let originalData = try JSONDecoder().decode(ATProtoData.self, from: encoded)
  let roundTripData = try JSONDecoder().decode(ATProtoData.self, from: reencoded)
  #expect(roundTripData == originalData)
  return roundTrip
}

// MARK: - Registered Decoders (25 types across 9 object/record lexicons)

@Test("Registration decodes Bluemoji records and preserves new fields")
func registeredFacetRoundTrip() throws {
  PetrelBluemojiLexicons.register()
  let json = Data(
    """
    {
      "$type": "blue.moji.richtext.facet",
      "did": "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
      "name": ":wave:",
      "formats": {"$type": "blue.moji.richtext.facet#formats_v1"},
      "futureField": "keep me"
    }
    """.utf8)

  let value = try JSONDecoder().decode(ATProtocolUnknown.self, from: json)
  let facet = try #require(value.decoded(BlueMojiRichtextFacet.self))
  #expect(facet.name == ":wave:")
  #expect(facet.extraFields["futureField"] == .string("keep me"))

  let encoded = try JSONEncoder().encode(value)
  let roundTrip = try JSONDecoder().decode(ATProtocolUnknown.self, from: encoded)
  #expect(roundTrip.decoded(BlueMojiRichtextFacet.self) == facet)
}

@Test("Registered blue.moji.richtext.facet format variants round-trip with unknown fields")
func registeredRichtextFacetFormatsRoundTrip() throws {
  let v1 = try assertRegisteredRoundTrip(
    BlueMojiRichtextFacet.Formats_v1.self,
    json: """
      {
        "$type": "blue.moji.richtext.facet#formats_v1",
        "png_128": "\(Fixtures.cid)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(v1.png_128 != nil)

  let v0 = try assertRegisteredRoundTrip(
    BlueMojiRichtextFacet.Formats_v0.self,
    json: """
      {
        "$type": "blue.moji.richtext.facet#formats_v0",
        "png_128": "\(Fixtures.cid)",
        "apng_128": false,
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(v0.apng_128 == false)
}

@Test(
  "Registered blue.moji.collection.defs and blue.moji.collection.item types round-trip with unknown fields"
)
func registeredCollectionTypesRoundTrip() throws {
  let collectionView = try assertRegisteredRoundTrip(
    BlueMojiCollectionDefs.CollectionView.self,
    json: """
      {
        "$type": "blue.moji.collection.defs#collectionView",
        "uri": "\(Fixtures.itemURI)",
        "cid": "\(Fixtures.cid)",
        "creator": \(Fixtures.profile),
        "name": "My Emoji",
        "indexedAt": "\(Fixtures.date)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(collectionView.name == "My Emoji")

  let item = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.self,
    json: """
      {
        "$type": "blue.moji.collection.item",
        "name": ":wave:",
        "createdAt": "\(Fixtures.date)",
        "formats": \(Fixtures.itemFormatsV1),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(item.name == ":wave:")

  let formatsV0 = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.Formats_v0.self,
    json: """
      {
        "$type": "blue.moji.collection.item#formats_v0",
        "png_128": \(Fixtures.blob),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(formatsV0.png_128 != nil)

  let formatsV1 = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.Formats_v1.self,
    json: """
      {
        "$type": "blue.moji.collection.item#formats_v1",
        "png_128": \(Fixtures.blob),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(formatsV1.png_128 != nil)

  let stickerFormatsV0 = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.StickerFormats_v0.self,
    json: """
      {
        "$type": "blue.moji.collection.item#stickerFormats_v0",
        "png_512": \(Fixtures.blob),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(stickerFormatsV0.png_512 != nil)

  let itemView = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.ItemView.self,
    json: Fixtures.itemView,
    extraFields: \.extraFields
  )
  #expect(itemView.name == ":wave:")

  let creator = try assertRegisteredRoundTrip(
    BlueMojiCollectionItem.OriginalCreator.self,
    json: """
      {
        "$type": "blue.moji.collection.item#originalCreator",
        "did": "\(Fixtures.did)",
        "handle": "\(Fixtures.handle)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(creator.handle == Fixtures.handle)
}

@Test("Registered blue.moji.embed.sticker types round-trip with unknown fields")
func registeredEmbedStickerTypesRoundTrip() throws {
  let stickerJSON = """
    {
      "$type": "blue.moji.embed.sticker#sticker",
      "did": "\(Fixtures.did)",
      "name": ":wave:",
      "formats": \(Fixtures.stickerFormatsV0),
      "futureField": "keep me"
    }
    """

  let viewStickerJSON = """
    {
      "$type": "blue.moji.embed.sticker#viewSticker",
      "fullsize": "\(Fixtures.imageURL)",
      "name": ":wave:",
      "futureField": "keep me"
    }
    """

  let embed = try assertRegisteredRoundTrip(
    BlueMojiEmbedSticker.self,
    json: """
      {
        "$type": "blue.moji.embed.sticker",
        "sticker": \(stickerJSON),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(embed.sticker.name == ":wave:")

  let sticker = try assertRegisteredRoundTrip(
    BlueMojiEmbedSticker.Sticker.self,
    json: stickerJSON,
    extraFields: \.extraFields
  )
  #expect(sticker.name == ":wave:")

  let formatsV0 = try assertRegisteredRoundTrip(
    BlueMojiEmbedSticker.Formats_v0.self,
    json: """
      {
        "$type": "blue.moji.embed.sticker#formats_v0",
        "png_512": "\(Fixtures.cid)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(formatsV0.png_512 != nil)

  let view = try assertRegisteredRoundTrip(
    BlueMojiEmbedSticker.View.self,
    json: """
      {
        "$type": "blue.moji.embed.sticker#view",
        "sticker": \(viewStickerJSON),
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(view.sticker.name == ":wave:")

  let viewSticker = try assertRegisteredRoundTrip(
    BlueMojiEmbedSticker.ViewSticker.self,
    json: viewStickerJSON,
    extraFields: \.extraFields
  )
  #expect(viewSticker.name == ":wave:")
}

@Test(
  "Registered blue.moji.feed.defs and blue.moji.feed.reaction types round-trip with unknown fields")
func registeredFeedTypesRoundTrip() throws {
  let reactionView = try assertRegisteredRoundTrip(
    BlueMojiFeedDefs.ReactionView.self,
    json: Fixtures.reactionView,
    extraFields: \.extraFields
  )
  #expect(reactionView.emoji.name == ":wave:")

  let reactionGroup = try assertRegisteredRoundTrip(
    BlueMojiFeedDefs.ReactionGroup.self,
    json: Fixtures.reactionGroup,
    extraFields: \.extraFields
  )
  #expect(reactionGroup.count == 3)

  let reaction = try assertRegisteredRoundTrip(
    BlueMojiFeedReaction.self,
    json: """
      {
        "$type": "blue.moji.feed.reaction",
        "subject": "\(Fixtures.postURI)",
        "emoji": \(Fixtures.emojiRef),
        "createdAt": "\(Fixtures.date)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(reaction.emoji.name == ":wave:")

  let emojiRef = try assertRegisteredRoundTrip(
    BlueMojiFeedReaction.EmojiRef.self,
    json: Fixtures.emojiRef,
    extraFields: \.extraFields
  )
  #expect(emojiRef.name == ":wave:")
}

@Test("Registered blue.moji.packs types round-trip with unknown fields")
func registeredPacksTypesRoundTrip() throws {
  let packViewBasic = try assertRegisteredRoundTrip(
    BlueMojiPacksDefs.PackViewBasic.self,
    json: Fixtures.packViewBasic,
    extraFields: \.extraFields
  )
  #expect(packViewBasic.name == "Wave Pack")

  let packView = try assertRegisteredRoundTrip(
    BlueMojiPacksDefs.PackView.self,
    json: Fixtures.packView,
    extraFields: \.extraFields
  )
  #expect(packView.name == "Wave Pack")

  let packItemView = try assertRegisteredRoundTrip(
    BlueMojiPacksDefs.PackItemView.self,
    json: Fixtures.packItemView,
    extraFields: \.extraFields
  )
  #expect(packItemView.subject.name == ":wave:")

  let viewerState = try assertRegisteredRoundTrip(
    BlueMojiPacksDefs.PackViewerState.self,
    json: """
      {
        "$type": "blue.moji.packs.defs#packViewerState",
        "savedToCollection": true,
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(viewerState.savedToCollection == true)

  let pack = try assertRegisteredRoundTrip(
    BlueMojiPacksPack.self,
    json: """
      {
        "$type": "blue.moji.packs.pack",
        "name": "Wave Pack",
        "createdAt": "\(Fixtures.date)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(pack.name == "Wave Pack")

  let packItem = try assertRegisteredRoundTrip(
    BlueMojiPacksPackitem.self,
    json: """
      {
        "$type": "blue.moji.packs.packitem",
        "subject": "\(Fixtures.itemURI)",
        "pack": "\(Fixtures.packURI)",
        "createdAt": "\(Fixtures.date)",
        "futureField": "keep me"
      }
      """,
    extraFields: \.extraFields
  )
  #expect(packItem.pack.uriString() == Fixtures.packURI)
}

// MARK: - Query & Procedure Lexicons (12 remaining schemas, completing all 21 lexicons)

@Test("Collection query and procedure lexicons round-trip and preserve nested unknown fields")
func collectionEndpointsRoundTrip() throws {
  let getItem = try assertCodableRoundTrip(
    BlueMojiCollectionGetItem.Output.self,
    json: """
      {
        "uri": "\(Fixtures.itemURI)",
        "item": \(Fixtures.itemView),
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(getItem.item.extraFields["futureField"] == .string("keep me"))

  let listCollection = try assertCodableRoundTrip(
    BlueMojiCollectionListCollection.Output.self,
    json: """
      {
        "cursor": "next-page",
        "items": [\(Fixtures.itemView)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(listCollection.cursor == "next-page")
  #expect(listCollection.items.first?.extraFields["futureField"] == .string("keep me"))

  let putItemInput = try assertCodableRoundTrip(
    BlueMojiCollectionPutItem.Input.self,
    json: """
      {
        "repo": "\(Fixtures.did)",
        "validate": true,
        "item": \(Fixtures.itemView),
        "futureField": "ignored on input wrapper"
      }
      """
  )
  #expect(putItemInput.item.extraFields["futureField"] == .string("keep me"))

  let putItemOutput = try assertCodableRoundTrip(
    BlueMojiCollectionPutItem.Output.self,
    json: """
      {
        "uri": "\(Fixtures.itemURI)",
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(putItemOutput.uri.uriString() == Fixtures.itemURI)

  let saveInput = try assertCodableRoundTrip(
    BlueMojiCollectionSaveToCollection.Input.self,
    json: """
      {
        "source": "\(Fixtures.did)",
        "name": ":wave:",
        "renameTo": ":wave2:",
        "futureField": "ignored on input wrapper"
      }
      """
  )
  #expect(saveInput.renameTo == ":wave2:")

  let saveOutput = try assertCodableRoundTrip(
    BlueMojiCollectionSaveToCollection.Output.self,
    json: """
      {
        "uri": "\(Fixtures.itemURI)",
        "item": \(Fixtures.itemView),
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(saveOutput.item.extraFields["futureField"] == .string("keep me"))

  let searchItems = try assertCodableRoundTrip(
    BlueMojiCollectionSearchItems.Output.self,
    json: """
      {
        "cursor": "search-next",
        "items": [\(Fixtures.itemView)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(searchItems.items.first?.extraFields["futureField"] == .string("keep me"))

  let transcodeInput = try assertCodableRoundTrip(
    BlueMojiCollectionTranscodeAnimation.Input.self,
    json: """
      {
        "data": "AAEC",
        "futureField": "ignored on input wrapper"
      }
      """
  )
  #expect(transcodeInput.data == "AAEC")

  let transcodeOutput = try assertCodableRoundTrip(
    BlueMojiCollectionTranscodeAnimation.Output.self,
    json: """
      {
        "webp128": "AAEC",
        "webp512": "AwQF",
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(transcodeOutput.webp128 == "AAEC")
  #expect(transcodeOutput.webp512 == "AwQF")
}

@Test("Feed query lexicons round-trip and preserve nested unknown fields")
func feedEndpointsRoundTrip() throws {
  let subjectCountsJSON = """
    {
      "uri": "\(Fixtures.postURI)",
      "groups": [\(Fixtures.reactionGroup)],
      "futureField": "keep me"
    }
    """

  let subjectCounts = try assertCodableRoundTrip(
    BlueMojiFeedGetReactionCounts.SubjectReactionCounts.self,
    json: subjectCountsJSON
  )
  #expect(subjectCounts.extraFields["futureField"] == .string("keep me"))

  let reactionCounts = try assertCodableRoundTrip(
    BlueMojiFeedGetReactionCounts.Output.self,
    json: """
      {
        "counts": [\(subjectCountsJSON)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(reactionCounts.counts.first?.extraFields["futureField"] == .string("keep me"))

  let reactions = try assertCodableRoundTrip(
    BlueMojiFeedGetReactions.Output.self,
    json: """
      {
        "uri": "\(Fixtures.postURI)",
        "cursor": "react-next",
        "groups": [\(Fixtures.reactionGroup)],
        "reactions": [\(Fixtures.reactionView)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(reactions.groups.first?.extraFields["futureField"] == .string("keep me"))
  #expect(reactions.reactions.first?.extraFields["futureField"] == .string("keep me"))

  let trending = try assertCodableRoundTrip(
    BlueMojiFeedGetTrending.Output.self,
    json: """
      {
        "period": "week",
        "items": [\(Fixtures.reactionGroup)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(trending.period == "week")
  #expect(trending.items.first?.extraFields["futureField"] == .string("keep me"))
}

@Test("Packs query lexicons round-trip and preserve nested unknown fields")
func packsEndpointsRoundTrip() throws {
  let actorPacks = try assertCodableRoundTrip(
    BlueMojiPacksGetActorPacks.Output.self,
    json: """
      {
        "cursor": "packs-next",
        "packs": [\(Fixtures.packViewBasic)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(actorPacks.packs.first?.extraFields["futureField"] == .string("keep me"))

  let getPack = try assertCodableRoundTrip(
    BlueMojiPacksGetPack.Output.self,
    json: """
      {
        "cursor": "pack-items-next",
        "pack": \(Fixtures.packView),
        "items": [\(Fixtures.packItemView)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(getPack.pack.extraFields["futureField"] == .string("keep me"))
  #expect(getPack.items.first?.extraFields["futureField"] == .string("keep me"))

  let getPacks = try assertCodableRoundTrip(
    BlueMojiPacksGetPacks.Output.self,
    json: """
      {
        "packs": [\(Fixtures.packViewBasic)],
        "futureField": "ignored on output wrapper"
      }
      """
  )
  #expect(getPacks.packs.first?.extraFields["futureField"] == .string("keep me"))
}
