import Petrel

// MARK: - blue.moji.feed.defs

extension BlueMojiFeedDefs.ReactionGroup: BluemojiValidatable {
    public func validate() throws {
        try BluemojiValidation.validateInteger(
            count,
            field: "blue.moji.feed.defs#reactionGroup.count",
            minimum: 0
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
