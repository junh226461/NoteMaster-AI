

import SwiftUI
import UIKit

struct CameraPicker: UIViewControllerRepresentable {

    // 촬영한 사진을 전달하는 함수
    var onImagePicked: (UIImage) -> Void

    // 카메라 화면 닫기
    @Environment(\.dismiss) private var dismiss

    // MARK: - 카메라 화면 생성

    func makeUIViewController(
        context: Context
    ) -> UIImagePickerController {

        let picker = UIImagePickerController()

        // 카메라 사용
        picker.sourceType = .camera

        // 후면 카메라 사용
        picker.cameraDevice = .rear

        // 사진 촬영 모드
        picker.cameraCaptureMode = .photo

        // 촬영 후 편집 기능 비활성화
        picker.allowsEditing = false

        // 촬영 결과를 전달받기 위한 설정
        picker.delegate = context.coordinator

        return picker
    }

    // MARK: - 화면 업데이트

    func updateUIViewController(
        _ uiViewController: UIImagePickerController,
        context: Context
    ) {

    }

    // MARK: - Coordinator 생성

    func makeCoordinator() -> Coordinator {

        Coordinator(self)
    }

    // MARK: - 카메라 촬영 결과 처리

    class Coordinator: NSObject,
                       UIImagePickerControllerDelegate,
                       UINavigationControllerDelegate {

        let parent: CameraPicker

        init(_ parent: CameraPicker) {

            self.parent = parent
        }

        // 사진 촬영 완료

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info:
                [UIImagePickerController.InfoKey: Any]
        ) {

            if let image = info[.originalImage] as? UIImage {

                parent.onImagePicked(image)
            }

            parent.dismiss()
        }

        // 카메라 촬영 취소

        func imagePickerControllerDidCancel(
            _ picker: UIImagePickerController
        ) {

            parent.dismiss()
        }
    }
}
