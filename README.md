GUIDA ALLA COMPILAZIONE MANUALE SU XCODE DELLA VERSIONE 1.0 SUL FONDO DEL DOCUMENTO DOPO IL CHANGELOG!

# Changelog microvm

## Versione 1.0

- Creazione di VM Linux ARM64 con scelta di CPU, RAM, dimensione disco e ISO.
- Avvio, pausa, riprendi, spegnimento pulito e forzato.
- Schermo della VM in finestra, con risoluzione che segue la dimensione della finestra (macOS 14 o successivo).
- Rete NAT, audio in uscita, tastiera e mouse.
- Cartella condivisa con il Mac tramite virtiofs.
- Dischi "sparse": occupano spazio reale solo man mano che Linux scrive.
- Le VM restano salvate in `~/Library/Application Support/MiniVM`.


# Changelog microvm

*App per macchine virtuali Linux su Apple Silicon: versione 1.1*

## Versione 1.1 beta

### Novità

- **Rete modificabile**: tre modalità, NAT, Bridge e Scollegata. Il cambio a VM accesa è immediato dal menu *Rete* nella barra, come inserire o togliere il cavo.
- **Indirizzo MAC**: si può rigenerare a VM spenta.
- **Dischi a caldo**: ISO e immagini si inseriscono e si espellono a VM accesa dal menu *Dischi*.
- **Gestione dischi a VM spenta**: puoi aggiungere immagini come dischi rimovibili (USB) o permanenti (virtio, più veloci), creare nuovi dischi vuoti e rimuoverli dall'elenco.
- **Icona nuova** in stile vetro liquido, con tutte le misure per macOS.

### Modifiche

- Le ISO sono ora nell'elenco dischi, con l'opzione "Inserito". A installazione finita basta toglierla.
- Le VM create con la 1.0 funzionano ancora: la loro ISO viene convertita automaticamente nel nuovo elenco.
- Se il bridge non è disponibile, la VM ripiega su NAT e ti avvisa.

### Correzioni

- Aggiunto l'import di Combine, che causava errori di compilazione con le versioni recenti di Xcode.
- Corretta la creazione dei dischi USB inseribili a caldo, che non compilava.

### Limiti noti

- Il **Bridge** richiede l'entitlement `com.apple.vm.networking`, che Apple concede su richiesta. Senza, si usa NAT.
- Un disco già presente all'avvio potrebbe non espellersi a VM accesa. In quel caso l'app te lo segnala e basta spegnere la VM. I dischi inseriti a VM accesa si espellono sempre.
- I dischi permanenti si collegano solo all'avvio.
- **Windows non è supportato**: Virtualization.framework gestisce ufficialmente solo guest Linux e macOS.


# Changelog microvm
App per macchine virtuali Linux su Apple Silicon: versione 1.1

## Versione 1.1 beta 2
## Novità
1. Cambiato il nome dell'app in alto a sinistra
2. Risoluzione di bug 
3. Accelerzione 3D attiva di default per Ubuntu e Fedora

# Changelog microvm

## Versione 1.1 beta 3
- Aggiunta icona
- Risolto bug spegnimento del disco removibile che si scollegava da solo
<img width="1024" height="1024" alt="MiniVM-icon-1024" src="https://github.com/user-attachments/assets/aa8b302e-3a69-49fb-ab1b-6e00235fa230" />

# Changelog microvm

## Aggiornamento stabile di microvm versione 1.1 build 5

Non sono state aggiunte novità dalle ultime beta, solo correzione di bug

# Changelog

## 1.2 beta: microvm

**Novità**
- **VM macOS**: creazione, download dell'ultima macOS compatibile (oppure scelta di un file `.ipsw`) e installazione con barra di avanzamento.
- **Avvio in Recovery** per le VM macOS, dal menu accanto al pulsante Avvia.
- Creazione guidata unica per Linux e macOS, con valori consigliati diversi per ciascuno.
- Eliminazione dell'immagine di ripristino scaricata per liberare spazio.
- Cartella condivisa anche sulle VM macOS (compare in `/Volumes/My Shared Files`).
- Messaggio comprensibile quando si supera il limite di 2 VM macOS accese.

**Modifiche**
- L'app si chiama ora **microvm** (prima MiniVM).
- Le VM della 1.0 e 1.1 vengono copiate in automatico nella nuova cartella `~/Library/Application Support/microvm`. La cartella vecchia resta intatta.
- Codice diviso in quattro file: interfaccia, modello, runner, installazione macOS.
- Rete (NAT, Bridge, Scollegata, cambio a caldo) e dischi a caldo invariati rispetto alla 1.1.

**Limiti noti**
- Al massimo 2 VM macOS accese insieme (limite di Apple).
- Le versioni di macOS che sono supportate in virtualizzazione sono macOS 14.2.1 Sonoma o versioni successive.
- Il download dell'immagine macOS non si riprende se annullato.
- Bridge di rete solo con l'entitlement `com.apple.vm.networking`.
- Windows non supportato.
- Compatibile con macOS 26.6 o versioni successive.

# Changelog

## 1.2 beta 2

**Novità**
- Modifica di nome, CPU e RAM di una VM esistente.
- Ingrandimento del disco di sistema.
- Clonazione delle VM (nuovo MAC; per macOS nuovo identificativo macchina).
- Istantanee del disco di sistema (copie su APFS).
- Sospensione e ripresa delle VM, con la memoria salvata su disco (macOS 14 o successivo).
- Uscita sicura: conferma se ci sono VM accese e finestra chiudibile senza spegnerle.

**Modifiche**
- Pannello impostazioni riorganizzato in sezioni: Generale, Risorse, Dischi, Istantanee, Rete.
- La VM sospesa è indicata nella lista come "Sospesa".

# Changelog

## 1.2 beta 3

- corretti numerosi bug riscontrati su 1.2 beta 2
- aggiunto il numero beta e build esatti nelle info dell'applicazione (in app la versione sul fondo dell'elenco delle VM verrà mostrata lo stesso come 1.2 beta 2 essendo questa una correzione all'ultimo minuto)
- correzioni di sistema

# Changelog

## 1.2

**Novità**
- **VM macOS**: creazione, download dell'ultima macOS compatibile (o scelta di un file `.ipsw`) e installazione con barra di avanzamento. Avvio in Recovery.
- **Istantanee** del disco di sistema.
- **Clonazione** delle VM (nuovo indirizzo MAC; per macOS nuovo identificativo macchina).
- **Sospensione e ripresa** con la memoria salvata su disco (macOS 14 o successivo).
- Modifica di **nome, CPU e RAM** di una VM esistente; **ingrandimento del disco**.
- **Uscita sicura**: conferma se ci sono VM accese; la finestra si può chiudere senza spegnerle.
- Cartella condivisa anche sulle VM macOS (non su macOS 12).
- Compatibilità con guest macOS 12 (tastiera USB al posto di quella "Mac").
- Eliminazione dell'immagine macOS scaricata, per liberare spazio.
- Messaggio comprensibile al superamento del limite di 2 VM macOS.

**Modifiche**
- L'app si chiama ora **microvm** (prima MiniVM).
- Creazione guidata unica per Linux e macOS.
- Pannello impostazioni riorganizzato in sezioni: Generale, Risorse, Dischi, Istantanee, Rete.
- Le VM della 1.0 e 1.1 vengono copiate in automatico in `~/Library/Application Support/microvm`. La cartella vecchia resta intatta.
- Codice diviso in quattro file.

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
