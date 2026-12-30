import Foundation
import Petrel
import PetrelBluemoji
import Testing

// MARK: - Test Fixtures

private enum ValidationTestFixtures {
  static let did = try! DID(didString: "did:plc:kmzpsik7s5y5fwu7nnkngfx4")
  static let handle = try! Handle(handleString: "alice.bsky.social")
  static let identifier = ATIdentifier.did(did)
  static let uri = try! ATProtocolURI(
    uriString: "at://did:plc:kmzpsik7s5y5fwu7nnkngfx4/blue.moji.collection.item/wave")
  static let cid = try! CIDString(
    cidString: "bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku")
  static let date = ATProtocolDate(date: Date(timeIntervalSince1970: 1_700_000_000))
  static let profile = AppBskyActorDefs.ProfileView(did: did, handle: handle)

  static func blob(mimeType: String = "image/png", size: Int = 1024) -> Blob {
    Blob(type: "blob", ref: nil, mimeType: mimeType, size: size, cid: nil)
  }

  static func bytes(count: Int) -> Bytes {
    Bytes(data: Data(repeating: 0x41, count: count))
  }

  static func collectionView(
    name: String = "My Collection",
    description: String? = nil,
    collectionItemCount: Int? = nil
  ) -> BlueMojiCollectionDefs.CollectionView {
    BlueMojiCollectionDefs.CollectionView(
      uri: uri,
      cid: cid,
      creator: profile,
      name: name,
      description: description,
      collectionItemCount: collectionItemCount,
      indexedAt: date
    )
  }

  static func packViewBasic(
    name: String = "My Pack",
    description: String? = nil,
    itemCount: Int? = nil
  ) -> BlueMojiPacksDefs.PackViewBasic {
    BlueMojiPacksDefs.PackViewBasic(
      uri: uri,
      cid: cid,
      name: name,
      description: description,
      itemCount: itemCount
    )
  }

  static func packView(
    name: String = "My Pack",
    description: String? = nil,
    packItemCount: Int? = nil
  ) -> BlueMojiPacksDefs.PackView {
    BlueMojiPacksDefs.PackView(
      uri: uri,
      cid: cid,
      creator: profile,
      name: name,
      description: description,
      packItemCount: packItemCount,
      indexedAt: date
    )
  }

  static func packRecord(
    name: String = "My Pack",
    description: String? = nil,
    icon: Blob? = nil
  ) -> BlueMojiPacksPack {
    BlueMojiPacksPack(
      name: name,
      description: description,
      icon: icon,
      createdAt: date
    )
  }

  static func emojiRef() -> BlueMojiFeedReaction.EmojiRef {
    BlueMojiFeedReaction.EmojiRef(
      uri: uri,
      name: ":wave:",
      formats: .blueMojiRichtextFacetFormatsV1(BlueMojiRichtextFacet.Formats_v1())
    )
  }
}

// MARK: - Format Validation Tests (DID & Handle)

@Suite("Format Validation")
struct FormatValidationTests {
  @Test(
    "BlueMojiRichtextFacet preserves String did for consumer compatibility and validates valid DIDs"
  )
  func facetValidatesValidDID() throws {
    let json = Data(
      """
      {
        "$type": "blue.moji.richtext.facet",
        "did": "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
        "name": ":wave:",
        "formats": {"$type": "blue.moji.richtext.facet#formats_v1"}
      }
      """.utf8)
    let facet = try JSONDecoder().decode(BlueMojiRichtextFacet.self, from: json)
    let didAsString: String = facet.did
    #expect(didAsString == "did:plc:kmzpsik7s5y5fwu7nnkngfx4")
    #expect(facet.name == ":wave:")
    try facet.validate()

    // Verify String-based construction (used by consumers such as BluemojiKit) continues to compile and validate.
    let constructed = BlueMojiRichtextFacet(
      did: "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
      name: ":wave:",
      formats: .blueMojiRichtextFacetFormatsV1(BlueMojiRichtextFacet.Formats_v1())
    )
    try constructed.validate()
  }

