import Foundation

/// All 18 Pokemon types — Domain layer, no UIKit dependency
enum PokemonType: String, CaseIterable {
    case normal, fire, water, electric, grass, ice
    case fighting, poison, ground, flying, psychic, bug
    case rock, ghost, dragon, dark, steel, fairy
}
