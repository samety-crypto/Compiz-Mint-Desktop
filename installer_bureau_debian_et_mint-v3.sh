#!/bin/bash

# Si le script est lance par double-clic hors d'un terminal, on le relance dans un terminal
if [ ! -t 0 ]; then
    if command -v mate-terminal >/dev/null 2>&1; then
        exec mate-terminal -e "bash -c '\"$0\"; echo; read -p \"Appuyez sur Entree pour fermer...\"'"
    elif command -v x-terminal-emulator >/dev/null 2>&1; then
        exec x-terminal-emulator -e "bash -c '\"$0\"; echo; read -p \"Appuyez sur Entree pour fermer...\"'"
    fi
fi

REPO_RAW_URL="https://raw.githubusercontent.com/samety-crypto/Compiz-Mint-Desktop/main"
SYSTEM_INSTALL_DIR="/usr/local/share/compiz-mint-desktop"

echo "=== Installation et configuration complete (Systeme Global + Utilisateur) ==="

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
    echo "-> Mode ADMINISTRATEUR detecte : installation complete + deploiement global (/etc/skel, /etc/xdg, /etc/dconf)."
else
    echo "-> Mode UTILISATEUR SIMPLE detecte : configuration de la session courante uniquement."
fi

# ==============================================================================
# 1. INSTALLATION DES PAQUETS (UNIQUEMENT SI ADMIN)
# ==============================================================================
if [ "$IS_ADMIN" = true ]; then
    echo "[1/8] Installation de l'environnement MATE, themes MATE, Compiz et outils..."
    sudo apt update && sudo apt install -y \
      xorg \
      lightdm \
      lightdm-gtk-greeter \
      mate-desktop-environment-core \
      mate-themes \
      mate-icon-theme \
      mate-control-center \
      mate-media \
      mate-power-manager \
      mate-screensaver \
      mate-terminal \
      network-manager-gnome \
      gnome-system-monitor \
      gnome-calculator \
      gnome-disk-utility \
      file-roller \
      eog \
      evince \
      gedit \
      compiz \
      compiz-plugins \
      compiz-plugins-extra \
      compizconfig-settings-manager \
      xfce4-panel \
      xfce4-whiskermenu-plugin \
      xfce4-pulseaudio-plugin \
      policykit-1-gnome \
      gnome-session-bin \
      conky-all \
      curl \
      python3-gi \
      gir1.2-glib-2.0 \
      fonts-ubuntu \
      adwaita-icon-theme-full
else
    echo "[1/8] Installation de paquets ignoree (droits admin absents)."
fi

# ==============================================================================
# 2. SELECTION DU THEME GTK PAR DEFAUT DE MATE (Menta / TraditionalOk)
# ==============================================================================
echo "[2/8] Configuration du theme GTK par defaut de MATE..."
if [ "$IS_ADMIN" = true ] && [ -f /usr/bin/mate-session ]; then
    sudo update-alternatives --set x-session-manager /usr/bin/mate-session 2>/dev/null || true
fi

if [ -d "/usr/share/themes/Menta" ]; then
    GTK_THEME="Menta"
    ICON_THEME="menta"
elif [ -d "/usr/share/themes/TraditionalOk" ]; then
    GTK_THEME="TraditionalOk"
    ICON_THEME="mate"
else
    GTK_THEME="Adwaita"
    ICON_THEME="Adwaita"
fi

if [ -d "/usr/share/icons/Mint-Y" ]; then
    MENU_ICON="linuxmint-logo-ring-symbolic"
else
    MENU_ICON="start-here"
fi

# ==============================================================================
# 3. DETECTION DES COMPOSANTS INSTALLES
# ==============================================================================
HAS_COMPIZ=false
HAS_XFCE_PANEL=false
HAS_POLKIT_GNOME=false
HAS_CONKY=false

command -v compiz >/dev/null 2>&1 && HAS_COMPIZ=true
command -v xfce4-panel >/dev/null 2>&1 && HAS_XFCE_PANEL=true
[ -x /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 ] && HAS_POLKIT_GNOME=true
command -v conky >/dev/null 2>&1 && HAS_CONKY=true

