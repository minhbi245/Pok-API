import UIKit
import SnapKit
import Kingfisher

/// Grid cell displaying Pokemon sprite, name, ID, and type badges
final class PokemonCell: UICollectionViewCell {

    static let reuseID = "PokemonCell"

    // MARK: - UI Elements

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        return view
    }()

    private let spriteImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = UIColor(hex: 0x1D1D1D)
        return label
    }()

    private let idLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(hex: 0x6B6B6B)
        return label
    }()

    private let typesStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        return stack
    }()

    private let favoriteIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "heart.fill")
        iv.tintColor = UIColor(hex: 0xFF3B30)
        iv.isHidden = true
        return iv
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        spriteImageView.kf.cancelDownloadTask()
        spriteImageView.image = nil
        typesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        favoriteIcon.isHidden = true
    }

    // MARK: - Setup

    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { $0.edges.equalToSuperview().inset(4) }

        [spriteImageView, nameLabel, idLabel, typesStack, favoriteIcon].forEach {
            containerView.addSubview($0)
        }

        spriteImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.centerX.equalToSuperview()
            make.size.equalTo(80)
        }

        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(spriteImageView.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(12)
        }

        idLabel.snp.makeConstraints { make in
            make.centerY.equalTo(nameLabel)
            make.trailing.equalToSuperview().inset(12)
        }

        typesStack.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(6)
            make.leading.equalToSuperview().offset(12)
            make.bottom.lessThanOrEqualToSuperview().inset(12)
        }

        favoriteIcon.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview().inset(8)
            make.size.equalTo(16)
        }
    }

    // MARK: - Configure

    func configure(with pokemon: Pokemon, isFavorite: Bool) {
        nameLabel.text = pokemon.name
        idLabel.text = String(format: "#%03d", pokemon.id)
        favoriteIcon.isHidden = !isFavorite

        if let url = pokemon.imageURL {
            spriteImageView.kf.setImage(
                with: url,
                options: [.transition(.fade(0.2)), .cacheOriginalImage]
            )
        }

        typesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for type in pokemon.types {
            typesStack.addArrangedSubview(TypeBadgeView(type: type))
        }
    }
}
