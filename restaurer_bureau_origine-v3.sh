#!/bin/bash

# Si le script est lance par double-clic hors d'un terminal, on le relance dans un terminal
if [ ! -t 0 ]; then
    if command -v mate-terminal >/dev/null 2>&1; then
        exec mate-terminal -e "bash -c '\"$0\"; echo; read -p \"Appuyez sur Entree pour fermer...\"'"
    elif command -v x-terminal-emulator >/dev/null 2>&1; then
        exec x-terminal-emulator -e "bash -c '\"$0\"; echo; read -p \"Appuyez sur Entree pour fermer...\"'"
    fi
fi

echo "=== Restauration complete (Systeme Global + Utilisateur) ==="

# ==============================================================================
# DETECTION DES DROITS ADMINISTRATEUR (SUDO)
# ==============================================================================
IS_ADMIN=false
if [ "$(id -u)" -eq 0 ]; then
    IS_ADMIN=true
elif groups 2>/dev/null | grep -qE '\b(sudo|adm|wheel|root)\b'; then
    if sudo -v 2>/dev/null; then
        IS_ADMIN=true
    fi
fi

if [ "$IS_ADMIN" = true ]; then
    echo "-> Mode ADMINISTRATEUR detecte : nettoyage global (/etc/skel, /etc/xdg, /etc/dconf) et desinstallation."
else
    echo "-> Mode UTILISATEUR SIMPLE detecte : restauration des parametres utilisateur uniquement."
fi

# ==============================================================================
# 1. ARRET DES COMPOSANTS PERSONNALISES
# ==============================================================================
echo "[1/6] Arret des processus personnalises..."
xfce4-panel -q 2>/dev/null || killall xfce4-panel 2>/dev/null || true
killall conky 2>/dev/null || true
killall polkit-gnome-authentication-agent-1 2>/dev/null || true

# ==============================================================================
# 2. NETTOYAGE DES FICHIERS DE DEMARRAGE AUTOMATIQUE (UTILISATEUR + GLOBAL)
# ==============================================================================
echo "[2/6] Nettoyage des lanceurs au demarrage..."
rm -f ~/.config/autostart/xfce4-panel.desktop
rm -f ~/.config/autostart/conky-desklet.desktop
rm -f ~/.config/autostart/polkit-gnome-authentication-agent-1.desktop
rm -f ~/.config/autostart/polkit-mate-authentication-agent-1.desktop
rm -f ~/.config/autostart/nm-applet.desktop

if [ "$IS_ADMIN" = true ]; then
    sudo rm -f /etc/xdg/autostart/xfce4-panel.desktop
    sudo rm -f /etc/xdg/autostart/conky-desklet.desktop
    sudo rm -f /etc/xdg/autostart/polkit-gnome-authentication-agent-1.desktop
    sudo rm -f /etc/xdg/autostart/polkit-mate-authentication-agent-1.desktop
    sudo rm -f /etc/xdg/autostart/nm-applet.desktop
fi

# ==============================================================================
# 3. REINITIALISATION DES CONFIGURATIONS (UTILISATEUR + /etc/skel + /etc/dconf)
# ==============================================================================
echo "[3/6] Suppression des configurations personnalisees..."
rm -rf ~/.config/conky
rm -rf ~/.config/compiz-1/compizconfig/Default.ini
rm -rf ~/.config/xfce4/panel/whiskermenu-1.rc
rm -rf ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml

if [ -f ~/.config/gtk-3.0/gtk.css ]; then
    sed -i '/Masquer l.infobulle texte/,+3d' ~/.config/gtk-3.0/gtk.css 2>/dev/null || true
fi

