import SwiftUI

struct AttendanceRowView: View {

        let student: Estudiante
        let status: AttendanceStatus
        let onStatusChange: (AttendanceStatus) -> Void

        var body: some View {
                HStack(spacing: 12) {
                        avatar
                        VStack(alignment: .leading, spacing: 2) {
                                Text(student.nombreCompleto).font(.headline)
                                Text(student.codigo).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        statusPicker
                }
                .padding(.vertical, 4)
        }

        private var avatar: some View {
                Group {
                        if let img = ImageManager.shared.loadPhoto(relativePath: student.fotoPath) {
                                Image(uiImage: img).resizable().scaledToFill()
                        } else {
                                ZStack {
                                        Circle().fill(status.color.opacity(0.15))
                                        Text(student.iniciales).font(.callout).bold().foregroundColor(status.color)
                                }
                        }
                }
                .frame(width: 44, height: 44)
                .clipShape(Circle())
        }

        private var statusPicker: some View {
                HStack(spacing: 4) {
                        ForEach(AttendanceStatus.allCases) { s in
                                Button(action: { onStatusChange(s) }) {
                                        Image(systemName: s.systemImage)
                                                .font(.title3)
                                                .foregroundColor(status == s ? s.color : .secondary.opacity(0.4))
                                                .frame(width: 32, height: 32)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Text(s.localizedTitle))
                        }
                }
        }
}
