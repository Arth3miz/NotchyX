import UIKit
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let providers = item.attachments else {
            extensionContext?.completeRequest(returningItems: nil)
            return
        }
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.url.identifier) { data, _ in
                    if let url = data as? URL {
                        ShelfSharedStore.append(title: url.absoluteString, type: "link")
                    }
                    DispatchQueue.main.async { self.extensionContext?.completeRequest(returningItems: nil) }
                }
                return
            }
        }
        extensionContext?.completeRequest(returningItems: nil)
    }
}
