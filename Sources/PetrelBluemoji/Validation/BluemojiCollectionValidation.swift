import Petrel

// MARK: - blue.moji.collection.defs

extension BlueMojiCollectionDefs.CollectionView: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      name,
      field: "blue.moji.collection.defs#collectionView.name",
      minLength: 1,
      maxLength: 64
    )
    try BluemojiValidation.validateOptionalString(
      description,
      field: "blue.moji.collection.defs#collectionView.description",
      maxLength: 3000,
      maxGraphemes: 300
    )
    try BluemojiValidation.validateOptionalInteger(
      collectionItemCount,
      field: "blue.moji.collection.defs#collectionView.collectionItemCount",
      minimum: 0
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.collection.defs#collectionView",
      keys: ["labels"]
    )
  }
}

// MARK: - blue.moji.collection.item

extension BlueMojiCollectionItem: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalString(
      fallbackText,
      field: "blue.moji.collection.item.fallbackText",
      maxLength: 64,
      maxGraphemes: 1
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.collection.item",
      keys: ["adultOnly", "labels"]
    )
    try formats.validate()
    try stickerFormats?.validate()
  }
}

extension BlueMojiCollectionItem.BlueMojiCollectionItemFormatsUnion: BluemojiValidatable {
  public func validate() throws {
    switch self {
    case .blueMojiCollectionItemFormatsV0(let value):
      try value.validate()
    case .blueMojiCollectionItemFormatsV1(let value):
      try value.validate()
    case .unexpected:
      break
    }
  }
}

extension BlueMojiCollectionItem.BlueMojiCollectionItemStickerFormatsUnion: BluemojiValidatable {
  public func validate() throws {
    switch self {
    case .blueMojiCollectionItemStickerFormatsV0(let value):
      try value.validate()
    case .unexpected:
      break
    }
  }
}

extension BlueMojiCollectionItem.ItemView: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalString(
      fallbackText,
      field: "blue.moji.collection.item#itemView.fallbackText",
      maxLength: 64,
      maxGraphemes: 1
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.collection.item#itemView",
      keys: ["adultOnly", "labels"]
    )
    try formats.validate()
    try stickerFormats?.validate()
    try originalCreator?.validate()
  }
}

extension BlueMojiCollectionItem.OriginalCreator: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateHandle(
      handle,
      field: "blue.moji.collection.item#originalCreator.handle"
    )
  }
}

extension BlueMojiCollectionItem.ItemViewFormatsUnion: BluemojiValidatable {
  public func validate() throws {
    switch self {
    case .blueMojiCollectionItemFormatsV0(let value):
      try value.validate()
    case .blueMojiCollectionItemFormatsV1(let value):
      try value.validate()
    case .unexpected:
      break
    }
  }
}

extension BlueMojiCollectionItem.ItemViewStickerFormatsUnion: BluemojiValidatable {
  public func validate() throws {
    switch self {
    case .blueMojiCollectionItemStickerFormatsV0(let value):
      try value.validate()
    case .unexpected:
      break
    }
  }
}

extension BlueMojiCollectionItem.Formats_v0: BluemojiValidatable {
  private static let originalAccept = ["image/*", "application/lottie+zip"]
  private static let originalMaxSize = 1_000_000
  private static let blobV0MaxSize = 262_144
  private static let bytesV0MaxLength = 65_536

  public func validate() throws {
    try BluemojiValidation.validateBlob(
      original,
      field: "blue.moji.collection.item#formats_v0.original",
      maxSize: Self.originalMaxSize,
      accept: Self.originalAccept
    )
    try BluemojiValidation.validateBlob(
      png_128,
      field: "blue.moji.collection.item#formats_v0.png_128",
      maxSize: Self.blobV0MaxSize
    )
    try BluemojiValidation.validateBytes(
      apng_128,
      field: "blue.moji.collection.item#formats_v0.apng_128",
      maxLength: Self.bytesV0MaxLength
    )
    try BluemojiValidation.validateBlob(
      gif_128,
      field: "blue.moji.collection.item#formats_v0.gif_128",
      maxSize: Self.blobV0MaxSize
    )
    try BluemojiValidation.validateBlob(
      webp_128,
      field: "blue.moji.collection.item#formats_v0.webp_128",
      maxSize: Self.blobV0MaxSize
    )
    try BluemojiValidation.validateBytes(
      lottie,
      field: "blue.moji.collection.item#formats_v0.lottie",
      maxLength: Self.bytesV0MaxLength
    )
  }
}

extension BlueMojiCollectionItem.Formats_v1: BluemojiValidatable {
  private static let originalAccept = ["image/*", "application/lottie+zip"]
  private static let originalMaxSize = 1_000_000
  private static let blobV1MaxSize = 128_000

