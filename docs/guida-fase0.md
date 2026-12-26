# Guida alla Fase 0 senza Mac

Il codice si scrive su Windows. GitHub mette a disposizione un Mac online che lo compila, e un programma per Windows lo installa sull'iPhone. Tutto gratis. Un passo per volta: fermati e chiedi a Claude se qualcosa non torna.

## Parte A: compilare (gratis)
1. Crea un account su https://github.com. La password la scegli tu e non va scritta in chat.
2. Il repository esiste già: https://github.com/Sokennn/artag. È **pubblico**: chiunque può leggere codice e documenti, quindi non vanno mai inviati password, chiavi o dati personali.
3. Claude invia il codice da questo PC, già collegato a GitHub.
4. Nella pagina del repository apri **Actions**: ogni invio compila l'app ed esegue i test.

**Risultato atteso:** un segno di spunta verde. Raggiunto il 26 dicembre 2026.

**Costo:** gratis e senza limite di minuti, perché il repository è pubblico. Se un giorno diventa privato, il piano gratuito copre circa 190 minuti di Mac al mese.

## Parte B: installare sul tuo iPhone (gratis)
Si usa **Sideloadly**, un programma per Windows non fatto da Apple. Firma l'app con un account Apple gratuito e la installa via cavo.

### Preparare
1. Sull'iPhone controlla in **Impostazioni → Generali → Info** di avere iOS 26 o successivo.
2. Crea un **account Apple apposta** per le prove, su https://account.apple.com. Non usare quello principale: Sideloadly ti chiederà le credenziali. Le inserisci solo tu, mai in chat.
3. Apri https://sideloadly.io e premi il download per Windows a 64 bit. La pagina ti propone prima **iTunes** e **iCloud**: installa quelle versioni, non quelle del Microsoft Store. Poi installa Sideloadly e riavvia il PC.

### Installare
1. Collega l'iPhone al PC con il cavo e tocca **Autorizza** sul telefono. Apri iTunes una volta e controlla che lo veda.
2. Vai su https://github.com/Sokennn/artag/actions, apri la compilazione verde più recente e in fondo, sotto **Artifacts**, scarica **ARTag**. Bisogna essere collegati a GitHub.
3. Estrai lo zip: dentro c'è `ARTag.ipa`.
4. Apri Sideloadly, scegli il tuo iPhone, trascina dentro `ARTag.ipa`, inserisci l'account Apple di prova e premi **Start**.
5. Sull'iPhone attiva **Impostazioni → Privacy e sicurezza → Modalità sviluppatore**. Il telefono si riavvia.
6. In **Impostazioni → Generali → VPN e gestione dispositivi** tocca l'account di prova e autorizzalo. Poi apri ARTag.

**Risultato atteso:** lo schermo, in orizzontale, mostra "ARTag", "Fase 0: l'app funziona" e "GameCore collegato: 100 punti vita". L'app non chiede ancora camera o rete: è normale.

**Limiti:** l'app scade dopo 7 giorni e va reinstallata, con al massimo 3 telefoni per account. Con l'iscrizione Apple a pagamento (99 dollari l'anno) si passerebbe a TestFlight, che non ha questi limiti.

## Fatto quando
- [x] La compilazione su GitHub è verde e i test passano
- [ ] L'app si apre sul primo iPhone
- [ ] L'app si apre sul secondo iPhone (rimandato: serve prima della Fase 2)
