/// Panneau dépliable du lecteur plein écran ; un seul s'ouvre à la fois.
enum PlayerPanel { queue, lyrics }

/// Panneau ouvert du lecteur plein écran : retrouvé tel quel en revenant sur
/// le lecteur, et après une relance.
abstract interface class PlayerPanelStore {
  /// Panneau ouvert, `null` si aucun (par défaut).
  Future<PlayerPanel?> opened();

  Future<void> save(PlayerPanel? opened);
}
