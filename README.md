# site-coachneiram-fr

Publie https://coachneiram.fr, copie automatique de la vitrine [coachneiram/coachneiram.github.io](https://github.com/coachneiram/coachneiram.github.io).

**On ne modifie pas le site ici.** Le site se modifie dans `coachneiram.github.io`. Ce dépôt le recopie toutes les 30 minutes, ou tout de suite par l'onglet Actions > « Publier coachneiram.fr » > Run workflow.

## Pourquoi un dépôt à part

Si on mettait le domaine directement sur `coachneiram.github.io`, GitHub déplacerait aussi l'appli des clients (`/coach-neiram-app/`) vers coachneiram.fr. Leurs données enregistrées dans le navigateur ne suivraient pas, et le serveur (Worker) refuserait les réservations Feu Vert venues de la nouvelle adresse. Ici, la vitrine passe sur coachneiram.fr et l'appli reste où elle est.

## Ce que fait `outils/preparer.sh`

- Il remplace les adresses `https://coachneiram.github.io/…` par `https://coachneiram.fr/…`, sauf pour trois pages qui restent sur github.io :
  - l'appli des clients ;
  - `feu-vert.html` ;
  - `neiram/admin-retours.html`.
- Sur coachneiram.fr, ces deux dernières pages renvoient vers leur version github.io. La raison : le Worker vérifie l'origine `https://coachneiram.github.io`.
- Il bloque la publication s'il reste une adresse github.io qui n'était pas prévue.

## Pour mettre la réservation Feu Vert sur coachneiram.fr (plus tard)

1. Le Worker `coach-neiram-proxy` doit accepter l'origine `https://coachneiram.fr`, en plus de github.io.
2. Il faut ensuite retirer les exceptions `feu-vert` de `outils/preparer.sh`.
