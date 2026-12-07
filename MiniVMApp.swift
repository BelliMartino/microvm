import SwiftUI
import Virtualization
import UniformTypeIdentifiers

@main
struct MiniVMApp: App {
    @StateObject private var store = VMStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .frame(minWidth: 960, minHeight: 640)
        }
    }
}

// MARK: - Finestra principale

struct ContentView: View {
    @EnvironmentObject var store: VMStore
    @State private var selection: UUID?
    @State private var showNew = false

    var body: some View {
        NavigationSplitView {
            List(store.vms, selection: $selection) { vm in
                Label(vm.name, systemImage: "desktopcomputer")
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 220)
            .toolbar {
                ToolbarItem {
                    Button { showNew = true } label: { Label("Nuova VM", systemImage: "plus") }
                }
            }
        } detail: {
            if let id = selection, let cfg = store.vms.first(where: { $0.id == id }) {
                VMDetailView(config: cfg, runner: store.runner(for: cfg))
                    .id(id)
            } else {
                Text("Seleziona una VM o creane una con +")
                    .foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $showNew) { NewVMSheet() }
    }
}

// MARK: - Dettaglio VM (schermo se accesa, impostazioni se spenta)

struct VMDetailView: View {
    let config: VMConfig
    @ObservedObject var runner: VMRunner
    @EnvironmentObject var store: VMStore
    @State private var pickShare = false
    @State private var confirmDelete = false

    var body: some View {
        ZStack {
            if let machine = runner.machine {
                VMScreen(machine: machine)
            } else {
                info
            }
        }
        .navigationTitle(config.name)
        .toolbar { toolbar }
        .fileImporter(isPresented: $pickShare, allowedContentTypes: [.folder]) { result in
            if case .success(let url) = result {
                store.update(config.id) { $0.sharedFolderPath = url.path }
            }
        }
        .confirmationDialog("Eliminare \"\(config.name)\"?", isPresented: $confirmDelete) {
            Button("Elimina VM e disco", role: .destructive) { store.delete(config) }
        } message: {
            Text("Il disco virtuale verrà cancellato per sempre.")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup {
            if runner.isActive {
                if runner.state == .paused {
                    Button { Task { await runner.resume() } } label: {
                        Label("Riprendi", systemImage: "play.fill")
                    }
                } else {
                    Button { Task { await runner.pause() } } label: {
                        Label("Pausa", systemImage: "pause.fill")
                    }
                }
                Button { runner.shutdown() } label: { Label("Spegni", systemImage: "power") }
                    .help("Spegnimento pulito (come il tasto power)")
                Button { Task { await runner.forceStop() } } label: {
                    Label("Forza stop", systemImage: "xmark.octagon")
                }
                .help("Spegnimento forzato (come staccare la spina)")
            } else {
                Button { Task { await runner.start() } } label: {
                    Label("Avvia", systemImage: "play.fill")
                }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Label("Elimina", systemImage: "trash")
                }
            }
        }
    }

    private var info: some View {
        Form {
            Section("Risorse") {
                LabeledContent("CPU", value: "\(config.cpuCount) core")
                LabeledContent("RAM", value: "\(config.memoryGB) GB")
                LabeledContent("Disco", value: "\(config.diskGB) GB")
            }

            Section("ISO di installazione") {
                if let iso = config.isoPath {
                    LabeledContent("File", value: URL(fileURLWithPath: iso).lastPathComponent)
                    Button("Espelli ISO (a installazione finita)") {
                        store.update(config.id) { $0.isoPath = nil }
                    }
                } else {
                    Text("Nessuna ISO: la VM parte dal disco virtuale.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Cartella condivisa con il Mac") {
                if let path = config.sharedFolderPath {
                    LabeledContent("Cartella", value: path)
                    Button("Rimuovi") { store.update(config.id) { $0.sharedFolderPath = nil } }
                } else {
                    Button("Scegli cartella…") { pickShare = true }
                }
                Text("Nel guest: sudo mount -t virtiofs share /mnt")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if case .failed(let message) = runner.state {
                Section("Errore") {
                    Text(message).foregroundStyle(.red).textSelection(.enabled)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Schermo della VM (VZVirtualMachineView dentro SwiftUI)

struct VMScreen: NSViewRepresentable {
    let machine: VZVirtualMachine

    func makeNSView(context: Context) -> VZVirtualMachineView {
        let view = VZVirtualMachineView()
        view.capturesSystemKeys = true
        if #available(macOS 14.0, *) {
            view.automaticallyReconfiguresDisplay = true   // la risoluzione segue la finestra
        }
        view.virtualMachine = machine
        return view
    }

    func updateNSView(_ view: VZVirtualMachineView, context: Context) {
        if view.virtualMachine !== machine { view.virtualMachine = machine }
    }
}

// MARK: - Creazione nuova VM

struct NewVMSheet: View {
    @EnvironmentObject var store: VMStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = "Linux"
    @State private var cpu = 4
    @State private var ram = 4
    @State private var disk = 40
    @State private var iso: URL?
    @State private var pickISO = false
    @State private var error: String?

    private var maxCPU: Int { max(1, ProcessInfo.processInfo.activeProcessorCount) }
    private var maxRAM: Int { max(2, Int(ProcessInfo.processInfo.physicalMemory / 1_073_741_824) - 2) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nuova VM Linux").font(.title2.bold())

            Form {
                TextField("Nome", text: $name)
                Stepper("CPU: \(cpu)", value: $cpu, in: 1...maxCPU)
                Stepper("RAM: \(ram) GB", value: $ram, in: 1...maxRAM)
                Stepper("Disco: \(disk) GB", value: $disk, in: 8...512, step: 8)
                LabeledContent("ISO ARM64") {
                    HStack {
                        Text(iso?.lastPathComponent ?? "—").lineLimit(1).truncationMode(.middle)
                        Button("Scegli…") { pickISO = true }
                    }
                }
            }
            .formStyle(.grouped)

            if let error { Text(error).foregroundStyle(.red).font(.caption) }

            HStack {
                Spacer()
                Button("Annulla") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Crea") { create() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(20)
        .frame(width: 460)
        .fileImporter(isPresented: $pickISO, allowedContentTypes: [.data]) { result in
            if case .success(let url) = result { iso = url }
        }
    }

    private func create() {
        do {
            try store.create(name: name.trimmingCharacters(in: .whitespaces),
                             cpu: cpu, memoryGB: ram, diskGB: disk, isoURL: iso)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
