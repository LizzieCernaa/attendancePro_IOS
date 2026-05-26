import SwiftUI

struct StudentListView: View {

        let grupo: Grupo
        @StateObject private var controller = StudentListController()
        @State private var showAdd = false

        var body: some View {
                Group {
                        if controller.students.isEmpty {
                                empty
                        } else {
                                List {
                                        ForEach(controller.filteredStudents, id: \.id) { est in
                                                row(est)
                                        }
                                        .onDelete(perform: deleteStudents)
                                }
                                .listStyle(.insetGrouped)
                        }
                }
                .searchable(text: $controller.searchText, prompt: Text("students.search_placeholder"))
                .navigationTitle("students.title")
                .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                                Button(action: { showAdd = true }) {
                                        Image(systemName: "person.crop.circle.badge.plus")
                                }
                        }
                }
                .onAppear { controller.bind(to: grupo) }
                .sheet(isPresented: $showAdd, onDismiss: { controller.reload() }) {
                        AddStudentView(controller: controller)
                }
        }

        private var empty: some View {
                VStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.system(size: 60)).foregroundColor(.secondary)
                        Text("students.empty.title").font(.headline)
                        Text("students.empty.subtitle").foregroundColor(.secondary).multilineTextAlignment(.center).padding(.horizontal)
                        Button(action: { showAdd = true }) {
                                Label("students.empty.cta", systemImage: "plus")
                                        .padding(.horizontal, 20).padding(.vertical, 10)
                                        .background(Color.accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                        }
                }
                .padding()
        }

        private func row(_ est: Estudiante) -> some View {
                HStack(spacing: 12) {
                        avatar(for: est)
                        VStack(alignment: .leading, spacing: 2) {
                                Text(est.nombreCompleto).font(.headline)
                                Text(est.codigo).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        if !est.activo {
                                Text("students.inactive")
                                        .font(.caption)
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(Color.secondary.opacity(0.2))
                                        .clipShape(Capsule())
                        }
                }
        }

        private func avatar(for est: Estudiante) -> some View {
                Group {
                        if let img = ImageManager.shared.loadPhoto(relativePath: est.fotoPath) {
                                Image(uiImage: img).resizable().scaledToFill()
                        } else {
                                ZStack {
                                        Circle().fill(Color.accentColor.opacity(0.2))
                                        Text(est.iniciales).font(.callout).bold().foregroundColor(.accentColor)
                                }
                        }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
        }

        private func deleteStudents(at offsets: IndexSet) {
                let list = controller.filteredStudents
                for index in offsets where index < list.count {
                        _ = controller.delete(list[index])
                }
        }
}