# ==============================================================================
# 4. GENERATION DES FICHIERS DE CONFIGURATION DANS UN DOSSIER TEMPORAIRE
# ==============================================================================
echo "[3/8] Preparation des fichiers de configuration..."
TMP_CFG=$(mktemp -d)
mkdir -p "$TMP_CFG/autostart"
mkdir -p "$TMP_CFG/xfce4/panel"
mkdir -p "$TMP_CFG/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$TMP_CFG/conky"
mkdir -p "$TMP_CFG/compiz-1/compizconfig"
mkdir -p "$TMP_CFG/gtk-3.0"

# Autostart : Polkit MATE masque + Polkit GNOME actif
if [ "$HAS_POLKIT_GNOME" = true ]; then
    cat << 'EOF' > "$TMP_CFG/autostart/polkit-mate-authentication-agent-1.desktop"
[Desktop Entry]
Type=Application
Name=Agent Polkit MATE
Exec=/usr/lib/mate-polkit/polkit-mate-authentication-agent-1
Hidden=true
EOF

    cat << 'EOF' > "$TMP_CFG/autostart/polkit-gnome-authentication-agent-1.desktop"
[Desktop Entry]
Type=Application
Name=Agent Polkit Cinnamon/GNOME
Exec=/usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1
OnlyShowIn=MATE;
X-GNOME-Autostart-enabled=true
EOF
fi

if command -v nm-applet >/dev/null 2>&1; then
    cat << 'EOF' > "$TMP_CFG/autostart/nm-applet.desktop"
[Desktop Entry]
Type=Application
Name=Applet Reseau
Exec=nm-applet
OnlyShowIn=MATE;
X-GNOME-Autostart-enabled=true
EOF
fi

if [ "$HAS_XFCE_PANEL" = true ]; then
    cat << 'EOF' > "$TMP_CFG/autostart/xfce4-panel.desktop"
[Desktop Entry]
Type=Application
Name=Tableau de bord XFCE
Exec=xfce4-panel
OnlyShowIn=MATE;
X-GNOME-Autostart-enabled=true
EOF

    cat << EOF > "$TMP_CFG/xfce4/panel/whiskermenu-1.rc"
button-title=Menu
button-icon=${MENU_ICON}
show-button-title=true
show-button-icon=true
launcher-show-name=true
launcher-show-description=false
launcher-show-tooltip=true
item-icon-size=2
category-icon-size=1
load-hierarchy=false
favorites-in-recent=false
position-search-alternate=true
position-commands-alternate=true
position-categories-alternate=true
stay-on-focus-out=false
menu-width=620
menu-height=460
menu-opacity=95
favorites=exo-web-browser.desktop,exo-mail-reader.desktop,exo-file-manager.desktop,exo-terminal-emulator.desktop
command-settings=mate-control-center
command-lockscreen=mate-screensaver-command -l
command-switchuser=dm-tool switch-to-greeter
command-logout=mate-session-save --logout-dialog
command-restart=mate-session-save --shutdown-dialog
command-shutdown=mate-session-save --shutdown-dialog
EOF

    cat << 'EOF' > "$TMP_CFG/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=8;x=0;y=0"/>
      <property name="length" type="uint" value="100"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="size" type="uint" value="34"/>
      <property name="autohide-behavior" type="uint" value="1"/>
      <property name="background-style" type="uint" value="0"/>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="5"/>
        <value type="int" value="6"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="whiskermenu"/>
    <property name="plugin-2" type="string" value="tasklist">
      <property name="grouping" type="uint" value="1"/>
      <property name="show-handle" type="bool" value="false"/>
      <property name="show-tooltips" type="bool" value="false"/>
    </property>
    <property name="plugin-3" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-4" type="string" value="systray"/>
    <property name="plugin-5" type="string" value="pulseaudio"/>
    <property name="plugin-6" type="string" value="clock"/>
  </property>
</channel>
EOF
else
    cat << 'EOF' > "$TMP_CFG/gtk-3.0/gtk.css"
/* Masquer l'infobulle texte par defaut sur la barre MATE */
.wnck-pager tooltip, PanelToplevel tooltip {
    opacity: 0;
}
EOF
fi

if [ "$HAS_CONKY" = true ]; then
    cat << 'EOF' > "$TMP_CFG/conky/clock.lua"
require 'cairo'

