import UIKit
import SnapKit

/// Displays Pokemon height, weight, and abilities
final class AboutView: UIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "About"
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor(hex: 0x1D1D1D)
        return label
    }()

    private let stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(titleLabel)
        addSubview(stack)
        titleLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
        }
        stack.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    func configure(with detail: PokemonDetail) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        stack.addArrangedSubview(makeRow(label: "Height", value: detail.formattedHeight))
        stack.addArrangedSubview(makeRow(label: "Weight", value: detail.formattedWeight))
        stack.addArrangedSubview(makeRow(label: "Abilities", value: detail.abilities.joined(separator: ", ")))
    }

    private func makeRow(label: String, value: String) -> UIView {
        let container = UIView()
        let titleLabel = UILabel()
        titleLabel.text = label
        titleLabel.font = .systemFont(ofSize: 15)
        titleLabel.textColor = UIColor(hex: 0x6B6B6B)

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 15)
        valueLabel.textColor = UIColor(hex: 0x1D1D1D)
        valueLabel.numberOfLines = 0

        container.addSubview(titleLabel)
        container.addSubview(valueLabel)

        titleLabel.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalTo(80)
        }
        valueLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel.snp.trailing).offset(16)
            make.trailing.top.bottom.equalToSuperview()
        }
        return container
    }
}
