# Piano di sviluppo: sparatutto AR multigiocatore per iPhone

Nome provvisorio del progetto: `ARTag` (da cambiare prima della pubblicazione).
Piano scritto il 26 dicembre 2026.

---

## 0. Istruzioni per Claude Code

Leggi tutto il documento prima di scrivere codice. Poi:

1. **Una fase alla volta.** Non iniziare una fase finché i criteri "Fatto quando" della precedente non sono soddisfatti e confermati da chi sviluppa.
2. **Chi sviluppa è alla prima app.** Spiega in italiano semplice ogni passo manuale (Xcode, firma, cavo, permessi), un passo per volta.
3. **L'AR non si prova nel simulatore.** Dopo ogni modifica che tocca camera, AR o rete, indica quale prova fare sugli iPhone, con quanti telefoni e quale risultato aspettarsi. Non dichiarare funzionante ciò che non è stato provato su un telefono vero.
4. **Logica separata dall'AR.** Regole, danni, punteggi e calcolo dei colpi stanno in un pacchetto Swift puro, coperto da test automatici.
5. **Verifica le API nella documentazione Apple attuale** prima di usarle. Molti esempi online usano framework ormai deprecati (vedi 3.4).
6. **Git:** un commit per ogni passo funzionante, con messaggio chiaro.
7. **Stile grafico, nome, suoni e armi si decidono insieme** nella Fase 7. Fino ad allora usa forme semplici.
8. All'inizio crea un `CLAUDE.md` con le regole di questa sezione, l'architettura scelta e i comandi per compilare e testare.

I numeri segnati con **[da tarare]** sono punti di partenza, non requisiti.

---

## 1. Il gioco

Ogni giocatore usa il proprio iPhone come arma e come visore. Lo schermo mostra la stanza vera ripresa dalla camera, con sopra arma, mirino, effetti e vita. I giocatori sono nello stesso posto e nella stessa lobby. Si inquadra un avversario reale, si preme FUOCO e il gioco decide se il colpo è andato a segno.

**Un giro di gioco:** apri l'app → crea una lobby o entra con un codice → allinea i telefoni → conto alla rovescia → partita → classifica → rivincita.

### Dentro la prima versione
- Solo iPhone, giocatori nello stesso luogo
- Da 2 a 4 giocatori, tutti contro tutti
- Lobby con codice di 4 lettere
- Un'arma, vita, munizioni, ricarica, eliminazione e rientro
- Classifica finale

### Fuori dalla prima versione
Android, partite a distanza, squadre, più armi, potenziamenti, account, acquisti, pubblicità, chat. Le squadre e la modalità da soli sono i primi candidati per dopo (Fase 10).

---

## 2. Cosa abbiamo imparato da Light Wars AR

Riferimenti: *Light Wars AR: Laser Tag Party* e *Light Wars AR: Paintball*, di Sunbird Creative Labs. Analisi basata su sito ufficiale, schede degli store e articoli di terzi: **non abbiamo visto il loro codice e l'app non è stata provata direttamente**.

| Aspetto | Come fanno loro | Cosa facciamo noi |
|---|---|---|
| Ingresso | Lobby vicine o codice di 4 lettere | Uguale: è lo schema più semplice |
| Giocatori | 2-4 tutti contro tutti, fino a 6 in squadre 3 contro 3 | 2, poi 4 |
| Comandi | Telefono in orizzontale: mira a sinistra, fuoco a destra, ricarica | Impostazione simile, grafica nostra |
| Vita | 500 punti nella versione laser | 100 punti **[da tarare]** |
| Differenza fra i due giochi | Laser: molte armi, accessori, droni. Paintball: marcatore a vernice, schizzi sullo schermo quando vieni colpito | Una sola identità, da scegliere in Fase 7 |
| Connessione | Richiede internet | Rete locale, senza server da pagare |
| Movimento | Le regole ufficiali dicono di restare sul posto e ruotare | Si parte così, per sicurezza e precisione |
| Età | Solo maggiorenni | Da decidere prima della pubblicazione |

### Come riconoscono i giocatori
L'azienda non lo spiega nel dettaglio. Dice che la camera mostra la stanza, i sensori seguono la mira e il gioco calcola se il colpo è a segno. Un'analisi indipendente della versione Android ha trovato nell'app:
- un modello che **rileva le persone** nell'immagine (YOLOX);
- un modello che ricava la **posa del corpo**: spalle, gomiti, fianchi, ginocchia (RTMPose);
- un modello che stima la **geometria della stanza**.

