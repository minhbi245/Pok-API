import UIKit
import Combine
import SnapKit

final class PokemonDetailViewController: BaseViewController {

    // MARK: - Dependencies

    private let viewModel: PokemonDetailViewModel

    // MARK: - UI Elements

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        return sv
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 24
        return stack
    }()

    private let headerView = DetailHeaderView()
    private let aboutView = AboutView()
    private let statsView = StatsView()
    private let evolutionView = EvolutionChainView()
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17)
        label.textColor = UIColor(hex: 0x1D1D1D)
        label.numberOfLines = 0
        return label
    }()

    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorStateView = ErrorStateView()

    // MARK: - Init

    init(viewModel: PokemonDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.pokemonName
        view.backgroundColor = .white
        navigationItem.largeTitleDisplayMode = .never
        setupFavoriteButton()
        setupUI()
        bindViewModel()
        viewModel.loadDetail()
    }

    // MARK: - Setup

    private func setupFavoriteButton() {
        updateFavoriteButton()
    }

    private func updateFavoriteButton() {
        let imageName = viewModel.isFavorite ? "heart.fill" : "heart"
        let tintColor = viewModel.isFavorite ? UIColor(hex: 0xFF3B30) : .systemGray
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: imageName),
            style: .plain,
            target: self,
            action: #selector(favoriteTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = tintColor
    }

    private func setupUI() {
        view.addSubview(scrollView)
        view.addSubview(loadingIndicator)
        view.addSubview(errorStateView)

        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        scrollView.addSubview(contentStack)

        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 16, bottom: 32, right: 16))
            make.width.equalTo(scrollView).offset(-32)
        }

        contentStack.addArrangedSubview(headerView)
        contentStack.addArrangedSubview(descriptionLabel)
        contentStack.addArrangedSubview(aboutView)
        contentStack.addArrangedSubview(statsView)
        contentStack.addArrangedSubview(evolutionView)

        evolutionView.isHidden = true
        scrollView.isHidden = true

        loadingIndicator.snp.makeConstraints { $0.center.equalToSuperview() }
        loadingIndicator.startAnimating()

        errorStateView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        errorStateView.isHidden = true
    }

    // MARK: - Bindings

    private func bindViewModel() {
        viewModel.$detail
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] detail in
                guard let self else { return }
                self.headerView.configure(with: detail)
                self.descriptionLabel.text = detail.description
                self.aboutView.configure(with: detail)
                let typeColor = detail.types.first?.color ?? .systemGray
                self.statsView.configure(with: detail.stats, typeColor: typeColor)
                self.scrollView.isHidden = false
                // Animate stat bars after a short delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                    self?.statsView.animateBars()
                }
            }
            .store(in: &cancellables)

        viewModel.$evolutionChain
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] chain in
                self?.evolutionView.configure(with: chain)
                self?.evolutionView.isHidden = false
            }
            .store(in: &cancellables)

        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
                }
            }
            .store(in: &cancellables)

        viewModel.$error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                self?.errorStateView.isHidden = error == nil
                if let error { self?.errorStateView.updateMessage(error) }
            }
            .store(in: &cancellables)

        viewModel.$isFavorite
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateFavoriteButton() }
            .store(in: &cancellables)

        errorStateView.retryTapped
            .sink { [weak self] in self?.viewModel.loadDetail() }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    @objc private func favoriteTapped() {
        viewModel.toggleFavorite()
    }
}
