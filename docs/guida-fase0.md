# Guida alla Fase 0: l'app su due iPhone

Questi passi si fanno su un **Mac**. I nomi dei menu possono cambiare un po' fra una versione di Xcode e l'altra. Se un passo dà errore, fermati e copia il messaggio a Claude.

## 1. Preparare il Mac
1. Installa **Xcode** dall'App Store del Mac. È un download grande.
2. Aprilo una volta e accetta i componenti aggiuntivi, compreso il supporto per iOS.
3. Copia sul Mac l'intera cartella `Shooting game`, comprese le parti nascoste (`.git`).

## 2. Eseguire i test
Apri il Terminale nella cartella del progetto ed esegui:

```sh
swift test --package-path Packages/GameCore
```

**Risultato atteso:** tutti i test passano.

## 3. Firmare l'app
1. Fai doppio clic su `ARTag.xcodeproj`.
2. In Xcode apri **Settings → Accounts** e accedi con il tuo account Apple.
3. Nella colonna a sinistra clicca il progetto **ARTag** (icona blu), poi il target **ARTag**, poi **Signing & Capabilities**.
4. In **Team** scegli il tuo nome con scritto "Personal Team".
5. Se Xcode dice che l'identificativo non è disponibile, cambia `it.artag.prototipo` in qualcosa di unico, per esempio aggiungendo qualche lettera.

## 4. Installare sul primo iPhone
1. Collega l'iPhone al Mac con il cavo e tocca **Autorizza** sul telefono.
2. In alto in Xcode scegli il tuo iPhone come destinazione.
3. Sull'iPhone apri **Impostazioni → Privacy e sicurezza → Modalità sviluppatore** e attivala. Il telefono si riavvia. La voce compare solo dopo aver collegato il telefono a Xcode.
4. In Xcode premi il pulsante **▶**.
5. Se il telefono dice che lo sviluppatore non è autorizzato, apri **Impostazioni → Generali → VPN e gestione dispositivi**, tocca il tuo account e autorizzalo. Poi riapri l'app.

**Risultato atteso:** lo schermo, in orizzontale, mostra "ARTag", "Fase 0: l'app funziona" e "GameCore collegato: 100 punti vita". L'app non chiede ancora camera o rete: è normale.

## 5. Secondo iPhone
Ripeti il punto 4 con l'altro telefono.

## Fatto quando
- [ ] I test di `GameCore` passano
- [ ] L'app si apre sul primo iPhone
- [ ] L'app si apre sul secondo iPhone

Con l'account gratuito l'app scade dopo 7 giorni: basta ricollegare il telefono e premere di nuovo ▶.