  @Test(
    "BlueMojiRichtextFacet rejects malformed DIDs during validation",
    arguments: [
      "../../evil",
      "not-a-did",
      "",
      "did:plc:abc\n",
      "https://evil.example/did:plc:abc",
    ])
  func facetRejectsInvalidDID(invalidDID: String) throws {
    let facet = BlueMojiRichtextFacet(
      did: invalidDID,
      name: ":wave:",
      formats: .blueMojiRichtextFacetFormatsV1(BlueMojiRichtextFacet.Formats_v1())
    )
    #expect(
      throws: BluemojiValidationError.invalidDID(
        field: "blue.moji.richtext.facet.did",
        value: invalidDID
      )
    ) {
      try facet.validate()
    }
  }

  @Test(
    "OriginalCreator preserves String handle for consumer compatibility and validates valid handles"
  )
  func originalCreatorValidatesValidHandle() throws {
    let json = Data(
      """
      {
        "did": "did:plc:kmzpsik7s5y5fwu7nnkngfx4",
        "handle": "alice.bsky.social"
      }
      """.utf8)
    let creator = try JSONDecoder().decode(BlueMojiCollectionItem.OriginalCreator.self, from: json)
    let handleAsString: String = creator.handle
    #expect(creator.did == ValidationTestFixtures.did)
    #expect(handleAsString == "alice.bsky.social")
    try creator.validate()
  }

  @Test(
    "OriginalCreator rejects malformed handles during validation and cascades from ItemView",
    arguments: [
      "not a handle",
      "invalid..handle",
      "",
      "-leading-dash.bsky.social",
      "singlelabel",
    ])
  func originalCreatorRejectsInvalidHandle(invalidHandle: String) throws {
    let creator = BlueMojiCollectionItem.OriginalCreator(
      did: ValidationTestFixtures.did,
      handle: invalidHandle
    )
    #expect(
      throws: BluemojiValidationError.invalidHandle(
        field: "blue.moji.collection.item#originalCreator.handle",
        value: invalidHandle
      )
    ) {
      try creator.validate()
    }

    let itemView = BlueMojiCollectionItem.ItemView(
      name: ":wave:",
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      originalCreator: creator
    )
    #expect(
      throws: BluemojiValidationError.invalidHandle(
        field: "blue.moji.collection.item#originalCreator.handle",
        value: invalidHandle
      )
    ) {
      try itemView.validate()
    }
  }
}

// MARK: - MIME Pattern Matching & UTF-8 / Grapheme Semantics

