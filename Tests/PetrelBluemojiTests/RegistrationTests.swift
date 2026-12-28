import Foundation
import Petrel
import PetrelBluemoji
import Testing

@Test("Registration decodes Bluemoji records and preserves new fields")
func registeredFacetRoundTrip() throws {
  PetrelBluemojiLexicons.register()
  let json = Data("""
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

@Test("ItemView decodes both legacy and label-enriched payloads")
func itemViewLegacyAndUpdatedDecode() throws {
  let did = "did:plc:w5pfavrjij2ax3ur34tvbkg2"
  let uri = "at://\(did)/blue.moji.collection.item/test1"
  let cid = "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm"
  let blob = """
    {"ref":{"$link":"\(cid)"},"size":21278,"$type":"blob","mimeType":"image/png"}
    """

  let legacyJSON = Data("""
    {
      "$type": "blue.moji.collection.item#itemView",
      "uri": "\(uri)",
      "did": "\(did)",
      "name": ":test1:",
      "formats": {"$type": "blue.moji.collection.item#formats_v1", "png_128": \(blob)},
      "adultOnly": false
    }
    """.utf8)
  let legacy = try JSONDecoder().decode(BlueMojiCollectionItem.ItemView.self, from: legacyJSON)
  #expect(legacy.name == ":test1:")
  #expect(legacy.adultOnly == false)
  #expect(legacy.labels == nil)
  #expect(legacy.fallbackText == nil)
  #expect(legacy.extraFields.isEmpty)

  let updatedJSON = Data("""
    {
      "$type": "blue.moji.collection.item#itemView",
      "uri": "\(uri)",
      "did": "\(did)",
      "name": ":test1:",
      "formats": {"$type": "blue.moji.collection.item#formats_v1", "png_128": \(blob)},
      "adultOnly": true,
      "labels": [
        {
          "src": "\(did)",
          "uri": "\(uri)",
          "val": "nudity",
          "cts": "2026-07-08T19:13:10.369Z"
        }
      ],
      "fallbackText": "◌"
    }
    """.utf8)
  let updated = try JSONDecoder().decode(BlueMojiCollectionItem.ItemView.self, from: updatedJSON)
  #expect(updated.adultOnly == true)
  #expect(updated.labels?.map(\.val) == ["nudity"])
  #expect(updated.fallbackText == "◌")
  #expect(updated.fallbackText?.count == 1)
  #expect(updated.fallbackText?.utf8.count == 3)
  #expect(updated.extraFields.isEmpty)

  let encodedUpdated = try JSONEncoder().encode(updated)
  let roundTrippedUpdated = try JSONDecoder().decode(
    BlueMojiCollectionItem.ItemView.self,
    from: encodedUpdated
  )
  #expect(roundTrippedUpdated == updated)
  #expect(roundTrippedUpdated.fallbackText == "◌")

  let malformedJSON = Data("""
    {
      "$type": "blue.moji.collection.item#itemView",
      "uri": "\(uri)",
      "did": "\(did)",
      "name": ":test1:",
      "formats": {"$type": "blue.moji.collection.item#formats_v1", "png_128": \(blob)},
      "labels": [{"val": "warn"}]
    }
    """.utf8)
  let malformed = try JSONDecoder().decode(BlueMojiCollectionItem.ItemView.self, from: malformedJSON)
  #expect(malformed.labels == nil)
  #expect(malformed.extraFields["labels"] != nil)
}

@Test("CollectionItem record decodes and round-trips selfLabels and multi-byte fallbackText")
func collectionItemRecordFallbackAndLabels() throws {
  PetrelBluemojiLexicons.register()
  let cid = "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm"
  let blob = """
    {"ref":{"$link":"\(cid)"},"size":21278,"$type":"blob","mimeType":"image/png"}
    """

  let legacyRecordJSON = Data("""
    {
      "$type": "blue.moji.collection.item",
      "name": ":wave:",
      "createdAt": "2026-07-08T19:13:10.369Z",
      "formats": {"$type": "blue.moji.collection.item#formats_v1", "png_128": \(blob)}
    }
    """.utf8)
  let legacyRecord = try JSONDecoder().decode(BlueMojiCollectionItem.self, from: legacyRecordJSON)
  #expect(legacyRecord.name == ":wave:")
  #expect(legacyRecord.fallbackText == nil)
  #expect(legacyRecord.labels == nil)
  #expect(legacyRecord.extraFields.isEmpty)

  let recordJSON = Data("""
    {
      "$type": "blue.moji.collection.item",
      "name": ":spoiler:",
      "alt": "A spoiler emoji",
      "createdAt": "2026-07-08T19:13:10.369Z",
      "formats": {"$type": "blue.moji.collection.item#formats_v1", "png_128": \(blob)},
      "adultOnly": false,
      "labels": {
        "$type": "com.atproto.label.defs#selfLabels",
        "values": [{"val": "spoiler"}]
      },
      "fallbackText": "◌"
    }
    """.utf8)
  let unknown = try JSONDecoder().decode(ATProtocolUnknown.self, from: recordJSON)
  let record = try #require(unknown.decoded(BlueMojiCollectionItem.self))
  #expect(record.name == ":spoiler:")
  #expect(record.fallbackText == "◌")
  #expect(record.fallbackText?.count == 1)
  #expect(record.fallbackText?.utf8.count == 3)
  #expect(record.extraFields.isEmpty)
  if case let .comAtprotoLabelDefsSelfLabels(labels) = record.labels {
    #expect(labels.values.map(\.val) == ["spoiler"])
  } else {
    Issue.record("Expected com.atproto.label.defs#selfLabels on decoded BlueMojiCollectionItem")
  }

  let encoded = try JSONEncoder().encode(record)
  let roundTripped = try JSONDecoder().decode(BlueMojiCollectionItem.self, from: encoded)
  #expect(roundTripped == record)
  #expect(roundTripped.fallbackText == "◌")
}

@Test("PutItem.Input preserves ItemView contract including multi-byte fallbackText")
func putItemInputItemViewRoundTrip() throws {
  let did = try DID(didString: "did:plc:w5pfavrjij2ax3ur34tvbkg2")
  let itemView = BlueMojiCollectionItem.ItemView(
    name: ":spoiler:",
    alt: "A spoiler emoji",
    formats: .blueMojiCollectionItemFormatsV1(.init()),
    adultOnly: false,
    fallbackText: "◌"
  )
  let input = BlueMojiCollectionPutItem.Input(repo: .did(did), validate: true, item: itemView)
  let encoded = try JSONEncoder().encode(input)
  let decoded = try JSONDecoder().decode(BlueMojiCollectionPutItem.Input.self, from: encoded)
  #expect(decoded.item.name == ":spoiler:")
  #expect(decoded.item.fallbackText == "◌")
  #expect(decoded.item.fallbackText?.utf8.count == 3)
}

@Test("EmojiRef decodes both legacy and label-hydrated reaction views")
func emojiRefLegacyAndUpdatedDecode() throws {
  let did = "did:plc:w5pfavrjij2ax3ur34tvbkg2"
  let uri = "at://\(did)/blue.moji.collection.item/test1"
  let cid = "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm"

  let legacyJSON = Data("""
    {
      "uri": "\(uri)",
      "name": ":test1:",
      "adultOnly": false,
      "formats": {"$type": "blue.moji.richtext.facet#formats_v1", "png_128": "\(cid)"}
    }
    """.utf8)
  let legacy = try JSONDecoder().decode(BlueMojiFeedReaction.EmojiRef.self, from: legacyJSON)
  #expect(legacy.labels == nil)
  #expect(legacy.adultOnly == false)

  let hydratedJSON = Data("""
    {
      "uri": "\(uri)",
      "name": ":test1:",
      "adultOnly": true,
      "labels": [
        {
          "src": "\(did)",
          "uri": "\(uri)",
          "val": "sexual",
          "cts": "2026-07-08T19:13:10.369Z"
        }
      ],
      "formats": {"$type": "blue.moji.richtext.facet#formats_v1", "png_128": "\(cid)"}
    }
    """.utf8)
  let hydrated = try JSONDecoder().decode(BlueMojiFeedReaction.EmojiRef.self, from: hydratedJSON)
  #expect(hydrated.adultOnly == true)
  #expect(hydrated.labels?.map(\.val) == ["sexual"])
}

