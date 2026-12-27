# ADR 0029 — Téléchargements en Wi-Fi seulement, dans leur propre qualité

- Statut : accepté
- Date : 2026-12-27

## Contexte

US-OFFLINE-03 demande de télécharger en Wi-Fi uniquement et de choisir la qualité, pour
maîtriser son forfait. Jusqu'ici (ADR 0028), un téléchargement partait sur tout réseau, dans
la qualité de lecture du réseau du moment (ADR 0016) : un titre demandé en données mobiles
était gardé pour toujours dans la qualité moindre de ce réseau.

## Décision

- Deux réglages de l'appareil, valables pour tous les comptes, gardés dans les préférences de
  la plateforme comme les autres (ADR 0014) : « Télécharger en Wi-Fi uniquement », activé
  par défaut, et « Qualité des téléchargements », la meilleure par défaut. La qualité vaut
  sur tout réseau : un titre gardé ne coûte plus rien à réécouter.
- Le Wi-Fi est exigé par le système, réglage global de `background_downloader`
  (`requireWiFi`) : Android (WorkManager, réseau sans compter les données) et iOS
  (`URLSession`, sans données cellulaires) font attendre **tous** les transferts, en cours
  compris, et les reprennent seuls au retour du Wi-Fi, app fermée comprise. Le réglage est
  appliqué à l'ouverture des téléchargements du compte et à chaque changement.
- Sur desktop, le paquet ne sait pas distinguer les réseaux : le choix « Wi-Fi uniquement »
  n'y est pas proposé, seule la qualité l'est. Sur le web, rien ne se télécharge et la
  section n'apparaît pas.
- Chaque titre relit la qualité au moment d'être demandé : un changement vaut pour les
  téléchargements suivants, ceux déjà gardés ne sont pas refaits.

## Conséquences

- En données mobiles seules, un téléchargement reste « en attente » jusqu'au Wi-Fi, sans
  message propre : l'état « en attente » et le réglage l'expliquent. À revoir si la recette
  montre que ce n'est pas assez clair.
- Un partage de connexion depuis un téléphone compte comme du Wi-Fi quand le système ne le
  signale pas comme décompté.
- Le réglage du paquet est global ; il ne gêne rien tant que l'app n'y confie que ses
  téléchargements.
