# ARTag

Sparatutto AR multigiocatore per iPhone (nome provvisorio). Il piano completo è in `docs/PLAN.md`: leggilo prima di scrivere codice. I problemi trovati nel piano e le proposte ancora da approvare sono in `docs/analisi-piano.md`.

## Stato
Fase 0 in corso. Dal 26 dicembre 2026 il progetto compila su GitHub Actions e i test di `GameCore` passano. **Non è ancora mai stato provato su un iPhone**: il prossimo passo è installarlo con Sideloadly su un iPhone 16 Pro Max (`docs/guida-fase0.md`, Parte B). Il secondo iPhone è rimandato a prima della Fase 2. Aggiorna questa sezione quando lo stato cambia.

## Ambiente: nessun Mac
Chi sviluppa ha solo Windows. Si compila con `.github/workflows/build.yml` su un Mac di GitHub; sull'iPhone si installa gratis con Sideloadly (chi sviluppa non vuole spendere: niente TestFlight per ora). Conseguenze:
- Niente debugger né console di Xcode: ogni funzione AR o di rete deve mostrare a schermo, in modalità debug, i dati che servono a capire un errore.
- Il repository (https://github.com/Sokennn/artag) è pubblico: niente email, chiavi o dati personali in file e commit.
- Non chiedere passi manuali in Xcode. Chiavi e certificati Apple vanno solo nei Secrets di GitHub, inseriti da chi sviluppa.

## Regole
1. Una fase alla volta. Non iniziarne una finché il "Fatto quando" della precedente non è confermato da chi sviluppa.
2. Chi sviluppa è alla prima app: spiega in italiano semplice, un passo manuale per volta.
3. L'AR non si prova nel simulatore. Dopo ogni modifica a camera, AR o rete indica quale prova fare, con quanti iPhone e quale risultato aspettarsi. Non dichiarare funzionante ciò che non è stato provato su un telefono vero.
4. Regole, danni, punteggi e calcolo dei colpi stanno in `GameCore`: Swift puro, senza ARKit, UIKit o Network, coperto da test.
5. Verifica le API nella documentazione Apple attuale prima di usarle. Non usare Multipeer Connectivity (deprecato): la rete segue la nota TN3213.
6. Un commit per ogni passo funzionante, con messaggio chiaro.
7. Stile, nome, suoni e armi si decidono insieme nella Fase 7. Prima, solo forme semplici.

I numeri "[da tarare]" del piano sono punti di partenza. Quelli di gioco stanno solo in `GameRules.standard`.

## Architettura
- Swift 6, SwiftUI, ARKit + RealityKit (`ARView`), Vision, Network framework. iOS 26 minimo, solo iPhone, orizzontale.
- Un telefono fa da host e decide vita, colpi e punteggi. I client parlano solo con lui.
- Le posizioni si trasmettono rispetto all'ancora condivisa `arenaOrigin`.

## Struttura
- `ARTag/`: codice dell'app. `App/` avvio, `UI/` schermate. `AR/`, `Vision/` e `Net/` si creano quando servono. Xcode include da solo ogni file messo qui.
- `Packages/GameCore/`: logica e test.
- `Config/Info.plist`: permessi. Sta fuori da `ARTag/` di proposito: dentro verrebbe copiato due volte e la compilazione fallirebbe. Se cambia il servizio Bonjour, aggiorna `NSBonjourServices`.

## Comandi (li esegue GitHub Actions, su Mac)
```sh
swift test --package-path Packages/GameCore
xcodebuild -project ARTag.xcodeproj -scheme ARTag -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```