function conky_draw_clock()
    if conky_window == nil then return end
    local cs = cairo_xlib_surface_create(conky_window.display, conky_window.drawable, conky_window.visual, conky_window.width, conky_window.height)
    local cr = cairo_create(cs)

    local xc = conky_window.width / 2
    local yc = conky_window.height / 2 - 15
    local radius = 75

    local hours = tonumber(os.date("%I"))
    local mins = tonumber(os.date("%M"))
    local secs = tonumber(os.date("%S"))

    cairo_arc(cr, xc, yc, radius, 0, 2 * math.pi)
    cairo_set_source_rgba(cr, 0.1, 0.1, 0.1, 0.55)
    cairo_fill_preserve(cr)
    cairo_set_line_width(cr, 2.5)
    cairo_set_source_rgba(cr, 1, 1, 1, 0.8)
    cairo_stroke(cr)

    for i = 0, 11 do
        local angle = i * (math.pi / 6) - math.pi / 2
        local inner = (i % 3 == 0) and (radius - 12) or (radius - 7)
        cairo_set_line_width(cr, (i % 3 == 0) and 2.5 or 1.5)
        cairo_set_source_rgba(cr, 1, 1, 1, 0.85)
        cairo_move_to(cr, xc + inner * math.cos(angle), yc + inner * math.sin(angle))
        cairo_line_to(cr, xc + (radius - 3) * math.cos(angle), yc + (radius - 3) * math.sin(angle))
        cairo_stroke(cr)
    end

    local h_angle = ((hours % 12) + mins / 60) * (math.pi / 6) - math.pi / 2
    cairo_set_line_width(cr, 4.5)
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
    cairo_set_source_rgba(cr, 1, 1, 1, 0.95)
    cairo_move_to(cr, xc, yc)
    cairo_line_to(cr, xc + (radius * 0.52) * math.cos(h_angle), yc + (radius * 0.52) * math.sin(h_angle))
    cairo_stroke(cr)

    local m_angle = (mins + secs / 60) * (math.pi / 30) - math.pi / 2
    cairo_set_line_width(cr, 3.0)
    cairo_set_source_rgba(cr, 1, 1, 1, 0.95)
    cairo_move_to(cr, xc, yc)
    cairo_line_to(cr, xc + (radius * 0.78) * math.cos(m_angle), yc + (radius * 0.78) * math.sin(m_angle))
    cairo_stroke(cr)

    local s_angle = secs * (math.pi / 30) - math.pi / 2
    cairo_set_line_width(cr, 1.5)
    cairo_set_source_rgba(cr, 0.95, 0.25, 0.25, 1.0)
    cairo_move_to(cr, xc - 12 * math.cos(s_angle), yc - 12 * math.sin(s_angle))
    cairo_line_to(cr, xc + (radius * 0.85) * math.cos(s_angle), yc + (radius * 0.85) * math.sin(s_angle))
    cairo_stroke(cr)

    cairo_arc(cr, xc, yc, 4, 0, 2 * math.pi)
    cairo_set_source_rgba(cr, 0.95, 0.25, 0.25, 1.0)
    cairo_fill(cr)

    cairo_destroy(cr)
    cairo_surface_destroy(cs)
end
EOF

    cat << 'EOF' > "$TMP_CFG/conky/desklet.conf"
conky.config = {
    alignment = 'top_right',
    background = true,
    double_buffer = true,
    draw_borders = false,
    draw_outline = false,
    draw_shades = true,
    use_xft = true,
    font = 'Sans:size=10',
    default_color = 'white',
    gap_x = 30,
    gap_y = 35,
    minimum_width = 180,
    minimum_height = 200,
    own_window = true,
    own_window_class = 'Conky',
    own_window_type = 'desktop',
    own_window_transparent = true,
    own_window_argb_visual = true,
    own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
    update_interval = 1.0,
    lua_load = os.getenv("HOME") .. '/.config/conky/clock.lua',
    lua_draw_hook_post = 'draw_clock',
};

conky.text = [[
${voffset 158}${alignc}${time %A %d %B}
]];
EOF

    cat << 'EOF' > "$TMP_CFG/autostart/conky-desklet.desktop"
[Desktop Entry]
Type=Application
Name=Desklet Horloge Bureau
Exec=sh -c "conky -c ~/.config/conky/desklet.conf"
OnlyShowIn=MATE;
X-GNOME-Autostart-enabled=true
EOF
fi

