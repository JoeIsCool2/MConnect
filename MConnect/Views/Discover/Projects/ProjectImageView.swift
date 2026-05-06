//
//  ProjectImageView.swift
//  MConnect
//

import SwiftUI
import UIKit

private enum ProjectPhotoAsset {
    static let fallbackProjectPhoto = "fallback_project_photo"
}

/// Renders embedded Firestore base64 JPEG first, then remote http(s) URLs; legacy `file://` falls through to failure.
struct ProjectImageView<Failure: View>: View {
    let imageData: String?
    let imageURL: String?
    var contentMode: ContentMode = .fit
    @ViewBuilder var failure: () -> Failure

    var body: some View {
        if let imageData,
           !imageData.isEmpty,
           let data = Data(base64Encoded: imageData),
           let ui = UIImage(data: data) {
            Image(uiImage: ui)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else if let imageURL,
                  let url = URL(string: imageURL),
                  url.scheme == "https" || url.scheme == "http" {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().aspectRatio(contentMode: contentMode)
                case .failure:
                    fallbackOrFailure()
                default:
                    ProgressView()
                }
            }
        } else {
            fallbackOrFailure()
        }
    }

    @ViewBuilder
    private func fallbackOrFailure() -> some View {
        if let ui = UIImage(named: ProjectPhotoAsset.fallbackProjectPhoto) {
            Image(uiImage: ui)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else {
            failure()
        }
    }
}
