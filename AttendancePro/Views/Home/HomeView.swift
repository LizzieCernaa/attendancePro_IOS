import SwiftUI

struct HomeView: View {

        @StateObject private var controller = GroupListController()
        @State private var selectedGroup: Grupo?
        @State private var navigateToAttendance = false

        var body: some View {
                NavigationView {
                        ScrollView {
                                VStack(alignment: .leading, spacing: 20) {
                                        welcomeHeader

                                        if controller.grupos.isEmpty {
                                                emptyState
                                        } else {
                                                quickActionsSection
                                                recentGroupsSection
                                        }
                                }
                                .padding()
                        }
                        .navigationTitle("home.title")
                        .onAppear { controller.reload() }
                        .background(
                                NavigationLink(
                                        destination: selectedGroup.map { AttendanceView(grupo: $0) },
                                        isActive: $navigateToAttendance,
                                        label: { EmptyView() }
                                )
                                .hidden()
                        )
                }
                .navigationViewStyle(.stack)
        }

        private var welcomeHeader: some View {
                VStack(alignment: .leading, spacing: 4) {
                        Text("home.welcome")
                                .font(.title2).bold()
                        Text(Date().formattedLong())
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                }
        }

        private var quickActionsSection: some View {
                VStack(alignment: .leading, spacing: 12) {
                        Text("home.quick_actions")
                                .font(.headline)
                        HStack(spacing: 12) {
                                quickActionCard(title: "home.action.take_attendance", icon: "checkmark.circle.fill", color: .green) {
                                        if let first = controller.grupos.first {
                                                selectedGroup = first
                                                navigateToAttendance = true
                                        }
                                }
                                NavigationLink(destination: ReportsView()) {
                                        quickActionCardContent(title: "home.action.view_reports", icon: "doc.text.fill", color: .blue)
                                }
                                .buttonStyle(.plain)
                        }
                }
        }

        private var recentGroupsSection: some View {
                VStack(alignment: .leading, spacing: 12) {
                        Text("home.recent_groups")
                                .font(.headline)
                        ForEach(controller.grupos.prefix(5), id: \.id) { grupo in
                                NavigationLink(destination: AttendanceView(grupo: grupo)) {
                                        groupRow(grupo)
                                }
                                .buttonStyle(.plain)
                        }
                }
        }

        private var emptyState: some View {
                VStack(spacing: 16) {
                        Image(systemName: "person.3.sequence.fill")
                                .resizable().scaledToFit().frame(width: 120, height: 120)
                                .foregroundColor(.secondary.opacity(0.4))
                        Text("home.empty.title").font(.headline)
                        Text("home.empty.subtitle")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        NavigationLink(destination: GroupListView()) {
                                Text("home.empty.cta")
                                        .padding(.horizontal, 24).padding(.vertical, 12)
                                        .background(Color.accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                        }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
        }

        private func quickActionCard(title: LocalizedStringKey, icon: String, color: Color, action: @escaping () -> Void) -> some View {
                Button(action: action) {
                        quickActionCardContent(title: title, icon: icon, color: color)
                }
                .buttonStyle(.plain)
        }

        private func quickActionCardContent(title: LocalizedStringKey, icon: String, color: Color) -> some View {
                VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: icon)
                                .font(.title)
                                .foregroundColor(color)
                        Text(title)
                                .font(.subheadline).bold()
                                .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
        }

        private func groupRow(_ grupo: Grupo) -> some View {
                HStack {
                        VStack(alignment: .leading) {
                                Text(grupo.nombre).font(.headline)
                                Text(grupo.materia).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("\(grupo.estudiantesActivos.count)")
                                .font(.callout).bold()
                                .padding(.horizontal, 10).padding(.vertical, 4)
                                .background(Color.accentColor.opacity(0.15))
                                .clipShape(Capsule())
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
        }
}