if [ "$HAS_COMPIZ" = true ]; then
    cat << 'EOF' > "$TMP_CFG/compiz-1/compizconfig/config"
[general]
profile = Default
backend = ini
EOF

    cat << 'EOF' > "$TMP_CFG/compiz-1/compizconfig/Default.ini"
[core]
s0_active_plugins = core;composite;opengl;compiztoolbox;decor;vpswitch;snap;mousepoll;resize;place;move;wall;grid;regex;imgpng;session;animation;fade;matecompat;workarounds;winrules;addhelper;thumbnail;scale;expo;ezoom;

[winrules]
s0_above_match = type=ModalDialog | type=Dialog | class=Polkit-gnome-authentication-agent-1 | class=Polkit-mate-authentication-agent-1 | class=Mate-session-save | class=Zenity | role=pop-up

[addhelper]
s0_toggle_key = Disabled
s0_window_types = Toolbar | Utility | Dialog | ModalDialog | Fullscreen | Unknown
s0_ononinit = true
s0_brightness = 55
s0_saturation = 25
s0_opacity = 100

[thumbnail]
s0_always_on_top = true
s0_thumb_size = 240
s0_show_delay = 150
s0_title_enabled = true
s0_border = 8

[workarounds]
s0_keep_minimized_windows = true
EOF
fi

