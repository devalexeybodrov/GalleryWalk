# Gallery Walk

I kept scrolling up and down past the same paintings and wondered how often I was downloading the same image.

<img src="Docs/GalleryWalk.png" width="285" alt="Van Gogh and Hokusai in the gallery list">

Scroll down to Turner and back up to Van Gogh. Tap a picture to see the whole work. If the network drops, tap the missing picture to try again.

I thought cancelling a cell's request would be enough. Then I opened the detail screen while that cell was still loading. Both screens needed the same bytes. [ImageShelf](App/ImageShelf.swift) keeps a task for each URL so they can share it. A reused cell ignores the old result while the detail screen still gets its picture.

I used NSCache for the images and an [actor](App/ImageFiles.swift) for files in the Caches folder. There are only three fixed URLs. There’s no expiration timer, and iOS can clear the files. The first visit needs a connection. The tests use a tiny generated image, including a run with a damaged file followed by an offline visit.

## The paintings

All three are public domain works from The Metropolitan Museum of Art’s [Open Access collection](https://metmuseum.github.io/).

- [Wheat Field with Cypresses](https://www.metmuseum.org/art/collection/search/436535) by Vincent van Gogh
- [Under the Wave off Kanagawa](https://www.metmuseum.org/art/collection/search/45434) by Katsushika Hokusai
- [Venice, from the Porch of Madonna della Salute](https://www.metmuseum.org/art/collection/search/437853) by J. M. W. Turner

## Run it

Open [GalleryWalk.xcodeproj](GalleryWalk.xcodeproj) and select an iPhone simulator. Press ⌘R to run or ⌘U to run the tests. No external packages.

The December 2021 target is Xcode 13.2, Swift 5.5.2, iOS 15.2 SDK and iOS 15 or later. I ran the tests and took the screenshot with Xcode 26.3 on an iPhone 15 Pro simulator running iOS 18.6.

Reconstructed exercise. Author dates and times follow a reconstructed study schedule. Committer dates record the rebuild.
