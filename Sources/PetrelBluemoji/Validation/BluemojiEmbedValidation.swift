import Petrel

// MARK: - blue.moji.embed.sticker

extension BlueMojiEmbedSticker.ViewSticker: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.embed.sticker#viewSticker",
      keys: ["labels"]
    )
  }
}

extension BlueMojiEmbedSticker.View: BluemojiValidatable {
  public func validate() throws {
    try sticker.validate()
  }
}
