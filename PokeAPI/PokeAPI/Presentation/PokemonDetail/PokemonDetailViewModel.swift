import Foundation
import Combine

final class PokemonDetailViewModel {

    // MARK: - Published State

    @Published var detail: PokemonDetail?
    @Published var evolutionChain: EvolutionChain?
    @Published var isLoading = true
    @Published var isFavorite = false
    @Published var error: String?

    // MARK: - Properties

    let pokemonID: Int
    let pokemonName: String

    // MARK: - Dependencies

    private let fetchDetailUseCase: FetchPokemonDetailUseCase
    private let fetchEvolutionUseCase: FetchEvolutionChainUseCase
    private let favoritesRepository: FavoritesRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    init(
        pokemonID: Int,
        pokemonName: String,
        fetchDetailUseCase: FetchPokemonDetailUseCase,
        fetchEvolutionUseCase: FetchEvolutionChainUseCase,
        favoritesRepository: FavoritesRepositoryProtocol
    ) {
        self.pokemonID = pokemonID
        self.pokemonName = pokemonName
        self.fetchDetailUseCase = fetchDetailUseCase
        self.fetchEvolutionUseCase = fetchEvolutionUseCase
        self.favoritesRepository = favoritesRepository
        self.isFavorite = favoritesRepository.isFavorite(id: pokemonID)
    }

    // MARK: - Actions

    func loadDetail() {
        isLoading = true
        error = nil

        fetchDetailUseCase.execute(id: pokemonID)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let err) = completion {
                        self?.error = err.localizedDescription
                    }
                },
                receiveValue: { [weak self] detail in
                    self?.detail = detail
                    // Load evolution chain if available
                    if let chainID = detail.evolutionChainID {
                        self?.loadEvolutionChain(id: chainID)
                    }
                }
            )
            .store(in: &cancellables)
    }

    @Published var evolutionError: String?

    private func loadEvolutionChain(id: Int) {
        fetchEvolutionUseCase.execute(id: id)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let err) = completion {
                        self?.evolutionError = err.localizedDescription
                    }
                },
                receiveValue: { [weak self] chain in
                    self?.evolutionChain = chain
                }
            )
            .store(in: &cancellables)
    }

    func toggleFavorite() {
        if isFavorite {
            favoritesRepository.removeFavorite(id: pokemonID)
        } else {
            favoritesRepository.addFavorite(id: pokemonID)
        }
        isFavorite.toggle()
    }
}