@Suite("MIME and String Semantics")
struct MimeAndStringSemanticsTests {
  @Test("MIME wildcard and exact pattern matching")
  func mimePatternMatching() {
    let originalPatterns = ["image/*", "application/lottie+zip"]
    #expect(BluemojiValidation.isAcceptedMimeType("image/png", patterns: originalPatterns))
    #expect(BluemojiValidation.isAcceptedMimeType("image/webp", patterns: originalPatterns))
    #expect(BluemojiValidation.isAcceptedMimeType("image/gif", patterns: originalPatterns))
    #expect(
      BluemojiValidation.isAcceptedMimeType("IMAGE/PNG; charset=utf-8", patterns: originalPatterns))
    #expect(
      BluemojiValidation.isAcceptedMimeType("application/lottie+zip", patterns: originalPatterns))
    #expect(
      BluemojiValidation.isAcceptedMimeType("APPLICATION/LOTTIE+ZIP", patterns: originalPatterns))

    #expect(!BluemojiValidation.isAcceptedMimeType("application/zip", patterns: originalPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("text/html", patterns: originalPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("image/", patterns: originalPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("imagefoo/png", patterns: originalPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("not-a-mime", patterns: originalPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("", patterns: originalPatterns))

    let iconPatterns = ["image/png", "image/jpeg"]
    #expect(BluemojiValidation.isAcceptedMimeType("image/png", patterns: iconPatterns))
    #expect(BluemojiValidation.isAcceptedMimeType("image/jpeg", patterns: iconPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("image/webp", patterns: iconPatterns))
    #expect(!BluemojiValidation.isAcceptedMimeType("image/gif", patterns: iconPatterns))

    // Wildcard-all pattern accepts valid concrete MIME types, including structured suffixes.
    #expect(BluemojiValidation.isAcceptedMimeType("image/svg+xml", patterns: ["*/*"]))
    #expect(BluemojiValidation.isAcceptedMimeType("application/vnd.ms-excel", patterns: ["*/*"]))

    // Concrete MIME inputs must never use wildcards, even when patterns allow wildcards.
    for wildcardMime in ["*/*", "image/*", "*/png", "image/*; charset=utf-8"] {
      #expect(!BluemojiValidation.isAcceptedMimeType(wildcardMime, patterns: ["*/*"]))
      #expect(!BluemojiValidation.isAcceptedMimeType(wildcardMime, patterns: originalPatterns))
      #expect(!BluemojiValidation.isAcceptedMimeType(wildcardMime, patterns: iconPatterns))
    }

    // Malformed accept patterns are ignored and never match concrete MIME types.
    for malformedPattern in [
      "*/png",
      "image/",
      "/png",
      "*/*/*",
      "image/png/extra",
      "image/png; charset=utf-8",
      "image/png\n",
      "image/p ng",
      "",
    ] {
      #expect(!BluemojiValidation.isAcceptedMimeType("image/png", patterns: [malformedPattern]))
    }

    // Non-token / non-RFC 6838 concrete types and subtypes are rejected.
    let overlongSubtype = "image/" + String(repeating: "a", count: 128)
    for invalidMime in [
      "image/..",
      "image/-png",
      ".image/png",
      "image/png?foo=1",
      "image/png<script>",
      "image/png,text/html",
      "image/png:foo",
      "image/png/extra",
      "image/p ng",
      "image/πng",
      overlongSubtype,
    ] {
      #expect(!BluemojiValidation.isAcceptedMimeType(invalidMime, patterns: ["*/*"]))
      #expect(!BluemojiValidation.isAcceptedMimeType(invalidMime, patterns: originalPatterns))
    }

    // ASCII control characters (0x00...0x1F and 0x7F) are rejected in base MIME and parameters.
    for controlMime in [
      "image/png\r\n",
      "image/png\n",
      "image/png\0",
      "image/png\t",
      "image/png; charset=utf-8\r\nX-Injected: 1",
      "image/png; charset=utf-8\n",
      "image/png; foo=\0bar",
      "image/png; foo=\tbar",
      "image/png; foo=\u{0001}",
      "image/png; foo=\u{001F}",
      "image/png; foo=\u{007F}",
    ] {
      #expect(!BluemojiValidation.isAcceptedMimeType(controlMime, patterns: ["*/*"]))
      #expect(!BluemojiValidation.isAcceptedMimeType(controlMime, patterns: originalPatterns))
      #expect(!BluemojiValidation.isAcceptedMimeType(controlMime, patterns: iconPatterns))
    }
  }

  @Test("Blob validation accepts zero size and rejects negative sizes and malformed MIME types")
  func blobSizeAndMalformedMimeValidation() throws {
    // Zero-byte blobs remain valid across all blob-bearing schemas.
    try BlueMojiCollectionItem.Formats_v0(
      original: ValidationTestFixtures.blob(mimeType: "image/png", size: 0),
      png_128: ValidationTestFixtures.blob(size: 0),
      gif_128: ValidationTestFixtures.blob(mimeType: "image/gif", size: 0),
      webp_128: ValidationTestFixtures.blob(mimeType: "image/webp", size: 0)
    ).validate()

    try BlueMojiCollectionItem.Formats_v1(
      original: ValidationTestFixtures.blob(mimeType: "application/lottie+zip", size: 0),
      png_128: ValidationTestFixtures.blob(size: 0),
      apng_128: ValidationTestFixtures.blob(size: 0),
      gif_128: ValidationTestFixtures.blob(size: 0),
      webp_128: ValidationTestFixtures.blob(size: 0),
      lottie: ValidationTestFixtures.blob(size: 0)
    ).validate()

    try BlueMojiCollectionItem.StickerFormats_v0(
      png_512: ValidationTestFixtures.blob(size: 0),
      webp_512: ValidationTestFixtures.blob(size: 0),
      gif_512: ValidationTestFixtures.blob(size: 0),
      apng_512: ValidationTestFixtures.blob(size: 0),
      lottie: ValidationTestFixtures.blob(size: 0)
    ).validate()

    try ValidationTestFixtures.packRecord(
      icon: ValidationTestFixtures.blob(mimeType: "image/png", size: 0)
    ).validate()

    // Negative sizes (-1, Int.min) fail with invalidBlobSize.
    for negativeSize in [-1, Int.min] {
      #expect(
        throws: BluemojiValidationError.invalidBlobSize(
          field: "blue.moji.collection.item#formats_v0.original",
          actual: negativeSize
        )
      ) {
        try BlueMojiCollectionItem.Formats_v0(
          original: ValidationTestFixtures.blob(mimeType: "image/png", size: negativeSize)
        ).validate()
      }

      #expect(
        throws: BluemojiValidationError.invalidBlobSize(
          field: "blue.moji.collection.item#formats_v1.png_128",
          actual: negativeSize
        )
      ) {
        try BlueMojiCollectionItem.Formats_v1(
          png_128: ValidationTestFixtures.blob(size: negativeSize)
        ).validate()
      }

      #expect(
        throws: BluemojiValidationError.invalidBlobSize(
          field: "blue.moji.collection.item#stickerFormats_v0.png_512",
          actual: negativeSize
        )
      ) {
        try BlueMojiCollectionItem.StickerFormats_v0(
          png_512: ValidationTestFixtures.blob(size: negativeSize)
        ).validate()
      }

      #expect(
        throws: BluemojiValidationError.invalidBlobSize(
          field: "blue.moji.packs.pack.icon",
          actual: negativeSize
        )
      ) {
        try ValidationTestFixtures.packRecord(
          icon: ValidationTestFixtures.blob(mimeType: "image/png", size: negativeSize)
        ).validate()
      }
    }

    // Verify invalidBlobSize error description is clear and non-empty.
    let sizeError = BluemojiValidationError.invalidBlobSize(
      field: "blue.moji.packs.pack.icon",
      actual: -1
    )
    #expect(sizeError.description == "blue.moji.packs.pack.icon blob size -1 must not be negative")
    #expect(sizeError.errorDescription == sizeError.description)

    // Malformed MIME types (wildcards, non-token subtypes, control characters) fail blob validation.
    for malformedMime in [
      "image/*",
      "*/*",
      "image/png?x=1",
      "image/png; charset=utf-8\r\nX-Injected: 1",
      "image/png; foo=\0bar",
    ] {
      #expect(
        throws: BluemojiValidationError.blobMimeTypeNotAccepted(
          field: "blue.moji.collection.item#formats_v0.original",
          mimeType: malformedMime,
          accepted: ["image/*", "application/lottie+zip"]
        )
      ) {
        try BlueMojiCollectionItem.Formats_v0(
          original: ValidationTestFixtures.blob(mimeType: malformedMime, size: 100)
        ).validate()
      }

      #expect(
        throws: BluemojiValidationError.blobMimeTypeNotAccepted(
          field: "blue.moji.collection.item#formats_v1.original",
          mimeType: malformedMime,
          accepted: ["image/*", "application/lottie+zip"]
        )
      ) {
        try BlueMojiCollectionItem.Formats_v1(
          original: ValidationTestFixtures.blob(mimeType: malformedMime, size: 100)
        ).validate()
      }

      #expect(
        throws: BluemojiValidationError.blobMimeTypeNotAccepted(
          field: "blue.moji.packs.pack.icon",
          mimeType: malformedMime,
          accepted: ["image/png", "image/jpeg"]
        )
      ) {
        try ValidationTestFixtures.packRecord(
          icon: ValidationTestFixtures.blob(mimeType: malformedMime, size: 100)
        ).validate()
      }
    }
  }

  @Test("UTF-8 byte length vs Unicode extended grapheme cluster counting")
  func utf8VsGraphemeCounting() throws {
    // 300 4-byte emoji = 300 graphemes (== maxGraphemes) and 1200 UTF-8 bytes (<= 3000) -> valid.
    let validEmojiDescription = String(repeating: "😀", count: 300)
    #expect(validEmojiDescription.count == 300)
    #expect(validEmojiDescription.utf8.count == 1200)
    try ValidationTestFixtures.packRecord(description: validEmojiDescription).validate()

    // 301 ASCII chars = 301 graphemes (> 300) even though UTF-8 bytes = 301 (<= 3000) -> fails maxGraphemes.
    let tooManyGraphemes = String(repeating: "a", count: 301)
    #expect(
      throws: BluemojiValidationError.tooManyGraphemes(
        field: "blue.moji.packs.pack.description",
        maxGraphemes: 300,
        actual: 301
      )
    ) {
      try ValidationTestFixtures.packRecord(description: tooManyGraphemes).validate()
    }

    // 121 ZWJ family emoji ("👨‍👩‍👧‍👦" is 25 UTF-8 bytes, 1 grapheme) = 121 graphemes (<= 300)
    // and 3025 UTF-8 bytes (> 3000) -> fails maxLength.
    let tooManyUtf8Bytes = String(repeating: "👨‍👩‍👧‍👦", count: 121)
    #expect(tooManyUtf8Bytes.count == 121)
    #expect(tooManyUtf8Bytes.utf8.count == 3025)
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.pack.description",
        maxLength: 3000,
        actual: 3025
      )
    ) {
      try ValidationTestFixtures.packRecord(description: tooManyUtf8Bytes).validate()
    }

    // 120 ZWJ family emoji = 120 graphemes and exactly 3000 UTF-8 bytes -> valid boundary.
    let exactUtf8Boundary = String(repeating: "👨‍👩‍👧‍👦", count: 120)
    #expect(exactUtf8Boundary.utf8.count == 3000)
    try ValidationTestFixtures.packRecord(description: exactUtf8Boundary).validate()
  }
}

