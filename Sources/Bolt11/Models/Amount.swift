import Foundation

/// Multiplier for Lightning invoice amounts
public enum Multiplier: Character {
    case milli = "m"    // 0.001
    case micro = "u"    // 0.000001
    case nano = "n"     // 0.000000001
    case pico = "p"     // 0.000000000001
    
    /// Multiplier value relative to the base currency
    public var value: Decimal {
        switch self {
        case .milli: return 0.001
        case .micro: return 0.000001
        case .nano: return 0.000000001
        case .pico: return 0.000000000001
        }
    }
    
    /// Conversion factor to millisatoshis (for Bitcoin)
    /// 1 BTC = 100,000,000 satoshi = 100,000,000,000 millisatoshi
    public var millisatoshiFactor: Decimal {
        switch self {
        case .milli: return 100_000_000    // 1 mBTC = 100,000,000 msat
        case .micro: return 100_000        // 1 µBTC = 100,000 msat
        case .nano: return 100             // 1 nBTC = 100 msat
        case .pico: return 0.1             // 1 pBTC = 0.1 msat (sub-millisat)
        }
    }
}

/// Amount in a Lightning invoice
public struct Amount: Equatable {
    /// The numeric value
    public let value: UInt64
    
    /// The multiplier (if any)
    public let multiplier: Multiplier?
    
    /// Amount in millisatoshis
    /// Returns nil if the amount would be sub-millisatoshi (pico with non-zero trailing digit)
    /// or does not fit in UInt64
    public var millisatoshis: UInt64? {
        // Integer math: Decimal -> UInt64(truncating:) silently wrapped amounts above UInt64.max.
        let factor: UInt64
        switch multiplier {
        case nil: factor = 100_000_000_000 // no multiplier = BTC
        case .milli: factor = 100_000_000
        case .micro: factor = 100_000
        case .nano: factor = 100
        case .pico: return value % 10 == 0 ? value / 10 : nil // 1 pBTC = 0.1 msat
        }
        let (msat, overflow) = value.multipliedReportingOverflow(by: factor)
        return overflow ? nil : msat
    }
    
    public init(value: UInt64, multiplier: Multiplier?) {
        self.value = value
        self.multiplier = multiplier
    }
}

