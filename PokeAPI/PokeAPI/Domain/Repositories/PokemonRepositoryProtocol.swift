import Combine

/// Focused protocols for Interface Segregation — each consumer depends only on what it needs

/// Fetch paginated pokemon list
protocol PokemonListFetching {
    func fetchPokemonList(offset: Int, limit: Int) -> AnyPublisher<[Pokemon], Error>
}

/// Fetch single pokemon detail (combines pokemon + species data)
protocol PokemonDetailFetching {
    func fetchPokemonDetail(id: Int) -> AnyPublisher<PokemonDetail, Error>
}

/// Fetch evolution chain by ID
protocol EvolutionChainFetching {
    func fetchEvolutionChain(id: Int) -> AnyPublisher<EvolutionChain, Error>
}

/// Search pokemon by name
protocol PokemonSearching {
    func searchPokemon(query: String) -> AnyPublisher<[Pokemon], Error>
}

/// Composite protocol — used by DIContainer for the single implementation
typealias PokemonRepositoryProtocol = PokemonListFetching & PokemonDetailFetching & EvolutionChainFetching & PokemonSearching
