import Foundation
import Combine

@MainActor
final class PokemonListViewModel {

    // MARK: - Published State

    @Published private(set) var pokemon: [Pokemon] = []
    @Published private(set) var filteredPokemon: [Pokemon] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    @Published var searchText = ""
    @Published var selectedType: PokemonType?

    // MARK: - Pagination

    private var currentOffset = 0
    private var canLoadMore = true
    private let pageSize = 20

    // MARK: - Dependencies

    private let fetchListUseCase: FetchPokemonListUseCase
    private let favoritesRepository: FavoritesRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var loadCancellable: AnyCancellable?

    init(fetchListUseCase: FetchPokemonListUseCase, favoritesRepository: FavoritesRepositoryProtocol) {
        self.fetchListUseCase = fetchListUseCase
        self.favoritesRepository = favoritesRepository
        setupFilterPipeline()
    }

    // MARK: - Combine Filter Pipeline

    private func setupFilterPipeline() {
        // Combine search text + type filter + pokemon list → filtered results
        Publishers.CombineLatest3($searchText, $selectedType, $pokemon)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .map { searchText, selectedType, allPokemon in
                var result = allPokemon

                // Filter by type
                if let type = selectedType {
                    result = result.filter { $0.types.contains(type) }
                }

                // Filter by search text (prefix match on name)
                let query = searchText.lowercased().trimmingCharacters(in: .whitespaces)
                if !query.isEmpty {
                    result = result.filter { $0.name.lowercased().contains(query) }
                }

                return result
            }
            .assign(to: &$filteredPokemon)
    }

    // MARK: - Actions

    func loadPokemon() {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        loadCancellable = fetchListUseCase.execute(offset: currentOffset, limit: pageSize)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let err) = completion {
                        self?.error = err.localizedDescription
                    }
                },
                receiveValue: { [weak self] newPokemon in
                    guard let self else { return }
                    self.pokemon.append(contentsOf: newPokemon)
                    self.currentOffset += newPokemon.count
                    self.canLoadMore = newPokemon.count == self.pageSize
                }
            )
    }

    func loadMore() {
        guard canLoadMore, !isLoading else { return }
        loadPokemon()
    }

    func refresh() {
        loadCancellable?.cancel()
        loadCancellable = nil
        isLoading = false
        currentOffset = 0
        canLoadMore = true
        pokemon.removeAll()
        loadPokemon()
    }

    func isFavorite(id: Int) -> Bool {
        favoritesRepository.isFavorite(id: id)
    }

    func clearFilters() {
        searchText = ""
        selectedType = nil
    }
}
