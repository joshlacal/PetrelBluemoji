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
      "fallbackText": "!"
    }
    """.utf8)
  let updated = try JSONDecoder().decode(BlueMojiCollectionItem.ItemView.self, from: updatedJSON)
  #expect(updated.adultOnly == true)
  #expect(updated.labels?.map(\.val) == ["nudity"])
  #expect(updated.fallbackText == "!")
  #expect(updated.extraFields.isEmpty)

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

@Test("PutItem.Input accepts selfLabels and fallbackText on the item record")
func putItemInputWithLabelsAndFallbackText() throws {
  let did = try DID(didString: "did:plc:w5pfavrjij2ax3ur34tvbkg2")
  let selfLabels = ComAtprotoLabelDefs.SelfLabels(values: [.init(val: "spoiler")])
  let record = BlueMojiCollectionItem(
    name: ":spoiler:",
    alt: "A spoiler emoji",
    createdAt: ATProtocolDate(date: Date(timeIntervalSince1970: 1_700_000_000)),
    formats: .blueMojiCollectionItemFormatsV1(.init()),
    adultOnly: false,
    labels: .comAtprotoLabelDefsSelfLabels(selfLabels),
    fallbackText: "?"
  )
  let input = BlueMojiCollectionPutItem.Input(repo: .did(did), validate: true, item: record)
  let encoded = try JSONEncoder().encode(input)
  let decoded = try JSONDecoder().decode(BlueMojiCollectionPutItem.Input.self, from: encoded)
  #expect(decoded.item.name == ":spoiler:")
  #expect(decoded.item.fallbackText == "?")
  if case let .comAtprotoLabelDefsSelfLabels(labels) = decoded.item.labels {
    #expect(labels.values.map(\.val) == ["spoiler"])
  } else {
    Issue.record("Expected com.atproto.label.defs#selfLabels on decoded PutItem.Input")
  }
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

