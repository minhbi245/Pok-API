import UIKit

/// All 18 Pokemon types with associated colors
enum PokemonType: String, CaseIterable {
    case normal, fire, water, electric, grass, ice
    case fighting, poison, ground, flying, psychic, bug
    case rock, ghost, dragon, dark, steel, fairy

    var color: UIColor {
        switch self {
        case .normal:   return UIColor(hex: 0xA8A77A)
        case .fire:     return UIColor(hex: 0xEE8130)
        case .water:    return UIColor(hex: 0x6390F0)
        case .electric: return UIColor(hex: 0xF7D02C)
        case .grass:    return UIColor(hex: 0x7AC74C)
        case .ice:      return UIColor(hex: 0x96D9D6)
        case .fighting: return UIColor(hex: 0xC22E28)
        case .poison:   return UIColor(hex: 0xA33EA1)
        case .ground:   return UIColor(hex: 0xE2BF65)
        case .flying:   return UIColor(hex: 0xA98FF3)
        case .psychic:  return UIColor(hex: 0xF95587)
        case .bug:      return UIColor(hex: 0xA6B91A)
        case .rock:     return UIColor(hex: 0xB6A136)
        case .ghost:    return UIColor(hex: 0x735797)
        case .dragon:   return UIColor(hex: 0x6F35FC)
        case .dark:     return UIColor(hex: 0x705746)
        case .steel:    return UIColor(hex: 0xB7B7CE)
        case .fairy:    return UIColor(hex: 0xD685AD)
        }
    }

    /// Whether text on this type's color background should be dark
    var usesDarkText: Bool {
        switch self {
        case .electric, .ice, .ground, .steel: return true
        default: return false
        }
    }
}
