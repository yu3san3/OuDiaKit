public struct OuDiaStationTime: Hashable, Sendable {
    public var handling: Handling
    public var arrival: OuDiaTime?
    public var departure: OuDiaTime?

    public init(
        handling: Handling,
        arrival: OuDiaTime? = nil,
        departure: OuDiaTime? = nil
    ) {
        self.handling = handling
        self.arrival = arrival
        self.departure = departure
    }
}

extension OuDiaStationTime {
    /// `EkiJikoku` の `扱い` の値
    public enum Handling: String, Sendable {
        case stop = "1"
        case pass = "2"
        /// 別の線区を経由して、駅を通らない
        case notGoThrough = "3"
    }
}
