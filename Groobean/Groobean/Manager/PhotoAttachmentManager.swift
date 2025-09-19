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
    static let thumbnailSize: CGFloat = 160      // 썸네일 정사각 크기
    
    // 최적화된 압축 설정
    static let initialQuality: CGFloat = 0.8     // 80%로 상향 조정
    static let minQuality: CGFloat = 0.25        // 25%로 상향 조정 (화질 보호)
    static let qualitySteps: [CGFloat] = [0.8, 0.6, 0.4, 0.25]  // 4단계로 최적화
    
    // 스마트 리사이즈를 위한 동적 최대 너비 계산
    static var optimalMaxWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width * UIScreen.main.scale
        return min(screenWidth, 1080)  // 최대 1080px로 제한 (비용 절감)
    }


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
                // 2-1) 스마트 리사이즈 - 디바이스에 최적화된 크기
                let resized = originalImage.resizeToFit(maxWidth: optimalMaxWidth) ?? originalImage

                // 2-2) 효율적인 품질 최적화 (이진 탐색 방식)
                if let optimalData = findOptimalQuality(for: resized, maxSize: maxSizeInBytes) {
                    processedData = optimalData
                    sizeOK = true
                } else {
                    // 이진 탐색 실패 시 단계별 압축으로 폴백
                    for quality in qualitySteps {
                        if let jpeg = resized.jpegData(compressionQuality: quality),
                           jpeg.count <= maxSizeInBytes {
                            processedData = jpeg
                            sizeOK = true
                            break
                        }
                    }
                }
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
    
    /// 이진 탐색 방식으로 최적 JPEG 품질을 찾아 데이터 반환
    /// 처리 시간을 단축하고 최적의 품질/크기 균형점을 효율적으로 탐색
    private static func findOptimalQuality(for image: UIImage, maxSize: Int) -> Data? {
        var low: CGFloat = minQuality
        var high: CGFloat = initialQuality
        var bestData: Data? = nil
        
        // 이진 탐색으로 최적 품질 찾기 (최대 6-7번의 시도로 최적값 도출)
        while high - low > 0.05 {
            let mid = (low + high) / 2
            
            if let data = image.jpegData(compressionQuality: mid) {
                if data.count <= maxSize {
                    // 크기 조건을 만족하면 더 높은 품질 시도
                    bestData = data
                    low = mid
                } else {
                    // 크기 초과시 품질 낮춤
                    high = mid
                }
            } else {
                // JPEG 변환 실패시 품질 낮춤
                high = mid
            }
        }
        
        return bestData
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
