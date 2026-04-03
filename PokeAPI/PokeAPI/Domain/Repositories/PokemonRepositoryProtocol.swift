import Combine

/// Contract for Pokemon data access — implemented by Data layer
protocol PokemonRepositoryProtocol {
    func fetchPokemonList(offset: Int, limit: Int) -> AnyPublisher<[Pokemon], Error>
    func fetchPokemonDetail(id: Int) -> AnyPublisher<PokemonDetail, Error>
    func fetchEvolutionChain(id: Int) -> AnyPublisher<EvolutionChain, Error>
    func searchPokemon(query: String) -> AnyPublisher<[Pokemon], Error>
}