  public func validate() throws {
    try BluemojiValidation.validateBlob(
      original,
      field: "blue.moji.collection.item#formats_v1.original",
      maxSize: Self.originalMaxSize,
      accept: Self.originalAccept
    )
    try BluemojiValidation.validateBlob(
      png_128,
      field: "blue.moji.collection.item#formats_v1.png_128",
      maxSize: Self.blobV1MaxSize
    )
    try BluemojiValidation.validateBlob(
      apng_128,
      field: "blue.moji.collection.item#formats_v1.apng_128",
      maxSize: Self.blobV1MaxSize
    )
    try BluemojiValidation.validateBlob(
      gif_128,
      field: "blue.moji.collection.item#formats_v1.gif_128",
      maxSize: Self.blobV1MaxSize
    )
    try BluemojiValidation.validateBlob(
      webp_128,
      field: "blue.moji.collection.item#formats_v1.webp_128",
      maxSize: Self.blobV1MaxSize
    )
    try BluemojiValidation.validateBlob(
      lottie,
      field: "blue.moji.collection.item#formats_v1.lottie",
      maxSize: Self.blobV1MaxSize
    )
  }
}

extension BlueMojiCollectionItem.StickerFormats_v0: BluemojiValidatable {
  private static let blobStickerMaxSize = 512_000

  public func validate() throws {
    try BluemojiValidation.validateBlob(
      png_512,
      field: "blue.moji.collection.item#stickerFormats_v0.png_512",
      maxSize: Self.blobStickerMaxSize
    )
    try BluemojiValidation.validateBlob(
      webp_512,
      field: "blue.moji.collection.item#stickerFormats_v0.webp_512",
      maxSize: Self.blobStickerMaxSize
    )
    try BluemojiValidation.validateBlob(
      gif_512,
      field: "blue.moji.collection.item#stickerFormats_v0.gif_512",
      maxSize: Self.blobStickerMaxSize
    )
    try BluemojiValidation.validateBlob(
      apng_512,
      field: "blue.moji.collection.item#stickerFormats_v0.apng_512",
      maxSize: Self.blobStickerMaxSize
    )
    try BluemojiValidation.validateBlob(
      lottie,
      field: "blue.moji.collection.item#stickerFormats_v0.lottie",
      maxSize: Self.blobStickerMaxSize
    )
  }
}

// MARK: - blue.moji.collection.getItem

extension BlueMojiCollectionGetItem.Output: BluemojiValidatable {
  public func validate() throws {
    try item.validate()
  }
}

// MARK: - blue.moji.collection.listCollection

extension BlueMojiCollectionListCollection.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.collection.listCollection.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiCollectionListCollection.Output: BluemojiValidatable {
  public func validate() throws {
    for item in items {
      try item.validate()
    }
  }
}

// MARK: - blue.moji.collection.putItem

extension BlueMojiCollectionPutItem.Input: BluemojiValidatable {}

extension BluemojiValidatable where Self == BlueMojiCollectionPutItem.Input {
  public func validate() throws {
    try self.item.validate()
  }
}

// MARK: - blue.moji.collection.saveToCollection

extension BlueMojiCollectionSaveToCollection.Input: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      name,
      field: "blue.moji.collection.saveToCollection.name",
      maxLength: 512
    )
  }
}

extension BlueMojiCollectionSaveToCollection.Output: BluemojiValidatable {
  public func validate() throws {
    try item.validate()
  }
}

// MARK: - blue.moji.collection.searchItems

extension BlueMojiCollectionSearchItems.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      q,
      field: "blue.moji.collection.searchItems.q",
      minLength: 1,
      maxLength: 100
    )
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.collection.searchItems.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiCollectionSearchItems.Output: BluemojiValidatable {
  public func validate() throws {
    for item in items {
      try item.validate()
    }
  }
}

// MARK: - blue.moji.collection.transcodeAnimation

extension BlueMojiCollectionTranscodeAnimation.Input: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      data,
      field: "blue.moji.collection.transcodeAnimation.input.data",
      maxLength: 1_333_336
    )
  }
}

extension BlueMojiCollectionTranscodeAnimation.Output: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalString(
      webp128,
      field: "blue.moji.collection.transcodeAnimation.output.webp128",
      maxLength: 170_668
    )
    try BluemojiValidation.validateOptionalString(
      webp512,
      field: "blue.moji.collection.transcodeAnimation.output.webp512",
      maxLength: 682_668
    )
  }
}

// MARK: - blue.moji.richtext.facet

extension BlueMojiRichtextFacet: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateDID(
      did,
      field: "blue.moji.richtext.facet.did"
    )
  }
}
