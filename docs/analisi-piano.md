# Analisi del piano

Scritta il 26 dicembre 2026. `PLAN.md` non è stato modificato: le proposte qui sotto vanno approvate prima.

**Giudizio:** il piano è solido. L'ordine delle fasi è giusto, soprattutto il punto di decisione in Fase 3 prima di grafica e regole. Le API citate esistono e sono quelle attuali. Ci sono però otto punti da sistemare, più la mancanza di un Mac.

## Senza Mac
Il piano dà per scontato un Mac, che non c'è. Le strade possibili:

| Strada | Costo | Pro e contro |
|---|---|---|
| **GitHub + TestFlight (consigliata)** | 99 dollari l'anno | Percorso ufficiale Apple, fino a 100 tester interni, versioni valide 90 giorni. Ogni prova richiede una nuova compilazione e un nuovo invio, e non c'è il debugger |
| Mac mini M1 usato | circa 430-560 euro | Prove molto più rapide e debugger. L'account gratuito basta fino a 3 telefoni |
| GitHub + programmi come Sideloadly | gratis | Bisogna dare le credenziali Apple a un programma di terzi, l'app scade ogni 7 giorni, massimo 3 telefoni. Sconsigliata |

**Proposta:** partire con GitHub, che è gratis, e iscriversi ad Apple quando la compilazione funziona. Se in Fase 3 le prove risultano troppo lente, valutare un Mac usato.

**Decisione del 26 dicembre 2026:** nessuna spesa. Si compila su GitHub e si installa con Sideloadly, usando un account Apple creato apposta.

## Da decidere presto

### 1. Con l'account gratuito non si arriva a 4 telefoni
Il limite è di 3 dispositivi registrati, ma la Fase 6 ne richiede 4. L'iscrizione da 99 dollari, prevista in Fase 9, serve quindi già **in Fase 6** se si usa un Mac. Senza Mac, con TestFlight, serve già **in Fase 0**.

### 2. Tutti i telefoni dovrebbero avere la stessa versione di iOS
Apple avverte che i dati della sessione collaborativa possono non essere leggibili fra versioni diverse. Il piano non lo dice, e in Fase 3 sembrerebbe un errore nostro.
**Proposta:** aggiornare tutti alla stessa versione, e mettere la versione di iOS nel messaggio `hello` per avvisare in lobby.

### 3. Se si compra un Mac, deve avere un chip Apple
Xcode 27 non funziona sui Mac Intel e richiede macOS 26.6 o successivo (fonte non Apple per il numero esatto di macOS). Un Mac Intel si ferma a Xcode 26.

## Difetti nel progetto del gioco

### 4. Un passante può ancora causare un danno
Il piano dice che con posizione più camera "un passante non fa danno a nessuno" e che chi è dietro un muro non viene colpito. Non è sempre vero: se il giocatore B è **dietro un muro** e un passante sta **davanti al muro sulla stessa linea**, la posizione indica B e la camera vede una persona. Le due conferme concordano e B viene colpito per errore.
**Proposta per la Fase 5:** confrontare anche la distanza. La persona inquadrata deve apparire alta quanto ci si aspetta alla distanza nota di B. Aggiungere questo caso al "Fatto quando".

### 5. Le mappe AR possono rallentare gli spari
Il piano manda tutto su una connessione TCP. I dati di collaborazione possono essere voluminosi, e su un'unica connessione posizioni e spari aspettano che siano passati.
**Proposta per la Fase 2:** due connessioni TCP per telefono, una per i dati ARKit e una per il gioco. Misurare la latenza mentre le mappe viaggiano, non solo a riposo.

### 6. La cifratura è più difficile di come sembra
L'idea naturale sarebbe usare il codice della lobby come chiave. Con le nuove API di rete di iOS 26 non si può: questo tipo di cifratura (TLS-PSK) funziona solo con le API precedenti. L'alternativa sono certificati creati sul telefono, e Apple non offre un'API per crearli: serve una libreria.
**Proposta:** scegliere il metodo in Fase 2, anche se lo si realizza in Fase 8. Rimandare la scelta può costare la riscrittura della rete.

### 7. Il corpo va spostato usando solo la direzione orizzontale
Il piano sposta il busto 35 cm "indietro" rispetto al telefono. Se il giocatore mira in basso o in alto, "indietro" punterebbe verso l'alto o verso il basso e il corpo finirebbe nel posto sbagliato.
**Proposta per la Fase 4:** usare solo la direzione orizzontale, con test per chi mira in alto e in basso.

### 8. Il Wi-Fi diretto ha un costo
Apple segnala che attivare il peer-to-peer può ridurre le prestazioni di rete. Il piano ne ha bisogno per giocare senza router.
**Proposta per la Fase 2:** misurare la latenza in entrambi i modi, con e senza router.

## Dettagli verificati
- `NetworkConnection`, `NetworkListener`, `NetworkBrowser`: da iOS 26, confermato.
- Multipeer Connectivity: deprecato da Xcode 27, confermato.
- Sessione collaborativa: meglio fino a 4 partecipanti, e va attivata dall'inizio. Confermato.
- iOS 26 e iOS 27 funzionano sugli stessi iPhone (iPhone 11, SE di seconda generazione e successivi), quindi chi ha iOS 26 può passare a 27.
- Il servizio Bonjour è `_artag._tcp` perché il piano parte da TCP. Se si passa a QUIC diventa `_udp`, e va aggiornato `Info.plist`.

## Fonti
- [Costi e uso incluso di GitHub Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions) e [prezzo al minuto](https://docs.github.com/en/billing/reference/actions-runner-pricing)
- [Tester interni di TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/)
- [Sideloadly, domande frequenti](https://sideloadly.io/faq)
- Prezzi dei Mac mini usati: [refurb.me](https://www.refurb.me/blog/refurbished-mac-mini-m1), [Netzwelt](https://www.netzwelt.de/refurbished/apple-mac-mini-m1.html)
- [Limiti degli account Apple](https://developer.apple.com/support/compare-memberships/)
- [Collaborazione ARKit e versioni di iOS](https://developer.apple.com/documentation/arkit/arworldtrackingconfiguration/iscollaborationenabled)
- [Nota tecnica TN3213](https://developer.apple.com/documentation/technotes/tn3213-moving-from-multipeer-connectivity-to-network-framework): cifratura, Wi-Fi peer-to-peer, tipi di servizio
- [Xcode 27 e Mac Intel](https://developer.apple.com/forums/thread/829619)
- [Requisiti di Xcode 27](https://blakecrosley.com/blog/xcode-27-release)
- [iPhone compatibili con iOS 27](https://www.macrumors.com/2026/06/08/ios-27-supports-iphone-11-newer/)
