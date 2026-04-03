import UIKit
import SnapKit
import Kingfisher

/// Header with large Pokemon image, name, ID, and type badges
final class DetailHeaderView: UIView {

    private let backgroundTintView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 24
        return view
    }()

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textColor = UIColor(hex: 0x1D1D1D)
        label.textAlignment = .center
        return label
    }()

    private let idLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor(hex: 0x6B6B6B)
        label.textAlignment = .center
        return label
    }()

    private let genusLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = UIColor(hex: 0x6B6B6B)
        label.textAlignment = .center
        return label
    }()

    private let typesStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    private func setupUI() {
        [backgroundTintView, imageView, nameLabel, idLabel, genusLabel, typesStack].forEach { addSubview($0) }

        backgroundTintView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(220)
        }

        imageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(10)
            make.size.equalTo(200)
        }

        let nameRow = UIStackView(arrangedSubviews: [nameLabel, idLabel])
        nameRow.axis = .horizontal
        nameRow.spacing = 8
        nameRow.alignment = .lastBaseline
        addSubview(nameRow)

        nameRow.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
        }

        genusLabel.snp.makeConstraints { make in
            make.top.equalTo(nameRow.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
        }

        typesStack.snp.makeConstraints { make in
            make.top.equalTo(genusLabel.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().inset(8)
        }
    }

    func configure(with detail: PokemonDetail) {
        nameLabel.text = detail.name
        idLabel.text = String(format: "#%03d", detail.id)
        genusLabel.text = detail.genus

        if let url = detail.imageURL {
            imageView.kf.setImage(with: url, options: [.transition(.fade(0.3))])
        }

        // Type badges
        typesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for type in detail.types {
            typesStack.addArrangedSubview(TypeBadgeView(type: type))
        }

        // Background tint from primary type
        if let primaryType = detail.types.first {
            backgroundTintView.backgroundColor = primaryType.color.withAlphaComponent(0.15)
        }
    }
}
