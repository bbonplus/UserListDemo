//
//  UserPhoto.swift
//  UserListDemo
//
//  Created by bo on 2025/9/18.
//
import SwiftUI
import PhotosUI

struct PhotoUploadCenterButton: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isShowingImagePicker = false
    @State private var isShowingActionSheet = false
    @State private var isUploading = false
    @State private var uploadProgress: Double = 0.0
    
    // 回调函数
    var onPhotoSelected: ((UIImage) -> Void)?
    var onUploadComplete: ((String?) -> Void)? // 返回上传后的URL或错误信息
    
    var body: some View {
        ZStack {
            // 主按钮
            Button(action: {
                isShowingActionSheet = true
            }) {
                ZStack {
                    // 背景圆形
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.purple]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    // 上传进度环
                    if isUploading {
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 4)
                            .frame(width: 70, height: 70)
                        
                        Circle()
                            .trim(from: 0, to: uploadProgress)
                            .stroke(Color.white, lineWidth: 4)
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut, value: uploadProgress)
                    }
                    
                    // 图标或图片预览
                    if let image = selectedImage {
                        // 显示选中的图片预览
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    } else {
                        // 默认上传图标
                        VStack(spacing: 4) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                            
                            if !isUploading {
                                Text("上传")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    
                    // 加载指示器
                    if isUploading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                }
            }
            .scaleEffect(isUploading ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isUploading)
        }
        // 选择照片的ActionSheet
        .actionSheet(isPresented: $isShowingActionSheet) {
            ActionSheet(
                title: Text("选择照片"),
                message: Text("请选择照片来源"),
                buttons: [
                    .default(Text("照片库")) {
                        isShowingImagePicker = true
                    },
                    .default(Text("相机")) {
                        // 这里可以添加相机功能
                        openCamera()
                    },
                    .cancel(Text("取消"))
                ]
            )
        }
        // PhotosPicker (iOS 16+)
        .photosPicker(
            isPresented: $isShowingImagePicker,
            selection: $selectedItem,
            matching: .images,
            photoLibrary: .shared()
        )
        // 处理选中的照片
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
                    onPhotoSelected?(image)
                    uploadPhoto(image)
                }
            }
        }
    }
    
    // 打开相机功能
    private func openCamera() {
        // 这里需要实现相机功能，可以使用UIImagePickerController
        print("打开相机功能")
    }
    
    // 模拟上传照片
    private func uploadPhoto(_ image: UIImage) {
        isUploading = true
        uploadProgress = 0.0
        
        // 模拟上传进度
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            uploadProgress += 0.1
            
            if uploadProgress >= 1.0 {
                timer.invalidate()
                
                // 模拟上传完成后的延迟
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isUploading = false
                    uploadProgress = 0.0
                    
                    // 这里应该是真实的上传逻辑
                    let uploadedImageURL = uploadImageToServer(image)
                    onUploadComplete?(uploadedImageURL)
                }
            }
        }
    }
    
    // 真实的上传逻辑（需要根据你的后端API来实现）
    private func uploadImageToServer(_ image: UIImage) -> String? {
        // TODO: 实现真实的上传逻辑
        // 1. 压缩图片
        // 2. 转换为合适的格式
        // 3. 上传到服务器
        // 4. 返回服务器返回的URL
        
        return "https://example.com/uploaded-image.jpg" // 模拟返回的URL
    }
}

// MARK: - 使用示例
struct PhotoUploadDemo: View {
    @State private var uploadedImageURL: String?
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 30) {
            Text("照片上传示例")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Spacer()
            
            // 中心上传按钮
            PhotoUploadCenterButton(
                onPhotoSelected: { image in
                    print("选中了照片: \(image)")
                },
                onUploadComplete: { url in
                    if let url = url {
                        uploadedImageURL = url
                        alertMessage = "照片上传成功！"
                    } else {
                        alertMessage = "照片上传失败，请重试"
                    }
                    showAlert = true
                }
            )
            
            Spacer()
            
            // 显示上传结果
            if let url = uploadedImageURL {
                VStack {
                    Text("上传成功!")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    Text(url)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding()
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("上传结果"),
                message: Text(alertMessage),
                dismissButton: .default(Text("确定"))
            )
        }
    }
}

// MARK: - 相机功能的ImagePicker (适用于需要相机功能的情况)
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode
    let sourceType: UIImagePickerController.SourceType
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = sourceType
        imagePicker.delegate = context.coordinator
        return imagePicker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
#Preview{
    PhotoUploadCenterButton()
}
