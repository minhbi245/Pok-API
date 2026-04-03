import UIKit
import Combine
import SnapKit

final class PokemonListViewController: BaseViewController {

    // MARK: - Dependencies

    private let viewModel: PokemonListViewModel
    private let container: DIContainer

    // MARK: - UI Elements

    private let searchController = UISearchController(searchResultsController: nil)
    private let typeFilterView = TypeFilterView()
    private let errorStateView = ErrorStateView()
    private let emptyStateView = EmptyStateView()

    private lazy var collectionView: UICollectionView = {
        let layout = createGridLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = UIColor(hex: 0xF5F5F5)
        cv.register(PokemonCell.self, forCellWithReuseIdentifier: PokemonCell.reuseID)
        cv.delegate = self
        cv.dataSource = self
        cv.refreshControl = refreshControl
        return cv
    }()

    private let refreshControl = UIRefreshControl()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)

    // MARK: - Init

    init(viewModel: PokemonListViewModel, container: DIContainer) {
        self.viewModel = viewModel
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Pokedex"
        view.backgroundColor = UIColor(hex: 0xF5F5F5)
        setupSearchBar()
        setupUI()
        bindViewModel()
        viewModel.loadPokemon()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh favorite indicators when returning from detail
        collectionView.reloadData()
    }

    // MARK: - Setup

    private func setupSearchBar() {
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Pokemon"
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func setupUI() {
        view.addSubview(typeFilterView)
        view.addSubview(collectionView)
        view.addSubview(loadingIndicator)
        view.addSubview(errorStateView)
        view.addSubview(emptyStateView)

        typeFilterView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }

        collectionView.snp.makeConstraints { make in
            make.top.equalTo(typeFilterView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }

        loadingIndicator.snp.makeConstraints { $0.center.equalToSuperview() }

        errorStateView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        errorStateView.isHidden = true

        emptyStateView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        emptyStateView.isHidden = true

        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
    }

    // MARK: - Bindings

    private func bindViewModel() {
        // Search text → ViewModel
        searchController.searchBar.textDidChangePublisher
            .assign(to: &viewModel.$searchText)

        // Type filter → ViewModel
        typeFilterView.selectedType
            .assign(to: &viewModel.$selectedType)

        // Filtered pokemon → reload collection view
        viewModel.$filteredPokemon
            .receive(on: DispatchQueue.main)
            .sink { [weak self] pokemon in
                self?.collectionView.reloadData()
                self?.emptyStateView.isHidden = !pokemon.isEmpty || (self?.viewModel.isLoading == true)
            }
            .store(in: &cancellables)

        // Loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                guard let self else { return }
                if isLoading && self.viewModel.pokemon.isEmpty {
                    self.loadingIndicator.startAnimating()
                } else {
                    self.loadingIndicator.stopAnimating()
                    self.refreshControl.endRefreshing()
                }
            }
            .store(in: &cancellables)

        // Error state
        viewModel.$error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self else { return }
                self.errorStateView.isHidden = error == nil
                if let error { self.errorStateView.updateMessage(error) }
            }
            .store(in: &cancellables)

        // Retry on error
        errorStateView.retryTapped
            .sink { [weak self] in self?.viewModel.refresh() }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    @objc private func handleRefresh() {
        viewModel.refresh()
    }

    // MARK: - Layout

    private func createGridLayout() -> UICollectionViewCompositionalLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.5), heightDimension: .estimated(180))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(180))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])
        group.interItemSpacing = .fixed(4)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 4
        section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)

        return UICollectionViewCompositionalLayout(section: section)
    }
}

// MARK: - UICollectionViewDataSource

extension PokemonListViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.filteredPokemon.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PokemonCell.reuseID, for: indexPath) as? PokemonCell else {
            return UICollectionViewCell()
        }
        // Bounds-check to prevent index-out-of-range during debounced filter updates
        guard indexPath.item < viewModel.filteredPokemon.count else { return cell }
        let pokemon = viewModel.filteredPokemon[indexPath.item]
        cell.configure(with: pokemon, isFavorite: viewModel.isFavorite(id: pokemon.id))
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension PokemonListViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.item < viewModel.filteredPokemon.count else { return }
        let pokemon = viewModel.filteredPokemon[indexPath.item]
        let detailVM = PokemonDetailViewModel(
            pokemonID: pokemon.id,
            pokemonName: pokemon.name,
            fetchDetailUseCase: container.makeFetchPokemonDetailUseCase(),
            fetchEvolutionUseCase: container.makeFetchEvolutionChainUseCase(),
            favoritesRepository: container.favoritesRepository
        )
        let detailVC = PokemonDetailViewController(viewModel: detailVM)
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        // Only trigger pagination when showing unfiltered list and nearing end
        let isFiltering = !viewModel.searchText.isEmpty || viewModel.selectedType != nil
        let count = viewModel.filteredPokemon.count
        if !isFiltering && count > 4 && indexPath.item >= count - 4 {
            viewModel.loadMore()
        }
    }
}

// MARK: - UISearchBarDelegate

extension PokemonListViewController: UISearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        viewModel.searchText = ""
    }
}

// MARK: - UISearchBar Combine Extension

extension UISearchBar {
    /// Publisher emitting search text changes
    var textDidChangePublisher: AnyPublisher<String, Never> {
        NotificationCenter.default.publisher(for: UISearchTextField.textDidChangeNotification, object: searchTextField)
            .map { ($0.object as? UISearchTextField)?.text ?? "" }
            .prepend(text ?? "")
            .eraseToAnyPublisher()
    }
}
