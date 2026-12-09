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

# Versione 1.1 beta 2
## Novità
1. Cambiato il nome dell'app in alto a sinistra
2. Risoluzione di bug 
3. Accelerzione 3D attiva di default per Ubuntu e Fedora
