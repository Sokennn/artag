/// I numeri che regolano una partita.
///
/// I valori di `standard` sono i punti di partenza segnati "[da tarare]"
/// in docs/PLAN.md: si cambiano qui e in nessun altro posto.
public struct GameRules: Codable, Equatable, Sendable {
    /// Limiti della prima versione. Apple consiglia al massimo 4 partecipanti
    /// per una sessione collaborativa di ARKit.
    public static let playerLimits = 2...4

    public var maxPlayers: Int
    public var maxHealth: Int
    public var matchSeconds: Double
    public var respawnSeconds: Double

    public init(
        maxPlayers: Int,
        maxHealth: Int,
        matchSeconds: Double,
        respawnSeconds: Double
    ) {
        self.maxPlayers = maxPlayers
        self.maxHealth = maxHealth
        self.matchSeconds = matchSeconds
        self.respawnSeconds = respawnSeconds
    }

    public static let standard = GameRules(
        maxPlayers: 4,
        maxHealth: 100,
        matchSeconds: 180,
        respawnSeconds: 5
    )

    /// Falso se con queste regole non si può giocare una partita sensata.
    public var isValid: Bool {
        Self.playerLimits.contains(maxPlayers)
            && maxHealth > 0
            && matchSeconds > 0
            && respawnSeconds >= 0
            && respawnSeconds < matchSeconds
    }
}
