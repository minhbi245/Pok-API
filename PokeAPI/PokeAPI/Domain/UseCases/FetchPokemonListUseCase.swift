import Combine

final class FetchPokemonListUseCase {

    private let repository: PokemonListFetching

    init(repository: PokemonListFetching) {
        self.repository = repository
    }

    func execute(offset: Int, limit: Int = 20) -> AnyPublisher<[Pokemon], Error> {
        repository.fetchPokemonList(offset: offset, limit: limit)
    }
}
