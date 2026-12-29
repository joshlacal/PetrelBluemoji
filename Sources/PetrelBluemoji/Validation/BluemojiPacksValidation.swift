import Petrel

// MARK: - blue.moji.packs.defs

extension BlueMojiPacksDefs.PackViewBasic: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      name,
      field: "blue.moji.packs.defs#packViewBasic.name",
      minLength: 1,
      maxLength: 64
    )
    try BluemojiValidation.validateOptionalString(
      description,
      field: "blue.moji.packs.defs#packViewBasic.description",
      maxLength: 3000,
      maxGraphemes: 300
    )
    try BluemojiValidation.validateOptionalInteger(
      itemCount,
      field: "blue.moji.packs.defs#packViewBasic.itemCount",
      minimum: 0
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.packs.defs#packViewBasic",
      keys: ["labels"]
    )
  }
}

extension BlueMojiPacksDefs.PackView: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateString(
      name,
      field: "blue.moji.packs.defs#packView.name",
      minLength: 1,
      maxLength: 64
    )
    try BluemojiValidation.validateOptionalString(
      description,
      field: "blue.moji.packs.defs#packView.description",
      maxLength: 3000,
      maxGraphemes: 300
    )
    try BluemojiValidation.validateOptionalInteger(
      packItemCount,
      field: "blue.moji.packs.defs#packView.packItemCount",
      minimum: 0
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.packs.defs#packView",
      keys: ["labels"]
    )
  }
}

extension BlueMojiPacksDefs.PackItemView: BluemojiValidatable {
  public func validate() throws {
    try subject.validate()
  }
}

// MARK: - blue.moji.packs.getActorPacks

extension BlueMojiPacksGetActorPacks.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.packs.getActorPacks.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiPacksGetActorPacks.Output: BluemojiValidatable {
  public func validate() throws {
    for pack in packs {
      try pack.validate()
    }
  }
}

// MARK: - blue.moji.packs.getPack

extension BlueMojiPacksGetPack.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.packs.getPack.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiPacksGetPack.Output: BluemojiValidatable {
  public func validate() throws {
    try pack.validate()
    for item in items {
      try item.validate()
    }
  }
}

// MARK: - blue.moji.packs.getPacks

extension BlueMojiPacksGetPacks.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateArray(
      uris,
      field: "blue.moji.packs.getPacks.uris",
      maxLength: 25
    )
  }
}

extension BlueMojiPacksGetPacks.Output: BluemojiValidatable {
  public func validate() throws {
    for pack in packs {
      try pack.validate()
    }
  }
}

// MARK: - blue.moji.packs.pack

extension BlueMojiPacksPack: BluemojiValidatable {
  private static let iconAccept = ["image/png", "image/jpeg"]
  private static let iconMaxSize = 1_000_000

  public func validate() throws {
    try BluemojiValidation.validateString(
      name,
      field: "blue.moji.packs.pack.name",
      minLength: 1,
      maxLength: 64
    )
    try BluemojiValidation.validateOptionalString(
      description,
      field: "blue.moji.packs.pack.description",
      maxLength: 3000,
      maxGraphemes: 300
    )
    try BluemojiValidation.validateBlob(
      icon,
      field: "blue.moji.packs.pack.icon",
      maxSize: Self.iconMaxSize,
      accept: Self.iconAccept
    )
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.packs.pack",
      keys: ["adultOnly", "labels"]
    )
  }
}
