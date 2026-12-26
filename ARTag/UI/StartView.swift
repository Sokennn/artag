import GameCore
import SwiftUI

/// Schermata provvisoria della Fase 0: dimostra che l'app si apre
/// e che il pacchetto GameCore è collegato.
struct StartView: View {
    private let rules = GameRules.standard

    var body: some View {
        VStack(spacing: 12) {
            Text("ARTag")
                .font(.largeTitle.bold())
            Text("Fase 0: l'app funziona")
            Text("GameCore collegato: \(rules.maxHealth) punti vita")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    StartView()
}
