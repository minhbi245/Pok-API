import Combine

final class FetchPokemonDetailUseCase {

    private let repository: PokemonDetailFetching

    init(repository: PokemonDetailFetching) {
        self.repository = repository
    }

    func execute(id: Int) -> AnyPublisher<PokemonDetail, Error> {
        repository.fetchPokemonDetail(id: id)
    }
}
