//
//  ImageManager.swift
//  Groobean
//
//  Created by 박선린 on 8/7/25.
//

import SwiftUI
import PhotosUI
import FirebaseStorage

struct ImageSelection {
    let image: Image
    let uiImage: UIImage
}

enum ImagePath {
    case post
    case profile
    
    var pathString: String {
        switch self {
        case .post:
            return "posts"
        case .profile:
            return "profile"
        }
    }
    
}

class ImageManager {
    
    // 사용자가 이미지 선택 시, 데이터를 변환하는 함수
    static func convertImage(item: PhotosPickerItem? ) async -> ImageSelection? {
        guard let item = item else { return nil } // 선택된 이미지가 없으면 종료
        
        // 이미지 데이터를 Data 타입으로 비동기 변환
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        
        // Data → UIImage (UIKit 이미지 객체로 변환), 나중에 Firebase Storage에 업로드할 용도로 UIImage 저장
        guard let uiImage = UIImage(data: data) else { return nil }
        
        // SwiftUI 이미지로 다시 변환하여 표시용 이미지 저장
        let image = Image(uiImage: uiImage)
        
        let imageSelection = ImageSelection(image: image, uiImage: uiImage)
        
        return imageSelection
        
    }
    
    static func uploadImage(uiImage: UIImage, path: ImagePath) async -> String? {
        // uiImage Jpeg로 변환
        guard let imageData = uiImage.jpegData(compressionQuality: 0.5) else { return nil }
        
        // 파일 이름
        let fileName = UUID().uuidString
        print("fileName: \(fileName)")
        
        // Firebase Storage에서 저장할 경로 지정 (/images/UUID)
        let reference = Storage.storage().reference(withPath: "/\(path.pathString)/\(fileName)")
        
        do {
            // 이미지 데이터를 비동기로 업로드 (업로드 완료될 때까지 대기)
            let metaData = try await reference.putDataAsync(imageData)
            print("metaData:", metaData)
            
            // 업로드가 성공하면 해당 파일의 다운로드 URL 가져오기
            let url = try await reference.downloadURL()
            
            // MARK: TestCode - 사진 주소
            print(url.absoluteString)
            // URL을 문자열로 반환
            return url.absoluteString
        } catch {
            print("Debug: Failed to upload image with error: \(error.localizedDescription)")
            return nil
        }
    }
    
    // PhotoAttachmentManager에서 압축된 데이터를 직접 업로드하는 메서드
    static func uploadCompressedImageData(_ imageData: Data, path: ImagePath) async -> String? {
        // 파일 이름
        let fileName = UUID().uuidString
        print("fileName: \(fileName)")
        
        // Firebase Storage에서 저장할 경로 지정
        let reference = Storage.storage().reference(withPath: "/\(path.pathString)/\(fileName)")
        
        do {
            // 이미지 데이터를 비동기로 업로드
            let metaData = try await reference.putDataAsync(imageData)
            print("metaData:", metaData)
            
            // 업로드가 성공하면 해당 파일의 다운로드 URL 가져오기
            let url = try await reference.downloadURL()
            
            // URL을 문자열로 반환
            return url.absoluteString
        } catch {
            print("Debug: Failed to upload compressed image with error: \(error.localizedDescription)")
            return nil
        }
    }
}
