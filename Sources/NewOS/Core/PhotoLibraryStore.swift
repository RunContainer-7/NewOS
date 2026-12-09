import Foundation
import Photos
import UIKit
import Combine

/// Real photo library access through PhotoKit.
final class PhotoLibraryStore: ObservableObject {
    @Published var status: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    @Published var assets: [PHAsset] = []

    private let manager = PHCachingImageManager()

    var isAuthorized: Bool {
        status == .authorized || status == .limited
    }

    var isDenied: Bool {
        status == .denied || status == .restricted
    }

    func requestIfNeeded() {
        switch status {
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] newStatus in
                DispatchQueue.main.async {
                    self?.status = newStatus
                    if newStatus == .authorized || newStatus == .limited {
                        self?.load()
                    }
                }
            }
        case .authorized, .limited:
            load()
        default:
            break
        }
    }

    func load() {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: options)
        var items: [PHAsset] = []
        items.reserveCapacity(min(result.count, 500))
        result.enumerateObjects { asset, _, stop in
            items.append(asset)
            if items.count >= 500 { stop.pointee = true }
        }
        assets = items
    }

    func image(for asset: PHAsset,
               target: CGSize,
               completion: @escaping (UIImage?) -> Void) {
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        manager.requestImage(for: asset,
                             targetSize: target,
                             contentMode: .aspectFill,
                             options: options) { image, _ in
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }

    /// Toggles the real favorite flag on a photo.
    func toggleFavorite(_ asset: PHAsset, completion: @escaping (Bool) -> Void) {
        let newValue = !asset.isFavorite
        PHPhotoLibrary.shared().performChanges {
            let request = PHAssetChangeRequest(for: asset)
            request.isFavorite = newValue
        } completionHandler: { success, _ in
            DispatchQueue.main.async {
                completion(success ? newValue : asset.isFavorite)
            }
        }
    }

    static func save(_ image: UIImage, completion: (() -> Void)? = nil) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { _, _ in
                DispatchQueue.main.async {
                    completion?()
                }
            }
        }
    }
}
