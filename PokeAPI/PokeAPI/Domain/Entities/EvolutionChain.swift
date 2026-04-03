import Foundation

/// Recursive evolution chain structure
struct EvolutionChain {
    let speciesName: String
    let speciesID: Int
    let imageURL: URL?
    let evolvesTo: [EvolutionChain]
}