if [ "$IS_ADMIN" = true ]; then
    sudo rm -rf /etc/skel/.config/conky
    sudo rm -rf /etc/skel/.config/compiz-1
    sudo rm -rf /etc/skel/.config/xfce4
    sudo rm -rf /etc/skel/.config/autostart
    sudo rm -rf /etc/skel/.config/gtk-3.0
    sudo rm -rf /etc/xdg/xfce4/panel/whiskermenu-1.rc
    sudo rm -rf /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
    sudo rm -f /etc/dconf/db/local.d/00-compiz-mint-desktop
    sudo dconf update 2>/dev/null || true
    sudo rm -rf /usr/local/share/compiz-mint-desktop
    sudo rm -f /usr/local/bin/compiz-mint-update
    sudo rm -f /usr/share/applications/compiz-mint-update.desktop
fi

python3 - << 'EOF' 2>/dev/null || true
from gi.repository import Gio

for profile in ["mate", "Default"]:
    for schema, sub in [
        ("org.compiz.core", "core"),
        ("org.compiz.winrules", "winrules"),
        ("org.compiz.addhelper", "addhelper"),
        ("org.compiz.thumbnail", "thumbnail"),
        ("org.compiz.workarounds", "workarounds"),
    ]:
        try:
            s = Gio.Settings.new_with_path(schema, "/org/compiz/profiles/{}/plugins/{}/".format(profile, sub))
            for key in s.list_keys():
                s.reset(key)
        except Exception:
            pass
EOF

# ==============================================================================
# 4. RESTAURATION DU GESTIONNAIRE DE FENETRES, DE LA BARRE ET DU THEME D'ORIGINE
# ==============================================================================
echo "[4/6] Restauration de Marco, mate-panel et du theme d'origine..."
gsettings reset org.mate.session.required-components windowmanager 2>/dev/null || gsettings set org.mate.session.required-components windowmanager 'marco'
gsettings reset org.mate.session.required-components panel 2>/dev/null || gsettings set org.mate.session.required-components panel 'mate-panel'
gsettings reset org.mate.session logout-prompt 2>/dev/null || true
gsettings reset org.mate.panel enable-tooltips 2>/dev/null || true

if [ -d "/usr/share/themes/Mint-Y" ]; then
    gsettings set org.mate.interface gtk-theme "Mint-Y" 2>/dev/null || true
    gsettings set org.mate.interface icon-theme "Mint-Y" 2>/dev/null || true
    gsettings set org.mate.Marco.general theme "Mint-Y" 2>/dev/null || true
else
    gsettings reset org.mate.interface gtk-theme 2>/dev/null || true
    gsettings reset org.mate.interface icon-theme 2>/dev/null || true
    gsettings reset org.mate.Marco.general theme 2>/dev/null || true
fi

# ==============================================================================
# 5. RELANCE IMMEDIATE DE L'ENVIRONNEMENT D'ORIGINE
# ==============================================================================
echo "[5/6] Redemarrage de Marco, mate-panel et Polkit MATE..."
if [ -n "$DISPLAY" ]; then
    nohup marco --replace >/dev/null 2>&1 &
    sleep 2
    nohup mate-panel --replace >/dev/null 2>&1 &
    if [ -x /usr/lib/mate-polkit/polkit-mate-authentication-agent-1 ]; then
        nohup /usr/lib/mate-polkit/polkit-mate-authentication-agent-1 >/dev/null 2>&1 &
    fi
fi

# ==============================================================================
# 6. DESINSTALLATION DES PAQUETS AJOUTES (UNIQUEMENT SI ADMIN)
# ==============================================================================
if [ "$IS_ADMIN" = true ]; then
    echo "[6/6] Desinstallation des paquets ajoutes..."
    sudo apt purge -y \
      xfce4-panel \
      xfce4-whiskermenu-plugin \
      xfce4-pulseaudio-plugin \
      conky-all \
      compiz-plugins-extra \
      compizconfig-settings-manager 2>/dev/null || true

    sudo apt autoremove -y
else
    echo "[6/6] Desinstallation des paquets ignoree (droits admin absents)."
fi

echo "=== Restauration terminee avec succes ! ==="