// MARK: - Collection Validation Tests

@Suite("Collection Validation")
struct CollectionValidationTests {
  @Test("CollectionView enforces name, description, and collectionItemCount bounds")
  func collectionViewBounds() throws {
    // Valid boundaries
    try ValidationTestFixtures.collectionView(
      name: "a",
      description: String(repeating: "b", count: 300),
      collectionItemCount: 0
    ).validate()
    try ValidationTestFixtures.collectionView(
      name: String(repeating: "a", count: 64)
    ).validate()

    // name minLength (1)
    #expect(
      throws: BluemojiValidationError.stringTooShort(
        field: "blue.moji.collection.defs#collectionView.name",
        minLength: 1,
        actual: 0
      )
    ) {
      try ValidationTestFixtures.collectionView(name: "").validate()
    }

    // name maxLength (64)
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.defs#collectionView.name",
        maxLength: 64,
        actual: 65
      )
    ) {
      try ValidationTestFixtures.collectionView(name: String(repeating: "a", count: 65)).validate()
    }

    // description maxLength (3000)
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.defs#collectionView.description",
        maxLength: 3000,
        actual: 3025
      )
    ) {
      try ValidationTestFixtures.collectionView(
        description: String(repeating: "👨‍👩‍👧‍👦", count: 121)
      ).validate()
    }

    // description maxGraphemes (300)
    #expect(
      throws: BluemojiValidationError.tooManyGraphemes(
        field: "blue.moji.collection.defs#collectionView.description",
        maxGraphemes: 300,
        actual: 301
      )
    ) {
      try ValidationTestFixtures.collectionView(
        description: String(repeating: "a", count: 301)
      ).validate()
    }

    // collectionItemCount minimum (0)
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.collection.defs#collectionView.collectionItemCount",
        minimum: 0,
        actual: -1
      )
    ) {
      try ValidationTestFixtures.collectionView(collectionItemCount: -1).validate()
    }
  }

  @Test(
    "BlueMojiCollectionItem enforces fallbackText, formats_v0, formats_v1, and stickerFormats_v0")
  func collectionItemBounds() throws {
    // Schema default "◌" (3 UTF-8 bytes, 1 grapheme) must pass validation on both record and ItemView.
    let defaultFallback = "◌"
    #expect(defaultFallback.utf8.count == 3)
    #expect(defaultFallback.count == 1)
    let defaultFallbackItem = BlueMojiCollectionItem(
      name: ":wave:",
      createdAt: ValidationTestFixtures.date,
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      fallbackText: defaultFallback
    )
    try defaultFallbackItem.validate()

    let defaultFallbackView = BlueMojiCollectionItem.ItemView(
      name: ":wave:",
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      fallbackText: defaultFallback
    )
    try defaultFallbackView.validate()

    // Single ASCII character, single multi-byte emoji, and a single grapheme within 64 UTF-8 bytes pass on both shapes.
    // 1 + 62 = 63 UTF-8 bytes, 1 grapheme
    let maxByteSingleGrapheme = "a" + String(repeating: "\u{0301}", count: 31)
    #expect(maxByteSingleGrapheme.count == 1)
    #expect(maxByteSingleGrapheme.utf8.count == 63)
    for validFallback in ["x", "😀", maxByteSingleGrapheme] {
      let item = BlueMojiCollectionItem(
        name: ":wave:",
        createdAt: ValidationTestFixtures.date,
        formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
        fallbackText: validFallback
      )
      try item.validate()

      let view = BlueMojiCollectionItem.ItemView(
        name: ":wave:",
        formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
        fallbackText: validFallback
      )
      try view.validate()
    }

    // Multi-grapheme strings exceed maxGraphemes: 1 on both shapes.
    for invalidFallback in ["xy", "◌◌"] {
      let item = BlueMojiCollectionItem(
        name: ":wave:",
        createdAt: ValidationTestFixtures.date,
        formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
        fallbackText: invalidFallback
      )
      #expect(
        throws: BluemojiValidationError.tooManyGraphemes(
          field: "blue.moji.collection.item.fallbackText",
          maxGraphemes: 1,
          actual: 2
        )
      ) {
        try item.validate()
      }

      let view = BlueMojiCollectionItem.ItemView(
        name: ":wave:",
        formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
        fallbackText: invalidFallback
      )
      #expect(
        throws: BluemojiValidationError.tooManyGraphemes(
          field: "blue.moji.collection.item#itemView.fallbackText",
          maxGraphemes: 1,
          actual: 2
        )
      ) {
        try view.validate()
      }
    }

    // Regression: a single grapheme exceeding 64 UTF-8 bytes ("a" + 40 combining acute accents = 81 bytes)
    // must fail maxLength: 64 on both BlueMojiCollectionItem and BlueMojiCollectionItem.ItemView.
    let oversizedSingleGrapheme = "a" + String(repeating: "\u{0301}", count: 40)
    #expect(oversizedSingleGrapheme.count == 1)
    #expect(oversizedSingleGrapheme.utf8.count == 81)

    let oversizedItem = BlueMojiCollectionItem(
      name: ":wave:",
      createdAt: ValidationTestFixtures.date,
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      fallbackText: oversizedSingleGrapheme
    )
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.item.fallbackText",
        maxLength: 64,
        actual: 81
      )
    ) {
      try oversizedItem.validate()
    }

    let oversizedView = BlueMojiCollectionItem.ItemView(
      name: ":wave:",
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      fallbackText: oversizedSingleGrapheme
    )
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.item#itemView.fallbackText",
        maxLength: 64,
        actual: 81
      )
    ) {
      try oversizedView.validate()
    }

    // formats_v0 boundaries
    try BlueMojiCollectionItem.Formats_v0(
      original: ValidationTestFixtures.blob(mimeType: "image/webp", size: 1_000_000),
      png_128: ValidationTestFixtures.blob(size: 262_144),
      apng_128: ValidationTestFixtures.bytes(count: 65_536),
      gif_128: ValidationTestFixtures.blob(mimeType: "image/gif", size: 262_144),
      webp_128: ValidationTestFixtures.blob(mimeType: "image/webp", size: 262_144),
      lottie: ValidationTestFixtures.bytes(count: 65_536)
    ).validate()

    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#formats_v0.original",
        maxSize: 1_000_000,
        actual: 1_000_001
      )
    ) {
      try BlueMojiCollectionItem.Formats_v0(
        original: ValidationTestFixtures.blob(mimeType: "image/png", size: 1_000_001)
      ).validate()
    }

    #expect(
      throws: BluemojiValidationError.blobMimeTypeNotAccepted(
        field: "blue.moji.collection.item#formats_v0.original",
        mimeType: "application/pdf",
        accepted: ["image/*", "application/lottie+zip"]
      )
    ) {
      try BlueMojiCollectionItem.Formats_v0(
        original: ValidationTestFixtures.blob(mimeType: "application/pdf", size: 100)
      ).validate()
    }

    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#formats_v0.png_128",
        maxSize: 262_144,
        actual: 262_145
      )
    ) {
      try BlueMojiCollectionItem.Formats_v0(
        png_128: ValidationTestFixtures.blob(size: 262_145)
      ).validate()
    }

    #expect(
      throws: BluemojiValidationError.bytesTooLong(
        field: "blue.moji.collection.item#formats_v0.apng_128",
        maxLength: 65_536,
        actual: 65_537
      )
    ) {
      try BlueMojiCollectionItem.Formats_v0(
        apng_128: ValidationTestFixtures.bytes(count: 65_537)
      ).validate()
    }

    // formats_v1 boundaries
    try BlueMojiCollectionItem.Formats_v1(
      original: ValidationTestFixtures.blob(mimeType: "application/lottie+zip", size: 1_000_000),
      png_128: ValidationTestFixtures.blob(size: 128_000),
      apng_128: ValidationTestFixtures.blob(size: 128_000),
      gif_128: ValidationTestFixtures.blob(size: 128_000),
      webp_128: ValidationTestFixtures.blob(size: 128_000),
      lottie: ValidationTestFixtures.blob(size: 128_000)
    ).validate()

    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#formats_v1.original",
        maxSize: 1_000_000,
        actual: 1_000_001
      )
    ) {
      try BlueMojiCollectionItem.Formats_v1(
        original: ValidationTestFixtures.blob(mimeType: "image/png", size: 1_000_001)
      ).validate()
    }

    #expect(
      throws: BluemojiValidationError.blobMimeTypeNotAccepted(
        field: "blue.moji.collection.item#formats_v1.original",
        mimeType: "text/plain",
        accepted: ["image/*", "application/lottie+zip"]
      )
    ) {
      try BlueMojiCollectionItem.Formats_v1(
        original: ValidationTestFixtures.blob(mimeType: "text/plain", size: 100)
      ).validate()
    }

    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#formats_v1.webp_128",
        maxSize: 128_000,
        actual: 128_001
      )
    ) {
      try BlueMojiCollectionItem.Formats_v1(
        webp_128: ValidationTestFixtures.blob(size: 128_001)
      ).validate()
    }

    // stickerFormats_v0 boundaries
    try BlueMojiCollectionItem.StickerFormats_v0(
      png_512: ValidationTestFixtures.blob(size: 512_000),
      webp_512: ValidationTestFixtures.blob(size: 512_000),
      gif_512: ValidationTestFixtures.blob(size: 512_000),
      apng_512: ValidationTestFixtures.blob(size: 512_000),
      lottie: ValidationTestFixtures.blob(size: 512_000)
    ).validate()

    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#stickerFormats_v0.png_512",
        maxSize: 512_000,
        actual: 512_001
      )
    ) {
      try BlueMojiCollectionItem.StickerFormats_v0(
        png_512: ValidationTestFixtures.blob(size: 512_001)
      ).validate()
    }

    // Cascading validation through BlueMojiCollectionItem
    let cascadingInvalidItem = BlueMojiCollectionItem(
      name: ":wave:",
      createdAt: ValidationTestFixtures.date,
      formats: .blueMojiCollectionItemFormatsV1(BlueMojiCollectionItem.Formats_v1()),
      stickerFormats: .blueMojiCollectionItemStickerFormatsV0(
        BlueMojiCollectionItem.StickerFormats_v0(
          webp_512: ValidationTestFixtures.blob(size: 512_001)
        )
      )
    )
    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.collection.item#stickerFormats_v0.webp_512",
        maxSize: 512_000,
        actual: 512_001
      )
    ) {
      try cascadingInvalidItem.validate()
    }
  }

  @Test("Collection XRPC parameters and inputs enforce bounds")
  func collectionXrpcBounds() throws {
    // listCollection.limit: 1...100
    try BlueMojiCollectionListCollection.Parameters(limit: 1).validate()
    try BlueMojiCollectionListCollection.Parameters(limit: 100).validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.collection.listCollection.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiCollectionListCollection.Parameters(limit: 0).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.collection.listCollection.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiCollectionListCollection.Parameters(limit: 101).validate()
    }

    // saveToCollection.name: maxLength 512
    try BlueMojiCollectionSaveToCollection.Input(
      source: ValidationTestFixtures.identifier,
      name: String(repeating: "a", count: 512)
    ).validate()
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.saveToCollection.name",
        maxLength: 512,
        actual: 513
      )
    ) {
      try BlueMojiCollectionSaveToCollection.Input(
        source: ValidationTestFixtures.identifier,
        name: String(repeating: "a", count: 513)
      ).validate()
    }

    // searchItems.q: minLength 1, maxLength 100; limit: 1...100
    try BlueMojiCollectionSearchItems.Parameters(q: "a", limit: 1).validate()
    try BlueMojiCollectionSearchItems.Parameters(q: String(repeating: "a", count: 100), limit: 100)
      .validate()
    #expect(
      throws: BluemojiValidationError.stringTooShort(
        field: "blue.moji.collection.searchItems.q",
        minLength: 1,
        actual: 0
      )
    ) {
      try BlueMojiCollectionSearchItems.Parameters(q: "").validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.searchItems.q",
        maxLength: 100,
        actual: 101
      )
    ) {
      try BlueMojiCollectionSearchItems.Parameters(q: String(repeating: "a", count: 101)).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.collection.searchItems.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiCollectionSearchItems.Parameters(q: "wave", limit: 0).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.collection.searchItems.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiCollectionSearchItems.Parameters(q: "wave", limit: 101).validate()
    }

    // transcodeAnimation base64 maxLength caps
    try BlueMojiCollectionTranscodeAnimation.Input(
      data: String(repeating: "A", count: 1_333_336)
    ).validate()
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.transcodeAnimation.input.data",
        maxLength: 1_333_336,
        actual: 1_333_337
      )
    ) {
      try BlueMojiCollectionTranscodeAnimation.Input(
        data: String(repeating: "A", count: 1_333_337)
      ).validate()
    }

    try BlueMojiCollectionTranscodeAnimation.Output(
      webp128: String(repeating: "A", count: 170_668),
      webp512: String(repeating: "A", count: 682_668)
    ).validate()
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.transcodeAnimation.output.webp128",
        maxLength: 170_668,
        actual: 170_669
      )
    ) {
      try BlueMojiCollectionTranscodeAnimation.Output(
        webp128: String(repeating: "A", count: 170_669)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.collection.transcodeAnimation.output.webp512",
        maxLength: 682_668,
        actual: 682_669
      )
    ) {
      try BlueMojiCollectionTranscodeAnimation.Output(
        webp512: String(repeating: "A", count: 682_669)
      ).validate()
    }
  }
}

