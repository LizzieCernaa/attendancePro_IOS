import SwiftUI

struct GroupDetailView: View {

        let grupo: Grupo

        var body: some View {
                List {
                        Section("group.section.info") {
                                LabeledContent("group.field.name", value: grupo.nombre)
                                LabeledContent("group.field.subject", value: grupo.materia)
                                if let horario = grupo.horario, !horario.isEmpty {
                                        LabeledContent("group.field.schedule", value: horario)
                                }
                                if let desc = grupo.descripcion, !desc.isEmpty {
                                        VStack(alignment: .leading, spacing: 4) {
                                                Text("group.field.description").font(.caption).foregroundColor(.secondary)
                                                Text(desc)
                                        }
                                }
                        }

                        Section("group.section.actions") {
                                NavigationLink(destination: AttendanceView(grupo: grupo)) {
                                        Label("group.action.take_attendance", systemImage: "checkmark.circle.fill")
                                }
                                NavigationLink(destination: StudentListView(grupo: grupo)) {
                                        Label("group.action.manage_students", systemImage: "person.crop.circle.badge.plus")
                                }
                        }

                        Section("group.section.stats") {
                                LabeledContent("group.stats.students", value: "\(grupo.estudiantesActivos.count)")
                                LabeledContent("group.stats.records", value: "\(grupo.registrosArray.count)")
                                LabeledContent("group.stats.created", value: grupo.fechaCreacion.formattedMedium())
                        }
                }
                .navigationTitle(grupo.nombre)
        }
}
