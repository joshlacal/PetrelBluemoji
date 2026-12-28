import Foundation
import Petrel
import PetrelBluemoji
import Testing

@Suite("Batch URI query encoding and pack description facets")
struct BatchQueryAndPackFacetTests {
  @Test("getReactionCounts omits uris query item when empty")
  func getReactionCountsEmptyURIs() {
    let params = BlueMojiFeedGetReactionCounts.Parameters(uris: [])
    #expect(params.asQueryItems().isEmpty)
  }

  @Test("getReactionCounts encodes a single URI as one uris query item")
  func getReactionCountsSingleURI() throws {
    let uri = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k")
    let params = BlueMojiFeedGetReactionCounts.Parameters(uris: [uri])
    #expect(
      params.asQueryItems() == [
        URLQueryItem(
          name: "uris",
          value: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k")
      ])
  }

  @Test("getReactionCounts joins multiple URIs with commas in a single query item")
  func getReactionCountsMultipleURIs() throws {
    let first = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k")
    let second = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2l")
    let params = BlueMojiFeedGetReactionCounts.Parameters(uris: [first, second])
    #expect(
      params.asQueryItems() == [
        URLQueryItem(
          name: "uris",
          value:
            "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k,at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2l"
        )
      ])
  }

  @Test("getPacks omits uris query item when empty")
  func getPacksEmptyURIs() {
    let params = BlueMojiPacksGetPacks.Parameters(uris: [])
    #expect(params.asQueryItems().isEmpty)
  }

  @Test("getPacks encodes a single URI as one uris query item")
  func getPacksSingleURI() throws {
    let uri = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2k")
    let params = BlueMojiPacksGetPacks.Parameters(uris: [uri])
    #expect(
      params.asQueryItems() == [
        URLQueryItem(
          name: "uris",
          value: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2k")
      ])
  }

  @Test("getPacks joins multiple URIs with commas in a single query item")
  func getPacksMultipleURIs() throws {
    let first = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2k")
    let second = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2l")
    let params = BlueMojiPacksGetPacks.Parameters(uris: [first, second])
    #expect(
      params.asQueryItems() == [
        URLQueryItem(
          name: "uris",
          value:
            "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2k,at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2l"
        )
      ])
  }

  @Test("Petrel core getPosts still emits repeated uris query items")
  func corePetrelGetPostsUnaffected() throws {
    let first = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k")
    let second = try ATProtocolURI(
      uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2l")
    let params = AppBskyFeedGetPosts.Parameters(uris: [first, second])
    #expect(
      params.asQueryItems() == [
        URLQueryItem(
          name: "uris",
          value: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2k"),
        URLQueryItem(
          name: "uris",
          value: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/app.bsky.feed.post/3mqchxbzgqh2l"),
      ])
  }

  @Test("BlueMojiPacksPack round-trips AppBskyRichtextFacet descriptionFacets with byte ranges")
  func packDescriptionFacetsRoundTrip() throws {
    PetrelBluemojiLexicons.register()
    let json = Data(
      """
      {
        "$type": "blue.moji.packs.pack",
        "name": "Wave Pack",
        "description": "Say :wave: #bluemoji",
        "descriptionFacets": [
          {
            "index": { "byteStart": 4, "byteEnd": 10 },
            "features": [
              {
                "$type": "blue.moji.richtext.facet",
                "did": "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
                "name": ":wave:",
                "formats": { "$type": "blue.moji.richtext.facet#formats_v1" }
              }
            ]
          },
          {
            "index": { "byteStart": 11, "byteEnd": 20 },
            "features": [
              {
                "$type": "app.bsky.richtext.facet#tag",
                "tag": "bluemoji"
              }
            ]
          }
        ],
        "createdAt": "2026-01-01T00:00:00.000Z"
      }
      """.utf8)

    let pack = try JSONDecoder().decode(BlueMojiPacksPack.self, from: json)
    let facets: [AppBskyRichtextFacet] = try #require(pack.descriptionFacets)
    #expect(facets.count == 2)
    #expect(facets[0].index == AppBskyRichtextFacet.ByteSlice(byteStart: 4, byteEnd: 10))
    #expect(facets[1].index == AppBskyRichtextFacet.ByteSlice(byteStart: 11, byteEnd: 20))

    let encoded = try JSONEncoder().encode(pack)
    let roundTrip = try JSONDecoder().decode(BlueMojiPacksPack.self, from: encoded)
    #expect(roundTrip == pack)
  }

  @Test("PackViewBasic round-trips AppBskyRichtextFacet descriptionFacets with byte ranges")
  func packViewBasicDescriptionFacetsRoundTrip() throws {
    PetrelBluemojiLexicons.register()
    let json = Data(
      """
      {
        "uri": "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.packs.pack/3mqchxbzgqh2k",
        "cid": "bafkreid2gz6qqan76e5ixrw2tgrwof5aqhulxj2gqptryn7j7s4og5vepm",
        "name": "Wave Pack",
        "description": "Say :wave: #bluemoji",
        "descriptionFacets": [
          {
            "index": { "byteStart": 4, "byteEnd": 10 },
            "features": [
              {
                "$type": "blue.moji.richtext.facet",
                "did": "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
                "name": ":wave:",
                "formats": { "$type": "blue.moji.richtext.facet#formats_v1" }
              }
            ]
          },
          {
            "index": { "byteStart": 11, "byteEnd": 20 },
            "features": [
              {
                "$type": "app.bsky.richtext.facet#tag",
                "tag": "bluemoji"
              }
            ]
          }
        ]
      }
      """.utf8)

    let packView = try JSONDecoder().decode(BlueMojiPacksDefs.PackViewBasic.self, from: json)
    let facets: [AppBskyRichtextFacet] = try #require(packView.descriptionFacets)
    #expect(facets.count == 2)
    #expect(facets[0].index == AppBskyRichtextFacet.ByteSlice(byteStart: 4, byteEnd: 10))
    #expect(facets[1].index == AppBskyRichtextFacet.ByteSlice(byteStart: 11, byteEnd: 20))

    let encoded = try JSONEncoder().encode(packView)
    let roundTrip = try JSONDecoder().decode(BlueMojiPacksDefs.PackViewBasic.self, from: encoded)
    #expect(roundTrip == packView)
  }
}
