# BadScore

Compteur de points de badminton pour Apple Watch.

| Geste | Effet |
|---|---|
| Toucher une moitié | +1 pour ce joueur |
| Pincer deux fois pouce et index | +1 pour moi |
| Toucher -1 (bas de l'écran) | Retire un point à ce joueur, même plusieurs échanges plus tard |
| Garder appuyé sur une moitié | Lui donne le service |
| Toucher « Sets » en haut à gauche | Arrêter le match |

Sets en 15 par défaut (plafond à 21, pause à 8), ancien format en 21 au choix.

## Organisation

`ScoreKit` contient les règles, sans rien d'Apple : `swift test --package-path ScoreKit` marche sous Linux, Windows et Mac.
`BadScore` contient les écrans de la montre. Le projet Xcode se génère avec `xcodegen generate`.
Chaque envoi sur `main` lance les tests et la compilation sur un Mac GitHub, avec des captures d'écran.
