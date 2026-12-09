# microvm (ex MiniVM in beta): VM Linux su Apple Silicon (SE SCARICATA DALLE RELEASE È GIA PRECOMPILATA)

## PER LA RICOMPILAZIONE MANUALE UTILIZZARE I FILE MiniVM O NON ANDRÀ A BUON FINE!

App SwiftUI basata su Virtualization.framework. Crea, avvia, mette in pausa e spegne VM Linux ARM64, con rete NAT, audio, cartella condivisa e disco sparse.

## Setup in Xcode (5 minuti)

1. Xcode → File → New → Project → **macOS → App** (Interface: SwiftUI, Language: Swift), nome `MiniVM`.
2. Elimina i file generati `MiniVMApp.swift` e `ContentView.swift` e trascina nel progetto `MiniVMApp.swift` e `VMModel.swift` di questa cartella.
3. Target → General → **Minimum Deployments: macOS 13.0** o superiore.
4. Target → Signing & Capabilities:
   - Se c'è **App Sandbox**, rimuovilo (icona "–"). L'app salva i dischi in `~/Library/Application Support/MiniVM` e legge le ISO da percorso, cosa che con il sandbox richiederebbe i security-scoped bookmarks.
   - Apri il file `.entitlements` del progetto (o creane uno e impostalo in Build Settings → *Code Signing Entitlements*) e assicurati che contenga la chiave `com.apple.security.virtualization` = YES, come nel `MiniVM.entitlements` qui incluso.
   - Signing: "Sign to Run Locally" va bene per uso personale.
5. Run (⌘R).

Se all'avvio della VM ottieni un errore su un *entitlement mancante*, il punto 4 non è stato applicato.

## Uso

1. **+** → nome, CPU, RAM, disco, ISO ARM64 → Crea.
2. Seleziona la VM → **Avvia** → installa Linux nella finestra.
3. A installazione finita: spegni la VM e premi **Espelli ISO**, così parte dal disco.

## ISO ARM64 che funzionano bene

- Fedora Workstation / Server (aarch64)
- Debian (arm64, netinst)
- Ubuntu Server (arm64)
- Alpine (aarch64 "virt")

Le ISO x86_64 **non** funzionano: Virtualization.framework non emula architetture diverse.

## Cartella condivisa

Scegli la cartella dalle impostazioni, poi nel guest:

```
sudo mount -t virtiofs share /mnt
```

## Idee per estenderla

- Rete bridged (serve l'entitlement `com.apple.vm.networking`, da richiedere ad Apple)
- Clipboard condivisa (`VZSpiceAgentPortAttachment` + `spice-vdagent` nel guest)
- Console seriale, snapshot copiando `disk.img`, spegnimento pulito di tutte le VM all'uscita dell'app
