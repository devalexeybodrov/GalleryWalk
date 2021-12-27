import UIKit

final class GalleryController: UITableViewController {
    private let shelf = ImageShelf(files: ImageFiles.cache())
    private let works = Artwork.collection

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Gallery Walk"
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 325
        tableView.register(ArtworkCell.self, forCellReuseIdentifier: ArtworkCell.identifier)
    }

    override func tableView(_: UITableView, titleForFooterInSection _: Int) -> String? {
        "The Metropolitan Museum of Art · Open Access"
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
