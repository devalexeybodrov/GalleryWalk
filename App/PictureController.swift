import UIKit

final class PictureController: UIViewController {
    private let work: Artwork
    private let shelf: ImageShelf
    private let imageView = UIImageView()
    private let message = UILabel()

    init(work: Artwork, shelf: ImageShelf) {
        self.work = work
        self.shelf = shelf
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = work.artist
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = .systemBackground
        imageView.contentMode = .scaleAspectFit
        imageView.accessibilityLabel = work.title
        imageView.isAccessibilityElement = true
        message.numberOfLines = 0
        message.textAlignment = .center
        message.font = .preferredFont(forTextStyle: .headline)
        let safe = view.safeAreaLayoutGuide
        view.addSubview(imageView)
        view.addSubview(message)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        message.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: safe.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: message.topAnchor, constant: -12),
            message.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
            message.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -20),
            message.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -18)
        ])
        loadPicture()
    }

    @objc private func loadPicture() {
        guard let url = work.imageURL else { return }
        message.text = "Loading…"
        navigationItem.rightBarButtonItem = nil
        Task { [weak self, shelf] in
            do {
                let image = try await shelf.image(at: url)
                guard let self = self else { return }
                self.imageView.image = image
                self.message.text = self.work.title + "  ·  " + self.work.year
            } catch {
                guard let self = self else { return }
                self.message.text = "Couldn’t load the painting."
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(
                    title: "Retry", style: .plain, target: self, action: #selector(self.loadPicture)
                )
            }
        }
    }
}
