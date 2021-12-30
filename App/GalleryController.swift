import UIKit

final class GalleryController: UITableViewController {
    private let shelf = ImageShelf(files: ImageFiles.cache())
    private let works = Artwork.collection
    private var openedRow: IndexPath?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Gallery Walk"
        tableView.separatorStyle = .none
        let credit = UILabel(frame: CGRect(x: 0, y: 0, width: 0, height: 55))
        credit.text = "The Metropolitan Museum of Art · Open Access"
        credit.font = .preferredFont(forTextStyle: .footnote)
        credit.textAlignment = .center
        credit.textColor = .secondaryLabel
        credit.adjustsFontSizeToFitWidth = true
        tableView.tableFooterView = credit
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 325
        tableView.register(ArtworkCell.self, forCellReuseIdentifier: ArtworkCell.identifier)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let row = openedRow else { return }
        openedRow = nil
        tableView.reloadRows(at: [row], with: .none)
    }

    override func tableView(_: UITableView, didSelectRowAt indexPath: IndexPath) {
        openedRow = indexPath
        let detail = PictureController(work: works[indexPath.row], shelf: shelf)
        navigationController?.pushViewController(detail, animated: true)
    }

    override func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        works.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ArtworkCell.identifier, for: indexPath)
        (cell as? ArtworkCell)?.show(works[indexPath.row], shelf: shelf)
        return cell
    }
}
