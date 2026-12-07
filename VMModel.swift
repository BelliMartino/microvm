import Foundation
import Virtualization
import Combine

// MARK: - Configurazione salvata su disco

struct VMConfig: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var cpuCount: Int
    var memoryGB: Int
    var diskGB: Int
    var macAddress: String
    var isoPath: String?
    var sharedFolderPath: String?
}

// MARK: - Percorsi (~/Library/Application Support/MiniVM/<uuid>/)

enum Paths {
    static var root: URL {
        FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MiniVM", isDirectory: true)
    }
    static func dir(for vm: VMConfig) -> URL {
        root.appendingPathComponent(vm.id.uuidString, isDirectory: true)
    }
    static func disk(for vm: VMConfig) -> URL { dir(for: vm).appendingPathComponent("disk.img") }
    static func nvram(for vm: VMConfig) -> URL { dir(for: vm).appendingPathComponent("nvram") }
    static func config(for vm: VMConfig) -> URL { dir(for: vm).appendingPathComponent("config.json") }
}

// MARK: - Store: elenco VM, creazione, modifica, eliminazione

@MainActor
final class VMStore: ObservableObject {
    @Published private(set) var vms: [VMConfig] = []
    private var runners: [UUID: VMRunner] = [:]

    init() { load() }

    private func load() {
        let fm = FileManager.default
        try? fm.createDirectory(at: Paths.root, withIntermediateDirectories: true)
        let dirs = (try? fm.contentsOfDirectory(at: Paths.root, includingPropertiesForKeys: nil)) ?? []
        vms = dirs.compactMap { dir in
            guard let data = try? Data(contentsOf: dir.appendingPathComponent("config.json")) else { return nil }
            return try? JSONDecoder().decode(VMConfig.self, from: data)
        }
        sortVMs()
    }

    private func sortVMs() {
        vms.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func write(_ cfg: VMConfig) throws {
        let data = try JSONEncoder().encode(cfg)
        try data.write(to: Paths.config(for: cfg), options: .atomic)
    }

    func runner(for config: VMConfig) -> VMRunner {
        if let r = runners[config.id] {
            r.config = config
            return r
        }
        let r = VMRunner(config: config)
        runners[config.id] = r
        return r
    }

    func create(name: String, cpu: Int, memoryGB: Int, diskGB: Int, isoURL: URL?) throws {
        let cfg = VMConfig(
            name: name,
            cpuCount: cpu,
            memoryGB: memoryGB,
            diskGB: diskGB,
            macAddress: VZMACAddress.randomLocallyAdministered().string,
            isoPath: isoURL?.path
        )
        try FileManager.default.createDirectory(at: Paths.dir(for: cfg), withIntermediateDirectories: true)

        // Disco "sparse": occupa spazio reale solo man mano che il guest scrive.
        let disk = Paths.disk(for: cfg)
        guard FileManager.default.createFile(atPath: disk.path, contents: nil) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let handle = try FileHandle(forWritingTo: disk)
        try handle.truncate(atOffset: UInt64(diskGB) * 1_073_741_824)
        try handle.close()

        try write(cfg)
        vms.append(cfg)
        sortVMs()
    }

    func update(_ id: UUID, _ change: (inout VMConfig) -> Void) {
        guard let i = vms.firstIndex(where: { $0.id == id }) else { return }
        change(&vms[i])
        try? write(vms[i])
    }

    func delete(_ cfg: VMConfig) {
        runners[cfg.id] = nil
        try? FileManager.default.removeItem(at: Paths.dir(for: cfg))
        vms.removeAll { $0.id == cfg.id }
    }
}

// MARK: - Runner: una VM in esecuzione

@MainActor
final class VMRunner: NSObject, ObservableObject, VZVirtualMachineDelegate {
    enum State: Equatable { case stopped, starting, running, paused, failed(String) }

    @Published private(set) var state: State = .stopped
    @Published private(set) var machine: VZVirtualMachine?
    var config: VMConfig

    init(config: VMConfig) {
        self.config = config
        super.init()
    }

    var isActive: Bool {
        switch state {
        case .starting, .running, .paused: return true
        default: return false
        }
    }

    // MARK: Costruzione della configurazione

