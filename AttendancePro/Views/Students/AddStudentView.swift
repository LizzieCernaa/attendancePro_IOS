import SwiftUI
import UIKit

struct AddStudentView: View {

        @ObservedObject var controller: StudentListController
        @Environment(\.dismiss) private var dismiss

        @State private var nombre: String = ""
        @State private var apellido: String = ""
        @State private var codigo: String = ""
        @State private var email: String = ""
        @State private var photo: UIImage?
        @State private var showPhotoPicker = false
        @State private var pickerSource: UIImagePickerController.SourceType = .photoLibrary
        @State private var showSourceSheet = false
        @State private var alertMessage: String = ""
        @State private var showAlert = false

        var body: some View {
                NavigationView {
                        Form {
                                Section("student.section.photo") {
                                        HStack {
                                                Spacer()
                                                Button(action: { showSourceSheet = true }) {
                                                        photoView
                                                }
                                                .buttonStyle(.plain)
                                                Spacer()
                                        }
                                }

                                Section("student.section.info") {
                                        TextField("student.field.name", text: $nombre)
                                                .textInputAutocapitalization(.words)
                                        TextField("student.field.lastname", text: $apellido)
                                                .textInputAutocapitalization(.words)
                                        TextField("student.field.code", text: $codigo)
                                                .textInputAutocapitalization(.characters)
                                        TextField("student.field.email", text: $email)
                                                .keyboardType(.emailAddress)
                                                .textInputAutocapitalization(.never)
                                                .autocorrectionDisabled()
                                }
                        }
                        .navigationTitle("student.add.title")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                                ToolbarItem(placement: .navigationBarLeading) {
                                        Button("common.cancel") { dismiss() }
                                }
                                ToolbarItem(placement: .navigationBarTrailing) {
                                        Button("common.save", action: save)
                                                .disabled(nombre.isBlank || apellido.isBlank || codigo.isBlank)
                                }
                        }
                        .confirmationDialog(
                                Text("student.photo.choose_source"),
                                isPresented: $showSourceSheet,
                                titleVisibility: .visible
                        ) {
                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                        Button("student.photo.camera") {
                                                pickerSource = .camera
                                                showPhotoPicker = true
                                        }
                                }
                                Button("student.photo.library") {
                                        pickerSource = .photoLibrary
                                        showPhotoPicker = true
                                }
                                Button("common.cancel", role: .cancel) { }
                        }
                        .sheet(isPresented: $showPhotoPicker) {
                                ImagePicker(image: $photo, sourceType: pickerSource)
                        }
                        .alert("student.add.error_title", isPresented: $showAlert) {
                                Button("common.ok", role: .cancel) { }
                        } message: {
                                Text(alertMessage)
                        }
                }
        }

        private var photoView: some View {
                Group {
                        if let photo = photo {
                                Image(uiImage: photo).resizable().scaledToFill()
                        } else {
                                ZStack {
                                        Circle().fill(Color.accentColor.opacity(0.15))
                                        Image(systemName: "camera.fill").foregroundColor(.accentColor)
                                }
                        }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
        }

        private func save() {
                let result = controller.createStudent(
                        nombre: nombre,
                        apellido: apellido,
                        codigo: codigo,
                        email: email.isBlank ? nil : email,
                        photo: photo
                )
                switch result {
                case .success:
                        dismiss()
                case .failure(let err):
                        alertMessage = err.localizedDescription
                        showAlert = true
                }
        }
}

struct ImagePicker: UIViewControllerRepresentable {
        @Binding var image: UIImage?
        let sourceType: UIImagePickerController.SourceType

        func makeUIViewController(context: Context) -> UIImagePickerController {
                let picker = UIImagePickerController()
                picker.sourceType = sourceType
                picker.delegate = context.coordinator
                picker.allowsEditing = true
                return picker
        }

        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) { }

        func makeCoordinator() -> Coordinator { Coordinator(self) }

        final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
                let parent: ImagePicker

                init(_ parent: ImagePicker) { self.parent = parent }

                func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
                        if let edited = info[.editedImage] as? UIImage {
                                parent.image = edited
                        } else if let original = info[.originalImage] as? UIImage {
                                parent.image = original
                        }
                        picker.dismiss(animated: true)
                }

                func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
                        picker.dismiss(animated: true)
                }
        }
}
