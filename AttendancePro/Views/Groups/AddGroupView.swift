import SwiftUI

struct AddGroupView: View {

        @ObservedObject var controller: GroupListController
        @Environment(\.dismiss) private var dismiss

        @State private var nombre: String = ""
        @State private var materia: String = ""
        @State private var horario: String = ""
        @State private var descripcion: String = ""
        @State private var alertMessage: String = ""
        @State private var showAlert = false

        var body: some View {
                NavigationView {
                        Form {
                                Section("group.section.info") {
                                        TextField("group.field.name", text: $nombre)
                                                .autocapitalization(.words)
                                        TextField("group.field.subject", text: $materia)
                                                .autocapitalization(.words)
                                }

                                Section("group.section.details") {
                                        TextField("group.field.schedule", text: $horario)
                                        TextField("group.field.description", text: $descripcion, axis: .vertical)
                                                .lineLimit(2...5)
                                }
                        }
                        .navigationTitle("group.add.title")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                                ToolbarItem(placement: .navigationBarLeading) {
                                        Button("common.cancel") { dismiss() }
                                }
                                ToolbarItem(placement: .navigationBarTrailing) {
                                        Button("common.save", action: save)
                                                .disabled(nombre.isBlank || materia.isBlank)
                                }
                        }
                        .alert("group.add.error_title", isPresented: $showAlert) {
                                Button("common.ok", role: .cancel) { }
                        } message: {
                                Text(alertMessage)
                        }
                }
        }

        private func save() {
                let result = controller.createGrupo(
                        nombre: nombre,
                        materia: materia,
                        horario: horario.isBlank ? nil : horario,
                        descripcion: descripcion.isBlank ? nil : descripcion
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
