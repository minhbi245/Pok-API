import Foundation

/// Maps DTO objects to Domain entities — Single Responsibility: only data transformation
enum PokemonMapper {

    /// Map PokemonDetailDTO to lightweight Pokemon list item
    static func mapToPokemon(from dto: PokemonDetailDTO) -> Pokemon {
        let types = dto.types
            .sorted { $0.slot < $1.slot }
            .compactMap { PokemonType(rawValue: $0.type.name) }
        let imageURL = extractImageURL(from: dto.sprites)
        return Pokemon(id: dto.id, name: dto.name.capitalized, imageURL: imageURL, types: types)
    }

    /// Map PokemonDetailDTO + PokemonSpeciesDTO to full PokemonDetail entity
    static func mapToDetail(detail: PokemonDetailDTO, species: PokemonSpeciesDTO) -> PokemonDetail {
        let types = detail.types
            .sorted { $0.slot < $1.slot }
            .compactMap { PokemonType(rawValue: $0.type.name) }

        let stats = detail.stats.map {
            PokemonStat(name: $0.stat.name, baseStat: $0.baseStat)
        }

        let abilities = detail.abilities
            .sorted { $0.slot < $1.slot }
            .map { $0.ability.name.replacingOccurrences(of: "-", with: " ").capitalized }

        let description = species.flavorTextEntries
            .first { $0.language.name == "en" }?
            .flavorText
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\u{0C}", with: " ") ?? ""

        let genus = species.genera
            .first { $0.language.name == "en" }?
            .genus ?? ""

        let imageURL = extractImageURL(from: detail.sprites)

        return PokemonDetail(
            id: detail.id,
            name: detail.name.capitalized,
            imageURL: imageURL,
            types: types,
            stats: stats,
            abilities: abilities,
            height: detail.height,
            weight: detail.weight,
            description: description,
            genus: genus,
            evolutionChainID: species.evolutionChain?.id
        )
    }

    /// Recursively map ChainLinkDTO to EvolutionChain entity
    static func mapChainLink(_ link: ChainLinkDTO) -> EvolutionChain {
        let speciesID = link.species.id ?? 0
        let imageURL = URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(speciesID).png")
        return EvolutionChain(
            speciesName: link.species.name.capitalized,
            speciesID: speciesID,
            imageURL: imageURL,
            evolvesTo: link.evolvesTo.map { mapChainLink($0) }
        )
    }

    /// Extract best available image URL from sprites (official artwork preferred)
    private static func extractImageURL(from sprites: PokemonSpritesDTO) -> URL? {
        sprites.other?.officialArtwork?.frontDefault
            .flatMap { URL(string: $0) }
            ?? sprites.frontDefault.flatMap { URL(string: $0) }
    }
}
