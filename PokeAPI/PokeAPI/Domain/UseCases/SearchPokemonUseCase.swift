import Combine

final class SearchPokemonUseCase {

    private let repository: PokemonSearching

    init(repository: PokemonSearching) {
        self.repository = repository
    }

    func execute(query: String) -> AnyPublisher<[Pokemon], Error> {
        repository.searchPokemon(query: query)
    }
}
