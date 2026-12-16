# Compiz-Mint-Desktop

**Compiz-Mint-Desktop** est un ensemble de scripts Bash tout-en-un permettant de transformer une installation **Debian brute** ou **Linux Mint MATE** en un environnement de bureau classique, fluide et réactif propulsé par **Compiz** et les **applications GNOME**, tout en intégrant l'ergonomie visuelle moderne de Cinnamon.

## Fonctionnalités principales

* **Gestionnaire de fenêtres Compiz :** Activation automatique avec aperçus vidéo en direct au survol des boutons de la barre des tâches (sans double légende texte).
* **Fenêtres modales façon Cinnamon :** Toutes les boîtes de dialogue système (mot de passe administrateur via `policykit-1-gnome`, confirmation d'extinction, alertes) restent verrouillées au premier plan pendant que l'arrière-plan s'assombrit et se grise dynamiquement.
* **Barre des tâches intelligente et thème GTK MATE :**
  * Remplacement de la barre par `xfce4-panel` en bas de l'écran avec **masquage intelligent (`Intellihide`)** (disparaît uniquement lorsqu'une fenêtre entre dans son espace et réapparaît au survol de la souris).
  * Téléchargement et application automatique du thème GTK officiel de MATE (**Menta** / **TraditionalOk**).
* **Menu style Cinnamon :** Menu Whisker configuré avec colonne latérale d'actions système, catégories à gauche et recherche instantanée en bas.
* **Desklet Horloge analogique à aiguilles :** Widget de bureau transparent basé sur Conky et Lua/Cairo affichant l'heure en temps réel avec trotteuse et date.
* **Déploiement global sur le système (multi-utilisateurs) :** En mode administrateur, tous les fichiers de configuration sont également installés dans `/etc/skel/`, `/etc/xdg/` et `/etc/dconf/db/local.d/` afin que **tout nouveau compte utilisateur créé sur le PC** hérite automatiquement de cet environnement complet.
* **Mise à jour intégrée depuis GitHub :** Installe la commande globale `compiz-mint-update` (ainsi qu'un raccourci dans le menu *Système*) pour télécharger et appliquer les dernières mises à jour directement depuis ce dépôt.
* **Mode adaptatif Admin / Utilisateur simple :** Détecte automatiquement la présence des droits `sudo`. Sans droits administrateur, les scripts appliquent uniquement les configurations réalisables dans la session courante sans erreur.

---

## Contenu du dépôt

* `installer_bureau_debian_et_mint-v3.sh` : Script principal d'installation, de déploiement système (`/etc/skel`, `/etc/xdg`, `/etc/dconf`) et de configuration.
* `restaurer_bureau_origine-v3.sh` : Script de restauration permettant de revenir à l'interface MATE d'origine (Marco + `mate-panel`), de nettoyer les fichiers système et de désinstaller proprement les paquets ajoutés.

---

## Utilisation

### 1. Téléchargement et lancement rapide
```bash
git clone https://github.com/samety-crypto/Compiz-Mint-Desktop.git
cd Compiz-Mint-Desktop
chmod +x installer_bureau_debian_et_mint-v3.sh restaurer_bureau_origine-v3.sh
./installer_bureau_debian_et_mint-v3.sh
```

*(Note : Si vous lancez le script depuis une clé USB formatée en FAT32/NTFS, utilisez `bash installer_bureau_debian_et_mint-v3.sh` ou copiez d'abord le fichier dans `~/`).*

### 2. Mettre à jour l'environnement plus tard
Une fois installé avec les droits administrateur, vous pouvez mettre à jour votre bureau à tout moment depuis le terminal avec :
```bash
compiz-mint-update
```
Ou en cliquant sur **Mettre à jour Compiz-Mint-Desktop** dans la catégorie *Système* de votre menu.

### 3. Restauration (retour en arrière)
```bash
./restaurer_bureau_origine-v3.sh
```
Restaure le gestionnaire de fenêtres **Marco**, le tableau de bord **`mate-panel`**, le thème GTK initial, nettoie `/etc/skel` / `/etc/dconf` et purge les paquets supplémentaires (si exécuté avec les droits administrateur).
