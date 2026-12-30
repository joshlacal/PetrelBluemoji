import Petrel

// MARK: - blue.moji.feed.defs

extension BlueMojiFeedDefs.ReactionGroup: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateInteger(
      count,
      field: "blue.moji.feed.defs#reactionGroup.count",
      minimum: 0
    )
    try emoji.validate()
  }
}

extension BlueMojiFeedDefs.ReactionView: BluemojiValidatable {
  public func validate() throws {
    try emoji.validate()
  }
}

// MARK: - blue.moji.feed.reaction

extension BlueMojiFeedReaction: BluemojiValidatable {
  public func validate() throws {
    try emoji.validate()
  }
}

extension BlueMojiFeedReaction.EmojiRef: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateModerationExtraFields(
      extraFields,
      lexiconPrefix: "blue.moji.feed.reaction#emojiRef",
      keys: ["adultOnly", "labels"]
    )
  }
}

// MARK: - blue.moji.feed.getReactionCounts

extension BlueMojiFeedGetReactionCounts.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateArray(
      uris,
      field: "blue.moji.feed.getReactionCounts.uris",
      maxLength: 50
    )
  }
}

extension BlueMojiFeedGetReactionCounts.SubjectReactionCounts: BluemojiValidatable {
  public func validate() throws {
    for group in groups {
      try group.validate()
    }
  }
}

extension BlueMojiFeedGetReactionCounts.Output: BluemojiValidatable {
  public func validate() throws {
    for count in counts {
      try count.validate()
    }
  }
}

// MARK: - blue.moji.feed.getReactions

extension BlueMojiFeedGetReactions.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.feed.getReactions.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiFeedGetReactions.Output: BluemojiValidatable {
  public func validate() throws {
    for group in groups {
      try group.validate()
    }
    for reaction in reactions {
      try reaction.validate()
    }
  }
}

// MARK: - blue.moji.feed.getTrending

extension BlueMojiFeedGetTrending.Parameters: BluemojiValidatable {
  public func validate() throws {
    try BluemojiValidation.validateOptionalInteger(
      limit,
      field: "blue.moji.feed.getTrending.limit",
      minimum: 1,
      maximum: 100
    )
  }
}

extension BlueMojiFeedGetTrending.Output: BluemojiValidatable {
  public func validate() throws {
    for item in items {
      try item.validate()
    }
  }
}