    private func makeConfiguration() throws -> VZVirtualMachineConfiguration {
        let c = VZVirtualMachineConfiguration()

        // CPU e RAM (con limiti validi per questo Mac)
        c.cpuCount = min(max(config.cpuCount, VZVirtualMachineConfiguration.minimumAllowedCPUCount),
                         VZVirtualMachineConfiguration.maximumAllowedCPUCount)
        let wantedRAM = UInt64(config.memoryGB) * 1_073_741_824
        c.memorySize = min(max(wantedRAM, VZVirtualMachineConfiguration.minimumAllowedMemorySize),
                           VZVirtualMachineConfiguration.maximumAllowedMemorySize)

        c.platform = VZGenericPlatformConfiguration()

        // Boot EFI (le variabili UEFI vivono nel file "nvram")
        let nvramURL = Paths.nvram(for: config)
        let store: VZEFIVariableStore
        if FileManager.default.fileExists(atPath: nvramURL.path) {
            store = VZEFIVariableStore(url: nvramURL)
        } else {
            store = try VZEFIVariableStore(creatingVariableStoreAt: nvramURL)
        }
        let boot = VZEFIBootLoader()
        boot.variableStore = store
        c.bootLoader = boot

        // Storage: disco virtio + (opzionale) ISO come chiavetta USB di sola lettura
        var storage: [VZStorageDeviceConfiguration] = []
        let diskAttachment = try VZDiskImageStorageDeviceAttachment(url: Paths.disk(for: config), readOnly: false)
        storage.append(VZVirtioBlockDeviceConfiguration(attachment: diskAttachment))
        if let iso = config.isoPath {
            let isoAttachment = try VZDiskImageStorageDeviceAttachment(url: URL(fileURLWithPath: iso), readOnly: true)
            storage.append(VZUSBMassStorageDeviceConfiguration(attachment: isoAttachment))
        }
        c.storageDevices = storage

        // Rete NAT
        let net = VZVirtioNetworkDeviceConfiguration()
        net.attachment = VZNATNetworkDeviceAttachment()
        if let mac = VZMACAddress(string: config.macAddress) { net.macAddress = mac }
        c.networkDevices = [net]

        // Schermo, tastiera, mouse
        let gpu = VZVirtioGraphicsDeviceConfiguration()
        gpu.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 1920, heightInPixels: 1200)]
        c.graphicsDevices = [gpu]
        c.keyboards = [VZUSBKeyboardConfiguration()]
        c.pointingDevices = [VZUSBScreenCoordinatePointingDeviceConfiguration()]

        // Audio in uscita
        let sound = VZVirtioSoundDeviceConfiguration()
        let out = VZVirtioSoundDeviceOutputStreamConfiguration()
        out.sink = VZHostAudioOutputStreamSink()
        sound.streams = [out]
        c.audioDevices = [sound]

        // Extra utili
        c.entropyDevices = [VZVirtioEntropyDeviceConfiguration()]
        c.memoryBalloonDevices = [VZVirtioTraditionalMemoryBalloonDeviceConfiguration()]

        // Cartella condivisa (nel guest: sudo mount -t virtiofs share /mnt)
        if let path = config.sharedFolderPath {
            let dir = VZSharedDirectory(url: URL(fileURLWithPath: path), readOnly: false)
            let fs = VZVirtioFileSystemDeviceConfiguration(tag: "share")
            fs.share = VZSingleDirectoryShare(directory: dir)
            c.directorySharingDevices = [fs]
        }

        try c.validate()
        return c
    }

    // MARK: Azioni

    func start() async {
        guard !isActive else { return }
        do {
            let vm = VZVirtualMachine(configuration: try makeConfiguration())
            vm.delegate = self
            machine = vm
            state = .starting
            try await vm.start()
            state = .running
        } catch {
            machine = nil
            state = .failed(error.localizedDescription)
        }
    }

    func pause() async {
        do {
            try await machine?.pause()
            state = .paused
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func resume() async {
        do {
            try await machine?.resume()
            state = .running
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// Spegnimento "gentile" (come premere il tasto power: il guest chiude i servizi).
    func shutdown() {
        do { try machine?.requestStop() }
        catch { state = .failed(error.localizedDescription) }
    }

    /// Spegnimento brutale (come staccare la spina).
    func forceStop() async {
        do {
            try await machine?.stop()
            machine = nil
            state = .stopped
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    // MARK: VZVirtualMachineDelegate

    nonisolated func guestDidStop(_ virtualMachine: VZVirtualMachine) {
        Task { @MainActor in
            self.machine = nil
            self.state = .stopped
        }
    }

    nonisolated func virtualMachine(_ virtualMachine: VZVirtualMachine, didStopWithError error: Error) {
        let message = error.localizedDescription
        Task { @MainActor in
            self.machine = nil
            self.state = .failed(message)
        }
    }
}
