import SwiftUI
import UIKit

struct ReportsView: View {

        @StateObject private var controller = ReportsController()
        @StateObject private var groupsController = GroupListController()
        @State private var selectedGroup: Grupo?
        @State private var startDate: Date = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        @State private var endDate: Date = Date()
        @State private var alertMessage: String = ""
        @State private var showAlert = false
        @State private var shareURL: URL?

        var body: some View {
                NavigationView {
                        Form {
                                Section("reports.section.group") {
                                        if groupsController.grupos.isEmpty {
                                                Text("reports.no_groups").foregroundColor(.secondary)
                                        } else {
                                                Picker("reports.field.group", selection: $selectedGroup) {
                                                        Text("reports.field.group_placeholder").tag(Grupo?.none)
                                                        ForEach(groupsController.grupos, id: \.id) { grupo in
                                                                Text(grupo.nombre).tag(Grupo?.some(grupo))
                                                        }
                                                }
                                        }
                                }

                                Section("reports.section.range") {
                                        DatePicker("reports.field.from", selection: $startDate, displayedComponents: .date)
                                        DatePicker("reports.field.to", selection: $endDate, displayedComponents: .date)
                                }

                                if let stats = controller.currentStats, stats.total > 0 {
                                        Section("reports.section.stats") {
                                                statRow("status.presente", value: stats.presente, pct: stats.presentePct, color: .green)
                                                statRow("status.ausente", value: stats.ausente, pct: stats.ausentePct, color: .red)
                                                statRow("status.tardanza", value: stats.tardanza, pct: stats.tardanzaPct, color: .orange)
                                                statRow("status.justificado", value: stats.justificado, pct: stats.justificadoPct, color: .blue)
                                        }
                                }

                                Section {
                                        Button(action: generatePDF) {
                                                if controller.isGenerating {
                                                        ProgressView()
                                                } else {
                                                        Label("reports.generate_pdf", systemImage: "doc.text.fill")
                                                }
                                        }
                                        .disabled(selectedGroup == nil)
                                }
                        }
                        .navigationTitle("reports.title")
                        .onAppear { groupsController.reload() }
                        .onChange(of: selectedGroup) { _ in refreshStats() }
                        .onChange(of: startDate) { _ in refreshStats() }
                        .onChange(of: endDate) { _ in refreshStats() }
                        .alert("reports.alert_title", isPresented: $showAlert) {
                                Button("common.ok", role: .cancel) { }
                        } message: {
                                Text(alertMessage)
                        }
                        .sheet(item: Binding(
                                get: { shareURL.map { ShareItem(url: $0) } },
                                set: { shareURL = $0?.url }
                        )) { item in
                                ShareSheet(items: [item.url])
                        }
                }
                .navigationViewStyle(.stack)
        }

        private func statRow(_ titleKey: LocalizedStringKey, value: Int, pct: Double, color: Color) -> some View {
                HStack {
                        Circle().fill(color).frame(width: 10, height: 10)
                        Text(titleKey)
                        Spacer()
                        Text(String(format: "%d (%.1f%%)", value, pct))
                                .foregroundColor(.secondary)
                }
        }

        private func refreshStats() {
                guard let g = selectedGroup else { return }
                controller.computeStats(for: g, from: startDate, to: endDate)
        }

        private func generatePDF() {
                guard let g = selectedGroup else { return }
                let result = controller.generatePDF(for: g, from: startDate, to: endDate)
                switch result {
                case .success(let url):
                        shareURL = url
                case .failure(let err):
                        alertMessage = err.localizedDescription
                        showAlert = true
                }
        }
}

private struct ShareItem: Identifiable {
        let id = UUID()
        let url: URL
}

struct ShareSheet: UIViewControllerRepresentable {
        let items: [Any]

        func makeUIViewController(context: Context) -> UIActivityViewController {
                UIActivityViewController(activityItems: items, applicationActivities: nil)
        }

        func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) { }
}
