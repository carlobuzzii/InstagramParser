import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - Document Picker for folders
struct DocumentPicker: UIViewControllerRepresentable {
    var completion: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker: UIDocumentPickerViewController

        // Use folder picker
        if #available(iOS 14.0, *) {
            picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false)
        } else {
            // fallback
            picker = UIDocumentPickerViewController(documentTypes: ["public.folder"], in: .open)
        }

        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        picker.shouldShowFileExtensions = true
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(completion: completion)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var completion: (URL) -> Void

        init(completion: @escaping (URL) -> Void) {
            self.completion = completion
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let folderURL = urls.first else { return } // get first URL
            // Access security-scoped resource
            if folderURL.startAccessingSecurityScopedResource() {
                completion(folderURL) // pass single URL
                folderURL.stopAccessingSecurityScopedResource()
            }
        }
    }
}