### Il loro punto debole, che è la nostra occasione
Una recensione su Google Play segnala che, sparando a una persona che non gioca, viene colpito un avversario. È il limite tipico di chi si affida molto alla camera: vede *una persona*, ma fatica a sapere *chi è*. La nostra architettura affronta proprio questo punto.

---

## 3. Decisioni tecniche

### 3.1 App nativa, non web
Serve un'app nativa in Swift. Safari su iPhone non offre un supporto affidabile alla realtà aumentata via web (WebXR `immersive-ar`), quindi la strada "pagina web impacchettata" non va bene per questo gioco.

| Componente | Scelta |
|---|---|
| Linguaggio | Swift 6 |
| Schermate | SwiftUI |
| AR | ARKit con `ARWorldTrackingConfiguration` |
| Grafica 3D | RealityKit con `ARView` (dà accesso diretto alla `ARSession`) |
| Riconoscimento persone | Vision, sul telefono |
| Rete | Network framework |
| iOS minimo | 26 |
| Orientamento | Orizzontale |

Perché iOS 26: le API di rete moderne (`NetworkConnection`, `NetworkListener`, `NetworkBrowser`) partono da lì. Se un telefono del gruppo non può aggiornarsi, si può scendere usando `NWConnection`, `NWListener` e `NWBrowser`: **chiedilo prima della Fase 0**.

### 3.2 Come si sa dove sono gli altri
Si combinano due informazioni:

1. **Posizione condivisa (dice CHI è).** Ogni iPhone calcola con ARKit la propria posizione. Con la *sessione collaborativa* i telefoni uniscono le mappe della stanza e ragionano nello stesso spazio. Ognuno trasmette la propria posizione agli altri.
2. **Camera (dice SE è davvero lì).** Vision cerca le persone nell'immagine e conferma che nel mirino c'è un corpo visibile.

Il colpo è valido se la posizione condivisa indica un giocatore lungo la linea di tiro **e**, dalla Fase 5, la camera vede una persona in quel punto. Così un passante non fa danno a nessuno, e chi è dietro un muro non viene colpito perché la camera non lo vede.

### 3.3 Tecnologie valutate e scartate per ora

| Tecnologia | Motivo |
|---|---|
| GPS | Errore di metri, inutilizzabile in una stanza |
| Chip UWB (Nearby Interaction) | Funziona al meglio entro circa 9 metri e in verticale, mentre noi giochiamo in orizzontale. I corpi in mezzo disturbano il segnale. Da riconsiderare solo se la Fase 3 fallisce |
| LiDAR | Presente solo su alcuni modelli: può essere un miglioramento, mai un requisito |
| Solo camera | Non distingue bene un giocatore dall'altro |

### 3.4 Attenzione: Multipeer Connectivity è deprecato
Quasi tutti gli esempi di AR condivisa, compreso quello ufficiale di Apple sulla sessione collaborativa, usano Multipeer Connectivity. **Xcode 27 lo depreca per intero** e su iOS 26 sono segnalate connessioni instabili. Usa gli esempi per la parte ARKit, ma scrivi la rete con Network framework seguendo la nota tecnica Apple TN3213.

### 3.5 Rete
- **Architettura:** un telefono fa da *host*, gli altri si collegano a lui. L'host decide vita, colpi e punteggi.
- **Scoperta:** Bonjour, con il codice della lobby nel record TXT. Attiva il Wi-Fi peer-to-peer, così si gioca anche senza router. Ferma la ricerca appena ci si collega, perché può rallentare la connessione.
- **Inoltro:** l'host deve ritrasmettere a tutti i dati di collaborazione di ARKit ricevuti da ciascuno. I client non sono collegati fra loro.
- **Protocollo:** inizia con TCP e messaggi `Codable`. Misura la latenza e passa le posizioni a un canale *best-effort* (datagrammi QUIC o UDP) solo se serve.
- **Sicurezza:** aggiungi la cifratura prima di pubblicare.