# ==============================================================================
# 5. DEPLOIEMENT SYSTEME GLOBAL (/etc/skel, /etc/xdg, /etc/dconf) SI ADMIN
# ==============================================================================
if [ "$IS_ADMIN" = true ]; then
    echo "[4/8] Deploiement dans le systeme (/etc/skel, /etc/xdg, /etc/dconf) pour tous les futurs comptes..."

    # A. Copie dans /etc/skel/.config (modele automatique pour tout nouvel utilisateur cree)
    sudo mkdir -p /etc/skel/.config
    sudo cp -r "$TMP_CFG"/* /etc/skel/.config/

    # B. Copie des lanceurs dans /etc/xdg/autostart (actif pour tous les comptes existants)
    sudo mkdir -p /etc/xdg/autostart
    sudo cp -r "$TMP_CFG/autostart"/* /etc/xdg/autostart/ 2>/dev/null || true

    # C. Configuration globale de la barre XFCE dans /etc/xdg/xfce4
    if [ "$HAS_XFCE_PANEL" = true ]; then
        sudo mkdir -p /etc/xdg/xfce4/panel /etc/xdg/xfce4/xfconf/xfce-perchannel-xml
        sudo cp "$TMP_CFG/xfce4/panel/whiskermenu-1.rc" /etc/xdg/xfce4/panel/
        sudo cp "$TMP_CFG/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml" /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/
    fi

    # D. Configuration DConf systeme globale (MATE, Compiz, Theme GTK par defaut)
    sudo mkdir -p /etc/dconf/profile /etc/dconf/db/local.d
    cat << 'EOF' | sudo tee /etc/dconf/profile/user >/dev/null
user-db:user
system-db:local
EOF

    PANEL_VAL="''"
    [ "$HAS_XFCE_PANEL" = false ] && PANEL_VAL="'mate-panel'"

    cat << EOF | sudo tee /etc/dconf/db/local.d/00-compiz-mint-desktop >/dev/null
[org/mate/interface]
gtk-theme='${GTK_THEME}'
icon-theme='${ICON_THEME}'

[org/mate/Marco/general]
theme='${GTK_THEME}'

[org/mate/session]
logout-prompt=true

[org/mate/session/required-components]
windowmanager='compiz'
panel=${PANEL_VAL}

[org/compiz/profiles/mate/plugins/core]
active-plugins=['decor', 'move', 'resize', 'place', 'fade', 'winrules', 'addhelper', 'workarounds', 'thumbnail']

[org/compiz/profiles/mate/plugins/winrules]
above-match='type=ModalDialog | type=Dialog | class=Polkit-gnome-authentication-agent-1 | class=Polkit-mate-authentication-agent-1 | class=Mate-session-save | class=Zenity | role=pop-up'

[org/compiz/profiles/mate/plugins/addhelper]
ononinit=true
brightness=55
saturation=25
window-types='Toolbar | Utility | Dialog | ModalDialog | Fullscreen | Unknown'

[org/compiz/profiles/mate/plugins/thumbnail]
always-on-top=true
thumb-size=240
show-delay=150
title-enabled=true

[org/compiz/profiles/mate/plugins/workarounds]
keep-minimized-windows=true
EOF
    sudo dconf update 2>/dev/null || true

    # E. Installation des scripts et de la commande globale de mise a jour depuis GitHub
    sudo mkdir -p "$SYSTEM_INSTALL_DIR"
    sudo cp "$0" "$SYSTEM_INSTALL_DIR/installer.sh" 2>/dev/null || true
    sudo chmod 755 "$SYSTEM_INSTALL_DIR/installer.sh" 2>/dev/null || true

    cat << EOF | sudo tee /usr/local/bin/compiz-mint-update >/dev/null
#!/bin/bash
echo "=== Mise a jour de Compiz-Mint-Desktop depuis GitHub ==="
TMP_UPD=\$(mktemp -d)
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "${REPO_RAW_URL}/installer_bureau_debian_et_mint-v3.sh" -o "\$TMP_UPD/install.sh" && \
    curl -fsSL "${REPO_RAW_URL}/restaurer_bureau_origine-v3.sh" -o "\$TMP_UPD/restore.sh"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "\$TMP_UPD/install.sh" "${REPO_RAW_URL}/installer_bureau_debian_et_mint-v3.sh" && \
    wget -qO "\$TMP_UPD/restore.sh" "${REPO_RAW_URL}/restaurer_bureau_origine-v3.sh"
else
    echo "Erreur : curl ou wget est requis pour telecharger la mise a jour."
    exit 1
fi

if [ -s "\$TMP_UPD/install.sh" ]; then
    chmod +x "\$TMP_UPD/install.sh" "\$TMP_UPD/restore.sh" 2>/dev/null || true
    if [ "\$(id -u)" -eq 0 ] || sudo -v 2>/dev/null; then
        sudo mkdir -p "${SYSTEM_INSTALL_DIR}"
        sudo cp "\$TMP_UPD/install.sh" "${SYSTEM_INSTALL_DIR}/installer.sh"
        sudo cp "\$TMP_UPD/restore.sh" "${SYSTEM_INSTALL_DIR}/restaurer.sh"
    fi
    bash "\$TMP_UPD/install.sh"
else
    echo "Erreur lors du telechargement depuis GitHub."
fi
rm -rf "\$TMP_UPD"
EOF
    sudo chmod 755 /usr/local/bin/compiz-mint-update

    # Raccourci dans le menu Applications pour lancer la mise a jour en 1 clic
    cat << 'EOF' | sudo tee /usr/share/applications/compiz-mint-update.desktop >/dev/null
[Desktop Entry]
Type=Application
Name=Mettre a jour Compiz-Mint-Desktop
Comment=Telecharge et applique la derniere version depuis GitHub
Exec=compiz-mint-update
Icon=system-software-update
Terminal=true
Categories=System;Settings;
EOF
else
    echo "[4/8] Deploiement systeme (/etc/skel, /etc/dconf) ignore (droits admin absents)."
fi

# ==============================================================================
# 6. APPLICATION DANS LA SESSION DE L'UTILISATEUR COURANT (~/.config)
# ==============================================================================
echo "[5/8] Application de la configuration dans la session courante..."
mkdir -p ~/.config
cp -r "$TMP_CFG"/* ~/.config/
rm -rf "$TMP_CFG"

gsettings set org.mate.interface gtk-theme "$GTK_THEME" 2>/dev/null || true
gsettings set org.mate.interface icon-theme "$ICON_THEME" 2>/dev/null || true
gsettings set org.mate.Marco.general theme "$GTK_THEME" 2>/dev/null || true
xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "$GTK_THEME" 2>/dev/null || true
xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "$ICON_THEME" 2>/dev/null || true

if [ "$HAS_COMPIZ" = true ]; then
    gsettings set org.mate.session.required-components windowmanager 'compiz' 2>/dev/null || true
fi
gsettings set org.mate.session logout-prompt true 2>/dev/null || true

if [ "$HAS_XFCE_PANEL" = true ]; then
    gsettings set org.mate.session.required-components panel '' 2>/dev/null || true
    killall mate-panel 2>/dev/null || true
else
    gsettings set org.mate.panel.toplevel:/org/mate/panel/toplevels/bottom/ auto-hide false 2>/dev/null || true
    gsettings set org.mate.panel.toplevel:/org/mate/panel/toplevels/top/ auto-hide false 2>/dev/null || true
    gsettings set org.mate.panel.toplevel:/org/mate/panel/toplevels/bottom/ background-type 'gtk' 2>/dev/null || true
    gsettings set org.mate.panel.toplevel:/org/mate/panel/toplevels/top/ background-type 'gtk' 2>/dev/null || true
    gsettings set org.mate.panel enable-tooltips false 2>/dev/null || true
fi

# ==============================================================================
# 7. REGLES COMPIZ VIA GSETTINGS POUR L'UTILISATEUR COURANT
# ==============================================================================
if [ "$HAS_COMPIZ" = true ]; then
    echo "[6/8] Application des regles Compiz utilisateur..."
    python3 - << 'EOF' 2>/dev/null || true
from gi.repository import Gio

for profile in ["mate", "Default"]:
    try:
        core_path = "/org/compiz/profiles/{}/plugins/core/".format(profile)
        core = Gio.Settings.new_with_path("org.compiz.core", core_path)
        plugins = core.get_strv("active-plugins")
        for p in ["decor", "move", "resize", "place", "fade", "winrules", "addhelper", "workarounds", "thumbnail"]:
            if p not in plugins:
                plugins.append(p)
        core.set_strv("active-plugins", plugins)

        modal_match = "type=ModalDialog | type=Dialog | class=Polkit-gnome-authentication-agent-1 | class=Polkit-mate-authentication-agent-1 | class=Mate-session-save | class=Zenity | role=pop-up"
        winrules = Gio.Settings.new_with_path("org.compiz.winrules", "/org/compiz/profiles/{}/plugins/winrules/".format(profile))
        winrules.set_string("above-match", modal_match)

        addhelper = Gio.Settings.new_with_path("org.compiz.addhelper", "/org/compiz/profiles/{}/plugins/addhelper/".format(profile))
        addhelper.set_boolean("ononinit", True)
        addhelper.set_int("brightness", 55)
        addhelper.set_int("saturation", 25)
        addhelper.set_string("window-types", "Toolbar | Utility | Dialog | ModalDialog | Fullscreen | Unknown")

        thumb = Gio.Settings.new_with_path("org.compiz.thumbnail", "/org/compiz/profiles/{}/plugins/thumbnail/".format(profile))
        thumb.set_boolean("always-on-top", True)
        thumb.set_int("thumb-size", 240)
        thumb.set_int("show-delay", 150)
        thumb.set_boolean("title-enabled", True)

        workarounds = Gio.Settings.new_with_path("org.compiz.workarounds", "/org/compiz/profiles/{}/plugins/workarounds/".format(profile))
        workarounds.set_boolean("keep-minimized-windows", True)
    except Exception:
        pass
EOF
fi

# ==============================================================================
# 8. DEMARRAGE IMMEDIAT DES COMPOSANTS DISPONIBLES
# ==============================================================================
echo "[7/8] Redemarrage des composants graphiques..."
if [ -n "$DISPLAY" ]; then
    xfconfd --replace >/dev/null 2>&1 &
    sleep 1
    if [ "$HAS_COMPIZ" = true ]; then
        nohup compiz --replace ccp >/dev/null 2>&1 &
        sleep 2
    fi
    if [ "$HAS_POLKIT_GNOME" = true ]; then
        killall polkit-mate-authentication-agent-1 2>/dev/null || true
        nohup /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1 &
    fi
    if [ "$HAS_XFCE_PANEL" = true ]; then
        nohup xfce4-panel >/dev/null 2>&1 &
    else
        nohup mate-panel --replace >/dev/null 2>&1 &
    fi
    if [ "$HAS_CONKY" = true ]; then
        killall conky 2>/dev/null || true
        nohup conky -c ~/.config/conky/desklet.conf >/dev/null 2>&1 &
    fi
    echo "[8/8] Termine ! Utilisez 'compiz-mint-update' (ou le menu Systeme) pour mettre a jour depuis GitHub."
else
    if [ "$IS_ADMIN" = true ]; then
        sudo systemctl enable lightdm 2>/dev/null || true
        echo "[8/8] Installation terminee ! Redemarrez le PC (sudo reboot)."
    else
        echo "[8/8] Configuration utilisateur terminee !"
    fi
fi
