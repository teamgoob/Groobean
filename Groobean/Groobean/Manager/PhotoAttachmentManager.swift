//
//  PhotoAttachmentManager.swift
//  Groobean
//
//  Created by 문주성 on 8/7/25.
//

import UIKit

class PhotoAttachmentManager {
    static let maxCount = 5
    static let maxSizeInBytes = 2 * 1024 * 1024
    static let maxWidth: CGFloat = 1280
    static let thumbnailSize: CGFloat = 160      // 썸네일 정사각 크기
    static let initialQuality: CGFloat = 0.7
    static let minQuality: CGFloat = 0.1
    static let qualityStep: CGFloat = 0.1


    /// 첨부 이미지들을 리사이즈·압축 후 2MB 이내일 때만 유효
    /// 동시에 160×160px 썸네일도 생성하여 반환
    static func processAndValidate(
        _ attachments: [FileAttachmentManager]
    ) -> [UUID: (isValid: Bool, processedData: Data, thumbnail: UIImage?)] {
        var results = [UUID: (Bool, Data, UIImage?)]()

        // 1) 개수 초과 시 모두 invalid + 원본 데이터, 썸네일 nil
        if attachments.count > maxCount {
            for att in attachments {
                results[att.id] = (false, att.originalData, nil)
            }
            return results
        }

        // 2) 개별 이미지 처리
        for att in attachments {
            var processedData = att.originalData
            var sizeOK = att.originalData.count <= maxSizeInBytes

            // UIImage 변환 가능 시에만 리사이즈+압축 로직 수행
            if let originalImage = UIImage(data: att.originalData) {
                // 2-1) 최대 너비에 맞춰 비율 유지 리사이즈
                let resized = originalImage.resizeToFit(maxWidth: maxWidth) ?? originalImage

                // 2-2) 퀄리티 단계별 압축
                var quality = initialQuality
                while quality >= minQuality {
                    if let jpeg = resized.jpegData(compressionQuality: quality),
                       jpeg.count <= maxSizeInBytes {
                        processedData = jpeg
                        sizeOK = true
                        break
                    }
                    quality -= qualityStep
                }
                // 최저 퀄리티(minQuality)로도 2MB 초과 시, 마지막 시도
                if !sizeOK,
                   let minJpeg = resized.jpegData(compressionQuality: minQuality) {
                    processedData = minJpeg
                }
                sizeOK = (processedData.count <= maxSizeInBytes)
            }

            // 3) 썸네일 생성 (processedData 기준)
            var thumbnail: UIImage? = nil
            if let validatedImage = UIImage(data: processedData) {
                thumbnail = validatedImage
                    .resizedToFillAndCrop(
                        targetSize: CGSize(
                            width: thumbnailSize,
                            height: thumbnailSize
                        )
                    )
            }

            results[att.id] = (sizeOK, processedData, thumbnail)
        }

        return results
    }
}

// MARK: - UIImage 리사이즈 / 중앙 크롭 익스텐션
extension UIImage {
    /// 최대 너비에 맞춰 비율 유지 리사이즈
    func resizeToFit(maxWidth: CGFloat) -> UIImage? {
        let maxSide = max(size.width, size.height)
        guard maxSide > maxWidth else { return self }
        let scale = maxWidth / maxSide
        let newSize = CGSize(width: size.width * scale,
                             height: size.height * scale)
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        draw(in: CGRect(origin: .zero, size: newSize))
        let resized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resized
    }

    /// Aspect Fill 방식으로 targetSize를 가득 채운 후,
    /// 중앙에서 targetSize 크기로 크롭하여 반환
    func resizedToFillAndCrop(targetSize: CGSize) -> UIImage? {
        // 1) Aspect Fill 비율 계산
        let scaleW = targetSize.width  / size.width
        let scaleH = targetSize.height / size.height
        let scale = max(scaleW, scaleH)
        let fillSize = CGSize(width: size.width * scale,
                              height: size.height * scale)

        // 2) 비율 유지 리사이즈
        UIGraphicsBeginImageContextWithOptions(fillSize, false, 1.0)
        draw(in: CGRect(origin: .zero, size: fillSize))
        guard let filled = UIGraphicsGetImageFromCurrentImageContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        UIGraphicsEndImageContext()

        // 3) 중앙 크롭
        let x = (fillSize.width  - targetSize.width)  / 2
        let y = (fillSize.height - targetSize.height) / 2
        let cropRect = CGRect(origin: CGPoint(x: x, y: y),
                              size: targetSize)

        guard let cgImage = filled.cgImage?.cropping(to: cropRect) else {
            return filled
        }
        return UIImage(cgImage: cgImage)
    }
}