| Messaggio | Contenuto | Invio |
|---|---|---|
| `hello` | id giocatore, nome, versione app | Affidabile |
| `lobbyState` | giocatori, pronti, regole | Affidabile |
| `collaboration` | dati ARKit | Affidabile se critici |
| `pose` | posizione e direzione, orario | Circa 20 volte al secondo **[da tarare]** |
| `fire` | origine, direzione, orario, conferma camera | Affidabile |
| `hitResult` | chi, a chi, danno, vita rimasta | Affidabile |
| `matchState` | tempo, punteggi, fase | Affidabile |

### 3.6 Spazio comune
Ogni telefono ha un proprio punto zero. L'host crea un'ancora chiamata `arenaOrigin`, che la sessione collaborativa condivide. Ognuno invia la propria posizione **rispetto a quell'ancora**, così tutti usano le stesse coordinate. `ARParticipantAnchor` serve a sapere quando l'unione è riuscita e come controllo incrociato.

La collaborazione va attivata **prima** di avviare la sessione AR: accenderla dopo la fa ripartire.

### 3.7 Calcolo del colpo
1. Al tocco di FUOCO si crea un raggio dal centro dello schermo.
2. Per ogni avversario si stima un corpo semplificato: sfera per la testa e capsula per il busto. **Il telefono non è il corpo:** sta davanti al petto, quindi il busto va spostato indietro di circa 35 cm **[da tarare]**.
3. Si controlla se il raggio attraversa il corpo.
4. L'host verifica: chi spara è vivo, ha munizioni, rispetta la cadenza di tiro e la mira è coerente con le posizioni note.
5. L'host usa le posizioni **al momento dello sparo**, conservando circa un secondo di storico. Serve una sincronizzazione degli orologi fra i telefoni.

**Quanta precisione serve.** Un busto è largo circa 50 cm, quindi l'errore di posizione deve stare **entro 25 cm**. Chi cammina a 1,4 m/s si sposta di 14 cm in 100 ms: anche il ritardo di rete consuma quel margine.

### 3.8 Struttura del progetto

```
ARTag/
  App/            avvio, navigazione
  UI/             menu, lobby, allineamento, HUD, risultati
  AR/             sessione ARKit, ancora comune, effetti
  Vision/         rilevamento persone
  Net/            host, client, messaggi
  Packages/
    GameCore/     regole, armi, colpi, punteggi (Swift puro + test)
```

---

## 4. Fasi

### Fase 0: Preparazione
**Cosa serve**
- Un Mac con l'ultima versione stabile di Xcode (almeno la 26, richiesta da Apple per pubblicare)
- Almeno 2 iPhone con iOS 26 o successivo
- Un account Apple gratuito. Limiti: fino a 3 dispositivi, e l'app va reinstallata ogni 7 giorni

**Passi**
1. Crea progetto, repository Git, `CLAUDE.md` e pacchetto `GameCore`.
2. Imposta i permessi in `Info.plist`: camera (`NSCameraUsageDescription`), rete locale (`NSLocalNetworkUsageDescription`), servizio Bonjour (`NSBonjourServices`).
3. Installa una schermata vuota su un iPhone, guidando chi sviluppa in firma e Modalità sviluppatore.

**Fatto quando:** l'app si apre su due iPhone e i test di `GameCore` passano.

### Fase 1: Sparare in AR con un solo telefono
**Passi**
1. Camera a schermo intero con tracciamento AR.
2. Mirino, pulsante FUOCO, munizioni e ricarica.
3. Bersagli virtuali che compaiono nella stanza e si possono colpire.
4. Lampo, vibrazione e un suono provvisorio.
5. Messaggi chiari se il tracciamento è scarso: poca luce, pareti bianche, movimento troppo veloce.

**Fatto quando:** i bersagli restano fermi nella stanza mentre ci si muove, e colpirli è già un po' divertente.

### Fase 2: Lobby e rete
**Passi**
1. Crea lobby con codice, elenco delle lobby vicine, ingresso con codice.
2. Elenco giocatori e stato "pronto".
3. Avvio sincronizzato e misura della latenza a schermo.
4. Gestione di chi esce, app in background e host che si disconnette (la partita finisce con un messaggio chiaro).
5. Giocatori finti nei test, per provare la logica senza telefoni.

**Fatto quando:** due telefoni entrano nella stessa lobby 10 volte su 10, anche senza router, e la latenza tipica è sotto 100 ms.

