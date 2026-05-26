import SwiftUI

struct GroupListView: View {

        @StateObject private var controller = GroupListController()
        @State private var showAddGroup = false

        var body: some View {
                NavigationView {
                        Group {
                                if controller.grupos.isEmpty {
                                        emptyState
                                } else {
                                        groupsList
                                }
                        }
                        .searchable(text: $controller.searchText, prompt: Text("groups.search_placeholder"))
                        .navigationTitle("groups.title")
                        .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                        Button(action: { showAddGroup = true }) {
                                                Image(systemName: "plus.circle.fill")
                                        }
                                }
                        }
                        .onAppear { controller.reload() }
                        .sheet(isPresented: $showAddGroup, onDismiss: { controller.reload() }) {
                                AddGroupView(controller: controller)
                        }
                }
                .navigationViewStyle(.stack)
        }

        private var groupsList: some View {
                List {
                        ForEach(controller.filteredGrupos, id: \.id) { grupo in
                                NavigationLink(destination: GroupDetailView(grupo: grupo)) {
                                        row(grupo)
                                }
                        }
                        .onDelete(perform: deleteGrupos)
                }
                .listStyle(.insetGrouped)
        }

        private var emptyState: some View {
                VStack(spacing: 16) {
                        Image(systemName: "person.3").font(.system(size: 60)).foregroundColor(.secondary)
                        Text("groups.empty.title").font(.headline)
                        Text("groups.empty.subtitle").foregroundColor(.secondary).multilineTextAlignment(.center).padding(.horizontal)
                        Button(action: { showAddGroup = true }) {
                                Label("groups.empty.cta", systemImage: "plus")
                                        .padding(.horizontal, 20).padding(.vertical, 10)
                                        .background(Color.accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                        }
                }
                .padding()
        }

        private func row(_ grupo: Grupo) -> some View {
                VStack(alignment: .leading, spacing: 4) {
                        Text(grupo.nombre).font(.headline)
                        Text(grupo.materia).font(.subheadline).foregroundColor(.secondary)
                        HStack(spacing: 10) {
                                Label("\(grupo.estudiantesActivos.count)", systemImage: "person.fill")
                                        .font(.caption).foregroundColor(.secondary)
                                if let horario = grupo.horario, !horario.isEmpty {
                                        Label(horario, systemImage: "clock")
                                                .font(.caption).foregroundColor(.secondary)
                                }
                        }
                }
                .padding(.vertical, 4)
        }

        private func deleteGrupos(at offsets: IndexSet) {
                let list = controller.filteredGrupos
                for index in offsets where index < list.count {
                        _ = controller.deleteGrupo(list[index])
                }
        }
}
