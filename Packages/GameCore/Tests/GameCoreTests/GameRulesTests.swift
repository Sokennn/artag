import Foundation
import GameCore
import Testing

@Suite("Regole della partita")
struct GameRulesTests {
    @Test("Le regole di partenza sono quelle del piano")
    func standardMatchesPlan() {
        let rules = GameRules.standard
        #expect(rules.maxPlayers == 4)
        #expect(rules.maxHealth == 100)
        #expect(rules.matchSeconds == 180)
        #expect(rules.respawnSeconds == 5)
        #expect(rules.isValid)
    }

    @Test("Solo da 2 a 4 giocatori", arguments: [
        (1, false), (2, true), (4, true), (5, false),
    ])
    func playerLimits(maxPlayers: Int, expected: Bool) {
        var rules = GameRules.standard
        rules.maxPlayers = maxPlayers
        #expect(rules.isValid == expected)
    }

    @Test("La vita deve essere positiva")
    func healthMustBePositive() {
        var rules = GameRules.standard
        rules.maxHealth = 0
        #expect(!rules.isValid)
    }

    @Test("Il rientro deve essere più corto della partita")
    func respawnShorterThanMatch() {
        var rules = GameRules.standard
        rules.respawnSeconds = rules.matchSeconds
        #expect(!rules.isValid)
    }

    @Test("Le regole restano uguali dopo l'invio in rete")
    func codableRoundTrip() throws {
        let data = try JSONEncoder().encode(GameRules.standard)
        let decoded = try JSONDecoder().decode(GameRules.self, from: data)
        #expect(decoded == .standard)
    }
}
