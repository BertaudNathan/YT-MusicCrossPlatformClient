/// Panneau de la file d'attente du lecteur plein écran, ouvert ou fermé :
/// retrouvé tel quel en revenant sur le lecteur, et après une relance.
abstract interface class QueuePanelStore {
  /// Ouvert ? Fermé par défaut.
  Future<bool> isOpen();

  Future<void> setOpen({required bool open});
}
