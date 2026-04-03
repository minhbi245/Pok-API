import Foundation

/// DTO for /pokemon/{id} response
struct PokemonDetailDTO: Decodable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let types: [PokemonTypeSlotDTO]
    let stats: [PokemonStatDTO]
    let abilities: [PokemonAbilityDTO]
    let sprites: PokemonSpritesDTO
    let species: NamedAPIResourceDTO
}

struct PokemonTypeSlotDTO: Decodable {
    let slot: Int
    let type: NamedAPIResourceDTO
}

struct PokemonStatDTO: Decodable {
    let baseStat: Int
    let effort: Int
    let stat: NamedAPIResourceDTO
}

struct PokemonAbilityDTO: Decodable {
    let ability: NamedAPIResourceDTO
    let isHidden: Bool
    let slot: Int
}

struct PokemonSpritesDTO: Decodable {
    let frontDefault: String?
    let other: OtherSpritesDTO?

    struct OtherSpritesDTO: Decodable {
        let officialArtwork: OfficialArtworkDTO?

        enum CodingKeys: String, CodingKey {
            case officialArtwork = "official-artwork"
        }
    }

    struct OfficialArtworkDTO: Decodable {
        let frontDefault: String?
    }
}