// MARK: - Feed Validation Tests

@Suite("Feed Validation")
struct FeedValidationTests {
  @Test("Feed types and parameters enforce count, uris, and limit bounds")
  func feedBounds() throws {
    // ReactionGroup.count: minimum 0
    try BlueMojiFeedDefs.ReactionGroup(emoji: ValidationTestFixtures.emojiRef(), count: 0)
      .validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.feed.defs#reactionGroup.count",
        minimum: 0,
        actual: -1
      )
    ) {
      try BlueMojiFeedDefs.ReactionGroup(emoji: ValidationTestFixtures.emojiRef(), count: -1)
        .validate()
    }

    // getReactionCounts.uris: maxLength 50
    try BlueMojiFeedGetReactionCounts.Parameters(
      uris: Array(repeating: ValidationTestFixtures.uri, count: 50)
    ).validate()
    #expect(
      throws: BluemojiValidationError.arrayTooLong(
        field: "blue.moji.feed.getReactionCounts.uris",
        maxLength: 50,
        actual: 51
      )
    ) {
      try BlueMojiFeedGetReactionCounts.Parameters(
        uris: Array(repeating: ValidationTestFixtures.uri, count: 51)
      ).validate()
    }

    // getReactions.limit: 1...100
    try BlueMojiFeedGetReactions.Parameters(uri: ValidationTestFixtures.uri, limit: 1).validate()
    try BlueMojiFeedGetReactions.Parameters(uri: ValidationTestFixtures.uri, limit: 100).validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.feed.getReactions.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiFeedGetReactions.Parameters(uri: ValidationTestFixtures.uri, limit: 0).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.feed.getReactions.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiFeedGetReactions.Parameters(uri: ValidationTestFixtures.uri, limit: 101)
        .validate()
    }

    // getTrending.limit: 1...100
    try BlueMojiFeedGetTrending.Parameters(limit: 1).validate()
    try BlueMojiFeedGetTrending.Parameters(limit: 100).validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.feed.getTrending.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiFeedGetTrending.Parameters(limit: 0).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.feed.getTrending.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiFeedGetTrending.Parameters(limit: 101).validate()
    }
  }
}

