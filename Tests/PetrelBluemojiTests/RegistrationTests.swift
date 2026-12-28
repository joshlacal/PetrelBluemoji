import Foundation
import Petrel
import PetrelBluemoji
import Testing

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
