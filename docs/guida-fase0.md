# Guida alla Fase 0 senza Mac

Il codice si scrive su Windows. GitHub mette a disposizione un Mac online che lo compila, e TestFlight (l'app di Apple per le versioni di prova) lo installa sugli iPhone. Un passo per volta: fermati e chiedi a Claude se qualcosa non torna.

## Parte A: compilare (gratis)
1. Crea un account su https://github.com. La password la scegli tu e non va scritta in chat.
2. Crea un nuovo repository chiamato `artag`: scegli **Private** e lascialo **vuoto**, senza README.
3. Dai a Claude l'indirizzo del repository e il permesso di inviarci il codice. Si aprirà una finestra del browser per accedere a GitHub.
4. Nella pagina del repository apri **Actions**: ogni invio compila l'app ed esegue i test.

**Risultato atteso:** un segno di spunta verde. È possibile che la prima volta sia rosso, perché questo codice non è mai stato compilato: Claude legge l'errore e lo corregge.

**Costo:** un repository privato con il piano gratuito include 12 dollari al mese di uso. Un minuto di Mac costa 0,062 dollari, quindi circa 190 minuti al mese. Un repository pubblico non ha questo limite, ma chiunque vede il codice.

## Parte B: installare sugli iPhone (99 dollari l'anno)
1. Aggiorna tutti gli iPhone del gruppo alla **stessa versione di iOS**.
2. Iscriviti all'Apple Developer Program: https://developer.apple.com/programs/. Bisogna essere maggiorenni.
3. Avvisa Claude: insieme si prepara la firma e l'invio automatico a TestFlight. Le chiavi di Apple le inserisci tu nei "Secrets" di GitHub, mai in chat e mai nei file del progetto.
4. Ogni giocatore installa **TestFlight** dall'App Store e accetta l'invito.

**Risultato atteso:** lo schermo, in orizzontale, mostra "ARTag", "Fase 0: l'app funziona" e "GameCore collegato: 100 punti vita". L'app non chiede ancora camera o rete: è normale.

## Fatto quando
- [ ] La compilazione su GitHub è verde e i test passano
- [ ] L'app si apre sul primo iPhone
- [ ] L'app si apre sul secondo iPhone
