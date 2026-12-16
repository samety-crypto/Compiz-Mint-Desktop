# Compiz-Mint-Desktop

**Compiz-Mint-Desktop** est un ensemble de scripts Bash tout-en-un permettant de transformer une installation **Debian brute** ou **Linux Mint MATE** en un environnement de bureau classique, fluide et réactif propulsé par **Compiz** et les **applications GNOME**, tout en intégrant l'ergonomie visuelle moderne de Cinnamon.

## Fonctionnalités principales

* **Gestionnaire de fenêtres Compiz :** Activation automatique avec aperçus vidéo en direct au survol des boutons de la barre des tâches (sans double légende texte).
* **Fenêtres modales façon Cinnamon :** Toutes les boîtes de dialogue système (mot de passe administrateur via `policykit-1-gnome`, confirmation d'extinction, alertes) restent verrouillées au premier plan pendant que l'arrière-plan s'assombrit et se grise dynamiquement.
* **Barre des tâches intelligente et thème GTK :**
  * Remplacement de la barre par `xfce4-panel` en bas de l'écran avec **masquage intelligent (`Intellihide`)** (disparaît uniquement lorsqu'une fenêtre entre dans son espace et réapparaît au survol de la souris).
  * Adoption stricte du contour et du style du thème GTK officiel de MATE (**Menta** / **TraditionalOk**).
* **Menu style Cinnamon :** Menu Whisker configuré avec colonne latérale d'actions système, catégories à gauche et recherche instantanée en bas.
* **Desklet Horloge analogique à aiguilles :** Widget de bureau transparent basé sur Conky et Lua/Cairo affichant l'heure en temps réel avec trotteuse et date.
* **Mode adaptatif Admin / Utilisateur simple :** Détecte automatiquement la présence des droits `sudo`. Sans droits administrateur (par exemple sur un poste restreint ou ancien), le script configure uniquement les paramètres accessibles dans la session utilisateur sans générer d'erreur.

---

## Contenu du dépôt

* `installer_bureau_debian_et_mint-v3.sh` : Script principal d'installation et de configuration complète.
* `restaurer_bureau_origine-v3.sh` : Script de restauration permettant de revenir à l'interface MATE d'origine (Marco + `mate-panel`) et de désinstaller proprement les paquets ajoutés.

---

## Utilisation

### 1. Téléchargement et préparation
```bash
git clone https://github.com/votre-utilisateur/Compiz-Mint-Desktop.git
cd Compiz-Mint-Desktop
chmod +x installer_bureau_debian_et_mint-v3.sh restaurer_bureau_origine-v3.sh
```

*(Note : Si vous exécutez les scripts depuis une clé USB formatée en FAT32/NTFS, copiez-les d'abord dans votre dossier personnel `~/` ou lancez-les via `bash nom_du_script.sh`).*

### 2. Installation / Configuration
```bash
./installer_bureau_debian_et_mint-v3.sh
```
* **Sur Debian minimal (sans interface graphique) :** Installe Xorg, LightDM, MATE, les applications GNOME et configure le bureau. Redémarrez (`sudo reboot`) à la fin de l'exécution.
* **Sur Linux Mint MATE / Debian avec bureau :** Applique l'ensemble des changements en direct dans la session en cours.

### 3. Restauration (retour en arrière)
```bash
./restaurer_bureau_origine-v3.sh
```
Restaure le gestionnaire de fenêtres **Marco**, le tableau de bord **`mate-panel`**, le thème GTK initial et purge les paquets supplémentaires (si exécuté avec les droits administrateur).
