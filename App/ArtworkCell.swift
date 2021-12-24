import UIKit

final class ArtworkCell: UITableViewCell {
    static let identifier = "ArtworkCell"
    private let painting = UIImageView()
    private let nameLabel = UILabel()
    private let credit = UILabel()
    private let message = UILabel()
    private var request: Task<Void, Never>?

    // MARK: - Layout

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        painting.backgroundColor = .secondarySystemBackground
        painting.contentMode = .scaleAspectFill
        painting.clipsToBounds = true
        nameLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        nameLabel.numberOfLines = 0
        credit.font = .systemFont(ofSize: 15)
        credit.textColor = .secondaryLabel
        credit.numberOfLines = 0
        message.textColor = .secondaryLabel
        let views = UIStackView(arrangedSubviews: [painting, nameLabel, credit])
        views.axis = .vertical
        views.spacing = 5
        views.setCustomSpacing(12, after: painting)
        views.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(views)
        message.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(message)
        let bottom = views.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -22)
        bottom.priority = .defaultHigh
        NSLayoutConstraint.activate([
            views.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            views.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            views.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            bottom,
            painting.heightAnchor.constraint(equalTo: painting.widthAnchor, multiplier: 0.66),
            message.centerXAnchor.constraint(equalTo: painting.centerXAnchor),
            message.centerYAnchor.constraint(equalTo: painting.centerYAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        nil
    }

    // MARK: - Loading

    override func prepareForReuse() {
        super.prepareForReuse()
        request?.cancel()
        painting.image = nil
    }

    func show(_ work: Artwork, shelf: ImageShelf) {
        request?.cancel()
        painting.image = nil
        nameLabel.text = work.title
        credit.text = work.artist + "  ·  " + work.year
        message.text = "Loading…"
        request = Task { [weak self] in
            do {
                guard let url = work.imageURL else { throw URLError(.badURL) }
                let image = try await shelf.image(at: url)
                guard !Task.isCancelled else { return }
                self?.painting.image = image
                self?.message.text = nil
            } catch {
                guard !Task.isCancelled else { return }
                self?.message.text = "Couldn’t load this image"
            }
        }
    }
}