### Fase 3: Spazio condiviso. PUNTO DI DECISIONE
È la parte più rischiosa: da qui dipende tutto il gioco. Niente grafica finché non funziona.

**Passi**
1. Attiva la sessione collaborativa e scambia i dati tramite l'host.
2. Schermata di allineamento: "Avvicinate i telefoni e inquadrate la stessa zona".
3. Crea `arenaOrigin` e invia le posizioni relative.
4. Modalità debug: disegna una sfera dove il gioco crede che sia ogni avversario, con distanza ed età del dato.
5. Registra i dati su file per poterli rianalizzare.

**Prova da fare:** due persone a 2, 5 e 8 metri, da ferme e in rotazione, per 5 minuti, in due stanze diverse. Misurate con un metro la distanza fra la sfera e il telefono vero.

| Risultato a 5 metri | Decisione |
|---|---|
| Errore entro 25 cm | Avanti con la Fase 4 |
| Fra 25 e 60 cm | Avanti, ma anticipando la Fase 5: la camera corregge la mira |
| Oltre 60 cm o instabile | Fermarsi. Provare riallineamento periodico, poi un'immagine stampata come riferimento comune, poi UWB |

**Fatto quando:** la prova è stata eseguita, i numeri sono scritti in `docs/fase3.md` e la decisione è presa insieme.

### Fase 4: Colpire i giocatori
**Passi**
1. Corpo semplificato attorno a ogni avversario, visibile in debug.
2. Calcolo del colpo e verifica da parte dell'host.
3. Vita, danno, avviso a chi viene colpito, eliminazione, rientro dopo 5 secondi **[da tarare]**.
4. Test automatici: colpo a segno, mancato, bersaglio già eliminato, cadenza troppo alta, dati in ritardo.

**Fatto quando:** a 5 metri, mirando al busto di una persona ferma, almeno 9 colpi su 10 sono riconosciuti, e mirando un metro a lato nessuno lo è.

### Fase 5: Conferma con la camera
**Passi**
1. Vision rileva le persone nei fotogrammi di ARKit, a frequenza ridotta (circa 10 al secondo **[da tarare]**) per non scaldare il telefono.
2. Proietta sullo schermo la posizione di ogni avversario e abbinala alla persona rilevata più vicina.
3. Colpo valido solo se posizione e camera concordano. Se la camera non è utilizzabile (buio), decidere insieme se accettare la sola posizione.
4. Se il caso è ambiguo, non assegnare il danno e mostra un avviso.
5. Attiva l'occlusione delle persone di ARKit, così gli effetti passano dietro ai corpi.

**Fatto quando:** sparare a chi non gioca non danneggia nessuno, chi è dietro un muro non viene colpito, e con due avversari vicini il danno va a quello giusto almeno 9 volte su 10.

### Fase 6: Partita completa a 4
**Passi**
1. Partita da 3 minuti **[da tarare]**, punteggio, classifica e rivincita.
2. Passaggio da 2 a 3 e poi 4 giocatori. Apple indica che la sessione collaborativa rende al meglio **fino a 4 partecipanti**.
3. Riallineamento durante la partita se un telefono perde la posizione.
4. Controllo di batteria, temperatura e fluidità.

**Fatto quando:** 4 persone giocano 5 partite di fila senza blocchi e senza dover riavviare l'app.

### Fase 7: Identità e stile
Da fare insieme, con scelte e prove visive.
1. Nome, tema, colori e logo **originali**.
2. Aspetto dell'arma: meglio chiaramente giocattolo o fantascienza, mai realistica.
3. Effetti di sparo e di colpo ricevuto, suoni, vibrazioni.
4. Menu, HUD, risultati e tutorial iniziale di massimo 30 secondi.
5. **Una meccanica che Light Wars non ha.** Serve a divertirsi di più e anche a superare la revisione Apple.

**Fatto quando:** una persona che non ha mai visto il gioco entra in partita senza spiegazioni.

### Fase 8: Sicurezza e privacy
**Passi**
1. Avviso prima di ogni partita: spazio libero, niente scale o strada, non correre, solo luoghi privati e con il consenso di chi è presente.
2. Avviso su luci lampeggianti, con opzione per ridurre gli effetti.
3. Nessuna immagine o video lascia il telefono. Le posizioni servono solo durante la partita e non vengono salvate.
4. Rimuovi registrazioni e strumenti di debug dalla versione pubblica.
5. Informativa sulla privacy, raggiungibile anche dall'app.
6. Decidere l'età minima.

