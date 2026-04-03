import Foundation

/// Single stat entry (HP, Attack, Defense, etc.)
struct PokemonStat {
    let name: String
    let baseStat: Int

    /// Maximum possible stat value for bar chart scaling
    static let maxValue: Int = 255

    /// Short display name for stat labels
    var shortName: String {
        switch name {
        case "hp": return "HP"
        case "attack": return "ATK"
        case "defense": return "DEF"
        case "special-attack": return "SATK"
        case "special-defense": return "SDEF"
        case "speed": return "SPD"
        default: return name.uppercased()
        }
    }
}
