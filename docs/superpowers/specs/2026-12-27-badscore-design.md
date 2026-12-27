# BadScore : conception

## Pourquoi
Compter les points de badminton depuis une Apple Watch, sans sortir le téléphone et sans se battre avec l'écran en cas d’erreur.

## Ce que fait l'app
- Deux moitiés d'écran, MOI et ADV. Toucher une moitié donne un point à ce joueur.
- Les 20 % du bas forment deux touches -1, une par joueur. Il n'y a pas de bouton « annuler » : une erreur se corrige même plusieurs échanges plus tard.
- Double pincement (Double Tap) : +1 pour MOI.
- Appui long sur une moitié : lui donne le service, sans changer le score.
- Vibrations distinctes : +1 MOI, +1 ADV, -1, pause, fin de set, fin de match.
- Un point indique qui sert, et le bas du score indique le côté (droite si le score du serveur est pair, gauche sinon). Même règle en simple et en double.
- Fin de set : écran de fin avec les touches -1 toujours actives jusqu'au lancement du set suivant.
- Séance de badminton enregistrée dans Santé (cardio, calories). Sans autorisation Santé, le comptage marche quand même.
- Historique des matchs sur la montre.

## Règles
| | 15 (défaut) | 21 (option) |
|---|---|---|
| Sets gagnants | 2 | 2 |
| Écart | 2 | 2 |
| Plafond | 21 | 30 |
| Pause | 8 | 11 |
| Changement de côté au 3e set | 8 | 11 |

Le gagnant de l'échange sert. Le gagnant d'un set sert en premier au suivant.

## Hors périmètre de la première version
App iPhone, noms de joueurs, position de chaque joueur en double, partage du score.

## À éviter absolument
Perdre un match en cours si l'app se ferme. Un -1 frôlé sans que ça se sente.

## Approches envisagées
- App existante : rapide, mais pas la correction par -1 voulue.
- App maison installée par re-signature tous les 7 jours : gratuite, fragile, outil non officiel.
- **Retenue** : app maison SwiftUI, compilée sur un Mac GitHub, installée par TestFlight. Demande le compte développeur Apple payant, à prendre seulement à l'installation.

## Laissé au constructeur
Couleurs, tailles exactes, mise en page de l'historique, format de sauvegarde.
