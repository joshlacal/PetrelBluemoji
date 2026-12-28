import Foundation
import Petrel

extension QueryParameterEncoder {
    /// Encodes `[ATProtocolURI]` `"uris"` parameters as a single comma-joined query item.
    ///
    /// Both `blue.moji.feed.getReactionCounts` and `blue.moji.packs.getPacks` declare
    /// `uris` as an array of `at-uri` values in their lexicons, with the AppView contract
    /// requiring a single comma-joined `uris=at://a,at://b` query parameter rather than
    /// repeated `uris=` keys (which the AppView overwrites with the last value).
    ///
    /// Kept `internal` so this behavior applies only to `PetrelBluemoji` parameter encoders
    /// without affecting `Petrel` or downstream modules.
    static func append(
        _ values: [ATProtocolURI],
        name: String,
        to items: inout [URLQueryItem]
    ) {
        guard !values.isEmpty else {
            return
        }
        guard name == "uris" else {
            for element in values {
                if let item = element.asQueryItem(name: name) {
                    items.append(item)
                }
            }
            return
        }
        items.append(
            URLQueryItem(
                name: name,
                value: values.map { $0.uriString() }.joined(separator: ",")
            )
        )
    }
}