**Fatto quando:** tutti i punti sono presenti nell'app e verificati.

### Fase 9: TestFlight e App Store
**Passi**
1. Iscrizione all'Apple Developer Program: 99 dollari l'anno, da maggiorenne.
2. Versione di prova su TestFlight e test con almeno 10 persone in case diverse.
3. Icona, schermate, descrizione, classificazione per età, etichette privacy.
4. Video per il revisore: il gioco richiede più persone nella stessa stanza e un revisore da solo non può provarlo. Valutare di includere la modalità da soli.
5. Invio, eventuali correzioni, pubblicazione.

**Regole Apple da rispettare**

| Regola | Cosa significa per noi |
|---|---|
| 4.1 Imitazioni | Vietato copiare un'app popolare con piccole modifiche, o usarne nome e icona |
| 1.4.5 Danni fisici | Il gioco non deve spingere a comportamenti pericolosi |
| 1.1 Contenuti | Niente violenza realistica o uso sconsiderato di armi |
| 4.2.1 ARKit | L'AR deve essere parte vera del gioco |
| 5.1 Privacy | Informativa, consenso, solo i dati necessari. I dati di ARKit non si usano per pubblicità |
| 3.1.1 Acquisti | Se un giorno si vendono premi casuali, bisogna mostrarne le probabilità |

**Precedente da conoscere:** a fine dicembre 2026 la versione Laser Tag di Light Wars risulta assente dall'App Store, e lo sviluppatore la definisce un'assenza temporanea senza indicare il motivo. La versione Paintball è invece disponibile. Rileggete le linee guida aggiornate prima dell'invio.

### Fase 10: Dopo il lancio
In ordine consigliato: modalità da soli contro bersagli volanti, squadre, nuove armi, prova a 6 giocatori, Android.

---

## 5. Rischi principali

| Rischio | Segnale | Contromisura |
|---|---|---|
| Posizioni imprecise | La sfera di debug si allontana dal telefono vero | Decisione in Fase 3, riallineamento, camera |
| Stanze buie o spoglie | Tracciamento limitato | Avviso a schermo e consigli prima di iniziare |
| Danno alla persona sbagliata | Proteste nei test | Abbinamento posizione + camera, nessun danno nei casi dubbi |
| Telefono caldo | Calo di fluidità | Vision a frequenza ridotta, effetti leggeri |
| Rifiuto di Apple | Esito della revisione | Identità originale, sicurezza, video per il revisore |
| Progetto troppo grande | Fasi che si accumulano | Rispettare "Fuori dalla prima versione" |

---

## 6. Domande da risolvere con chi sviluppa

**Prima della Fase 0**
1. C'è un Mac disponibile?
2. Quali modelli di iPhone ha il gruppo, e con quale versione di iOS?

**Prima della Fase 7**

3. Laser, vernice o un tema tutto nostro?
4. Qual è la meccanica che ci distingue?
5. Quale età minima?

---

## 7. Fonti

**Apple**
- Sessione collaborativa ARKit: https://developer.apple.com/documentation/arkit/creating-a-collaborative-session
- Limite consigliato di partecipanti: https://developer.apple.com/documentation/arkit/arworldtrackingconfiguration/iscollaborationenabled
- Da Multipeer Connectivity a Network framework (TN3213): https://developer.apple.com/documentation/technotes/tn3213-moving-from-multipeer-connectivity-to-network-framework
- Occlusione delle persone: https://developer.apple.com/documentation/arkit/occluding-virtual-content-with-people
- Nearby Interaction: https://developer.apple.com/documentation/nearbyinteraction
- Linee guida App Store: https://developer.apple.com/app-store/review/guidelines/
- Requisiti di pubblicazione: https://developer.apple.com/news/upcoming-requirements/

**Light Wars AR**
- Sito ufficiale: https://lightwarsar.com/
- Partita schermata per schermata: https://lightwarsar.com/play/light-wars-ar-gameplay/
- Paintball: https://lightwarsar.com/paintball/
- Scheda Google Play, con recensioni: https://play.google.com/store/apps/details?id=com.lasertag.lightwars
- Analisi indipendente della versione Android: https://antisec.com.br/en/blog/light-wars-ar-room-data-and-the-app-store-lookalike