// MARK: - Packs Validation Tests

@Suite("Packs Validation")
struct PacksValidationTests {
  @Test("PackViewBasic and PackView enforce name, description, and item count bounds")
  func packViewBounds() throws {
    // PackViewBasic valid boundaries
    try ValidationTestFixtures.packViewBasic(
      name: "a",
      description: String(repeating: "b", count: 300),
      itemCount: 0
    ).validate()
    try ValidationTestFixtures.packViewBasic(name: String(repeating: "a", count: 64)).validate()

    #expect(
      throws: BluemojiValidationError.stringTooShort(
        field: "blue.moji.packs.defs#packViewBasic.name",
        minLength: 1,
        actual: 0
      )
    ) {
      try ValidationTestFixtures.packViewBasic(name: "").validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.defs#packViewBasic.name",
        maxLength: 64,
        actual: 65
      )
    ) {
      try ValidationTestFixtures.packViewBasic(name: String(repeating: "a", count: 65)).validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.defs#packViewBasic.description",
        maxLength: 3000,
        actual: 3025
      )
    ) {
      try ValidationTestFixtures.packViewBasic(
        description: String(repeating: "👨‍👩‍👧‍👦", count: 121)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.tooManyGraphemes(
        field: "blue.moji.packs.defs#packViewBasic.description",
        maxGraphemes: 300,
        actual: 301
      )
    ) {
      try ValidationTestFixtures.packViewBasic(
        description: String(repeating: "a", count: 301)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.packs.defs#packViewBasic.itemCount",
        minimum: 0,
        actual: -1
      )
    ) {
      try ValidationTestFixtures.packViewBasic(itemCount: -1).validate()
    }

    // PackView valid boundaries
    try ValidationTestFixtures.packView(
      name: "a",
      description: String(repeating: "b", count: 300),
      packItemCount: 0
    ).validate()
    try ValidationTestFixtures.packView(name: String(repeating: "a", count: 64)).validate()

    #expect(
      throws: BluemojiValidationError.stringTooShort(
        field: "blue.moji.packs.defs#packView.name",
        minLength: 1,
        actual: 0
      )
    ) {
      try ValidationTestFixtures.packView(name: "").validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.defs#packView.name",
        maxLength: 64,
        actual: 65
      )
    ) {
      try ValidationTestFixtures.packView(name: String(repeating: "a", count: 65)).validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.defs#packView.description",
        maxLength: 3000,
        actual: 3025
      )
    ) {
      try ValidationTestFixtures.packView(
        description: String(repeating: "👨‍👩‍👧‍👦", count: 121)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.tooManyGraphemes(
        field: "blue.moji.packs.defs#packView.description",
        maxGraphemes: 300,
        actual: 301
      )
    ) {
      try ValidationTestFixtures.packView(
        description: String(repeating: "a", count: 301)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.packs.defs#packView.packItemCount",
        minimum: 0,
        actual: -1
      )
    ) {
      try ValidationTestFixtures.packView(packItemCount: -1).validate()
    }
  }

  @Test("Packs XRPC parameters and BlueMojiPacksPack enforce all bounds")
  func packsXrpcAndRecordBounds() throws {
    // getActorPacks.limit: 1...100
    try BlueMojiPacksGetActorPacks.Parameters(actor: ValidationTestFixtures.identifier, limit: 1)
      .validate()
    try BlueMojiPacksGetActorPacks.Parameters(actor: ValidationTestFixtures.identifier, limit: 100)
      .validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.packs.getActorPacks.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiPacksGetActorPacks.Parameters(actor: ValidationTestFixtures.identifier, limit: 0)
        .validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.packs.getActorPacks.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiPacksGetActorPacks.Parameters(
        actor: ValidationTestFixtures.identifier, limit: 101
      ).validate()
    }

    // getPack.limit: 1...100
    try BlueMojiPacksGetPack.Parameters(pack: ValidationTestFixtures.uri, limit: 1).validate()
    try BlueMojiPacksGetPack.Parameters(pack: ValidationTestFixtures.uri, limit: 100).validate()
    #expect(
      throws: BluemojiValidationError.integerTooSmall(
        field: "blue.moji.packs.getPack.limit",
        minimum: 1,
        actual: 0
      )
    ) {
      try BlueMojiPacksGetPack.Parameters(pack: ValidationTestFixtures.uri, limit: 0).validate()
    }
    #expect(
      throws: BluemojiValidationError.integerTooLarge(
        field: "blue.moji.packs.getPack.limit",
        maximum: 100,
        actual: 101
      )
    ) {
      try BlueMojiPacksGetPack.Parameters(pack: ValidationTestFixtures.uri, limit: 101).validate()
    }

    // getPacks.uris: maxLength 25
    try BlueMojiPacksGetPacks.Parameters(
      uris: Array(repeating: ValidationTestFixtures.uri, count: 25)
    ).validate()
    #expect(
      throws: BluemojiValidationError.arrayTooLong(
        field: "blue.moji.packs.getPacks.uris",
        maxLength: 25,
        actual: 26
      )
    ) {
      try BlueMojiPacksGetPacks.Parameters(
        uris: Array(repeating: ValidationTestFixtures.uri, count: 26)
      ).validate()
    }

    // BlueMojiPacksPack record bounds
    try ValidationTestFixtures.packRecord(
      name: "a",
      description: String(repeating: "b", count: 300),
      icon: ValidationTestFixtures.blob(mimeType: "image/jpeg", size: 1_000_000)
    ).validate()
    try ValidationTestFixtures.packRecord(
      name: String(repeating: "a", count: 64),
      icon: ValidationTestFixtures.blob(mimeType: "image/png", size: 1_000_000)
    ).validate()

    #expect(
      throws: BluemojiValidationError.stringTooShort(
        field: "blue.moji.packs.pack.name",
        minLength: 1,
        actual: 0
      )
    ) {
      try ValidationTestFixtures.packRecord(name: "").validate()
    }
    #expect(
      throws: BluemojiValidationError.stringTooLong(
        field: "blue.moji.packs.pack.name",
        maxLength: 64,
        actual: 65
      )
    ) {
      try ValidationTestFixtures.packRecord(name: String(repeating: "a", count: 65)).validate()
    }
    #expect(
      throws: BluemojiValidationError.blobTooLarge(
        field: "blue.moji.packs.pack.icon",
        maxSize: 1_000_000,
        actual: 1_000_001
      )
    ) {
      try ValidationTestFixtures.packRecord(
        icon: ValidationTestFixtures.blob(mimeType: "image/png", size: 1_000_001)
      ).validate()
    }
    #expect(
      throws: BluemojiValidationError.blobMimeTypeNotAccepted(
        field: "blue.moji.packs.pack.icon",
        mimeType: "image/gif",
        accepted: ["image/png", "image/jpeg"]
      )
    ) {
      try ValidationTestFixtures.packRecord(
        icon: ValidationTestFixtures.blob(mimeType: "image/gif", size: 1024)
      ).validate()
    }
  }
}
