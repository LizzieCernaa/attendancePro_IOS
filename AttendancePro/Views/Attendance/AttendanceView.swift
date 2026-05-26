import SwiftUI

struct AttendanceView: View {

        let grupo: Grupo
        @StateObject private var controller = AttendanceController()
        @State private var selectedDate = Date()
        @State private var showAlert = false
        @State private var alertMessage = ""
        @State private var overwriteRequested = false
        @State private var saveSucceeded = false

        var body: some View {
                VStack(spacing: 0) {
                        header
                        Divider()
                        bulkActionsBar
                        Divider()
                        if controller.students.isEmpty {
                                emptyStudents
                        } else {
                                List {
                                        ForEach(controller.students, id: \.id) { est in
                                                AttendanceRowView(
                                                        student: est,
                                                        status: controller.attendanceRecords[est.id] ?? .ausente,
                                                        onStatusChange: { controller.updateStatus(for: est.id, to: $0) }
                                                )
                                        }
                                }
                                .listStyle(.plain)
                        }
                        saveButton
                }
                .navigationTitle("attendance.title")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { controller.load(group: grupo) }
                .alert("attendance.alert_title", isPresented: $showAlert) {
                        if overwriteRequested {
                                Button("attendance.overwrite", role: .destructive, action: { performSave(overwrite: true) })
                                Button("common.cancel", role: .cancel) { overwriteRequested = false }
                        } else {
                                Button("common.ok", role: .cancel) {
                                        if saveSucceeded {
                                                saveSucceeded = false
                                        }
                                }
                        }
                } message: {
                        Text(alertMessage)
                }
        }

        private var header: some View {
                VStack(alignment: .leading, spacing: 8) {
                        Text(grupo.nombre).font(.title3).bold()
                        Text(grupo.materia).font(.subheadline).foregroundColor(.secondary)
                        DatePicker("attendance.date", selection: $selectedDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                }
                .padding()
        }

        private var bulkActionsBar: some View {
                HStack {
                        Button(action: controller.markAllPresent) {
                                Label("attendance.all_present", systemImage: "checkmark.circle.fill")
                                        .font(.caption)
                        }
                        .buttonStyle(.bordered)
                        .tint(.green)

                        Spacer()

                        Button(action: controller.markAllAbsent) {
                                Label("attendance.all_absent", systemImage: "xmark.circle.fill")
                                        .font(.caption)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
        }

        private var emptyStudents: some View {
                VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.system(size: 50)).foregroundColor(.secondary)
                        Text("attendance.empty.no_students").font(.headline)
                        NavigationLink(destination: StudentListView(grupo: grupo)) {
                                Text("attendance.empty.add_students")
                                        .padding(.horizontal, 20).padding(.vertical, 10)
                                        .background(Color.accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                        }
                        Spacer()
                }
                .frame(maxWidth: .infinity)
        }

        private var saveButton: some View {
                Button(action: { performSave(overwrite: false) }) {
                        Text("attendance.save")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(controller.students.isEmpty ? Color.gray : Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                }
                .disabled(controller.students.isEmpty)
                .padding()
        }

        private func performSave(overwrite: Bool) {
                let result = controller.saveAttendance(for: grupo, on: selectedDate, overwrite: overwrite)
                switch result {
                case .success(let count):
                        alertMessage = String(format: NSLocalizedString("attendance.success", value: "%d registros guardados", comment: ""), count)
                        overwriteRequested = false
                        saveSucceeded = true
                case .failure(let err):
                        if case .duplicateAttendance = err {
                                overwriteRequested = true
                                alertMessage = NSLocalizedString("attendance.duplicate", value: "Ya existe asistencia para esta fecha. ¿Deseas sobrescribirla?", comment: "")
                        } else {
                                overwriteRequested = false
                                alertMessage = err.localizedDescription
                        }
                }
                showAlert = true
        }
}
