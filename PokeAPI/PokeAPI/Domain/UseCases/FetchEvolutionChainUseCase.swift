import Combine

final class FetchEvolutionChainUseCase {

    private let repository: EvolutionChainFetching

    init(repository: EvolutionChainFetching) {
        self.repository = repository
    }

    func execute(id: Int) -> AnyPublisher<EvolutionChain, Error> {
        repository.fetchEvolutionChain(id: id)
    }
}
