import OuDiaTree

struct OuDiaKey<Value: Equatable & Sendable>: Sendable {
    let name: String
    let coding: OuDiaValueCoding<Value>
    let presence: Presence
}

extension OuDiaKey {
    enum Presence: Sendable {
        case required
        case optional(defaultValue: Value)
        /// キーが無ければ `defaultValue` として読む。新しく作ったブロックには、値が `defaultValue` と同じでも書く。
        case alwaysWrittenByOuDia(defaultValue: Value)
    }
}

enum OuDiaBlockOrigin {
    case loaded
    case created
}

extension OuDiaNode {
    func value<Value>(
        for key: OuDiaKey<Value>,
        blockName: String
    ) throws(OuDiaFileFormatError) -> Value {
        let bytes = value(forKey: key.name)
        guard let bytes else {
            switch key.presence {
            case .required:
                throw .missingKey(
                    key: key.name,
                    blockName: blockName
                )
            case let .optional(defaultValue), let .alwaysWrittenByOuDia(defaultValue):
                return defaultValue
            }
        }

        let value = key.coding.decode(bytes)
        guard let value else {
            let valueText = OuDiaTextEncoding.string(from: bytes)
                ?? String(
                    decoding: bytes,
                    as: UTF8.self
                )
            throw .invalidValue(
                key: key.name,
                value: valueText
            )
        }

        return value
    }

    mutating func setValue<Value>(
        _ value: Value,
        for key: OuDiaKey<Value>,
        blockOrigin origin: OuDiaBlockOrigin
    ) throws(OuDiaFileFormatError) {
        let originalBytes = self.value(forKey: key.name)
        if let originalBytes {
            let originalValue = key.coding.decode(originalBytes)
            guard originalValue != value else { return }
        } else {
            let isOmitted =
                switch key.presence {
                case .required: false
                case let .optional(defaultValue): value == defaultValue
                case let .alwaysWrittenByOuDia(defaultValue): origin == .loaded && value == defaultValue
                }
            guard !isOmitted else { return }
        }

        setValue(
            try key.coding.encode(value),
            forKey: key.name
        )
    }
}
