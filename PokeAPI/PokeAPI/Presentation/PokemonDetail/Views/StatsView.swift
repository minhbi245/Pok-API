import UIKit
import SnapKit

/// Displays 6 Pokemon stats as horizontal bar charts
final class StatsView: UIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Base Stats"
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor(hex: 0x1D1D1D)
        return label
    }()

    private let stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()

    /// Stores (barView, percentage) for animation
    private var barData: [(view: UIView, percentage: CGFloat)] = []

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

    func configure(with stats: [PokemonStat], typeColor: UIColor) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        barData.removeAll()

        for stat in stats {
            let row = createStatRow(stat: stat, color: typeColor)
            stack.addArrangedSubview(row)
        }
    }

    /// Animate bars growing from zero to their target width
    func animateBars() {
        layoutIfNeeded()
        for (barView, percentage) in barData {
            guard let trackView = barView.superview else { continue }
            let targetWidth = trackView.bounds.width * percentage
            barView.snp.updateConstraints { make in
                make.width.equalTo(targetWidth)
            }
        }
        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut) {
            self.layoutIfNeeded()
        }
    }

    private func createStatRow(stat: PokemonStat, color: UIColor) -> UIView {
        let container = UIView()

        let nameLabel = UILabel()
        nameLabel.text = stat.shortName
        nameLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        nameLabel.textColor = UIColor(hex: 0x6B6B6B)
        nameLabel.textAlignment = .right

        let valueLabel = UILabel()
        valueLabel.text = "\(stat.baseStat)"
        valueLabel.font = .systemFont(ofSize: 14, weight: .medium)
        valueLabel.textColor = UIColor(hex: 0x1D1D1D)
        valueLabel.textAlignment = .right

        let trackView = UIView()
        trackView.backgroundColor = UIColor(hex: 0xE8E8E8)
        trackView.layer.cornerRadius = 3

        let barView = UIView()
        barView.backgroundColor = color
        barView.layer.cornerRadius = 3

        container.addSubview(nameLabel)
        container.addSubview(valueLabel)
        container.addSubview(trackView)
        trackView.addSubview(barView)

        nameLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
            make.width.equalTo(40)
        }

        valueLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.width.equalTo(36)
        }

        trackView.snp.makeConstraints { make in
            make.leading.equalTo(valueLabel.snp.trailing).offset(8)
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(6)
        }

        let percentage = CGFloat(stat.baseStat) / CGFloat(PokemonStat.maxValue)
        barView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalTo(0) // Start at 0, animate to proportional width
        }
        barData.append((view: barView, percentage: percentage))

        container.snp.makeConstraints { make in
            make.height.equalTo(20)
        }

        return container
    }
}
