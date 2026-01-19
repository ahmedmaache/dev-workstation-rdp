#!/bin/bash
#================================================================
# DEV WORKSTATION SETUP SCRIPT
# Ubuntu-based GitHub Codespace with RDP, Browsers, and IDEs
#================================================================
set -e

echo "=============================================="
echo "🚀 DEV WORKSTATION SETUP"
echo "=============================================="

# Prevent interactive prompts
export DEBIAN_FRONTEND=noninteractive

# Pre-seed keyboard configuration (prevents hang)
echo 'keyboard-configuration keyboard-configuration/layout select English (US)' | sudo debconf-set-selections
echo 'keyboard-configuration keyboard-configuration/layoutcode select us' | sudo debconf-set-selections

#----------------------------------------------
# 1. SYSTEM UPDATE
#----------------------------------------------
echo ""
echo "📦 [1/7] Updating system packages..."
sudo apt-get update -qq

#----------------------------------------------
# 2. INSTALL DESKTOP ENVIRONMENT (XFCE)
#----------------------------------------------
echo ""
echo "🖥️ [2/7] Installing XFCE Desktop Environment..."
sudo apt-get install -y -qq \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    dbus-x11

#----------------------------------------------
# 3. INSTALL & CONFIGURE XRDP
#----------------------------------------------
echo ""
echo "🔌 [3/7] Installing and configuring XRDP..."
sudo apt-get install -y -qq xrdp

# Configure XRDP for XFCE
echo "xfce4-session" > ~/.xsession
chmod +x ~/.xsession

# Fix Xwrapper permissions for containers
if [ -f /etc/X11/Xwrapper.config ]; then
    sudo sed -i 's/allowed_users=console/allowed_users=anybody/g' /etc/X11/Xwrapper.config
else
    echo "allowed_users=anybody" | sudo tee /etc/X11/Xwrapper.config
fi

# Set user password for RDP login
echo "codespace:vscode" | sudo chpasswd 2>/dev/null || true
echo "vscode:vscode" | sudo chpasswd 2>/dev/null || true

# Start XRDP service
sudo service xrdp restart

#----------------------------------------------
# 4. INSTALL FIREFOX (Mozilla PPA - not Snap)
#----------------------------------------------
echo ""
echo "🦊 [4/7] Installing Firefox from Mozilla PPA..."

# Add Mozilla PPA
sudo add-apt-repository -y ppa:mozillateam/ppa

# Prioritize PPA over Snap
echo 'Package: *
Pin: release o=LP-PPA-mozillateam
Pin-Priority: 1001' | sudo tee /etc/apt/preferences.d/mozilla-firefox

sudo apt-get update -qq
sudo apt-get install -y -qq firefox

#----------------------------------------------
# 5. INSTALL GOOGLE CHROME (Container-safe)
#----------------------------------------------
echo ""
echo "🌐 [5/7] Installing Google Chrome..."

wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/chrome.deb
sudo dpkg -i /tmp/chrome.deb || sudo apt-get install -f -y -qq
rm /tmp/chrome.deb

# Create container-safe launcher
cat > ~/chrome-launcher.sh << 'CHROME_EOF'
#!/bin/bash
google-chrome-stable --no-sandbox --disable-gpu --disable-software-rasterizer --disable-dev-shm-usage "$@"
CHROME_EOF
chmod +x ~/chrome-launcher.sh

# Create desktop shortcut
mkdir -p ~/.local/share/applications
cat > ~/.local/share/applications/chrome-container.desktop << 'DESKTOP_EOF'
[Desktop Entry]
Version=1.0
Name=Google Chrome
Comment=Access the Internet (Container Safe)
Exec=/home/codespace/chrome-launcher.sh %U
Terminal=false
Icon=google-chrome
Type=Application
Categories=Network;WebBrowser;
DESKTOP_EOF

#----------------------------------------------
# 6. INSTALL VS CODE
#----------------------------------------------
echo ""
echo "📝 [6/7] Installing VS Code..."

# Add Microsoft repository
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /tmp/packages.microsoft.gpg
sudo install -D -o root -g root -m 644 /tmp/packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg
echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list

sudo apt-get update -qq
sudo apt-get install -y -qq code

#----------------------------------------------
# 7. INSTALL GEMINI CLI
#----------------------------------------------
echo ""
echo "🤖 [7/7] Installing Gemini CLI..."

# Ensure Node.js 20+ is available
if ! command -v node &> /dev/null || [[ $(node -v | cut -d. -f1 | tr -d 'v') -lt 20 ]]; then
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt-get install -y -qq nodejs
fi

# Install Gemini CLI
sudo npm install -g @google/gemini-cli --force 2>/dev/null || true

#----------------------------------------------
# CLEANUP
#----------------------------------------------
echo ""
echo "🧹 Cleaning up..."
sudo apt-get autoremove -y -qq
sudo apt-get clean

#----------------------------------------------
# SUMMARY
#----------------------------------------------
echo ""
echo "=============================================="
echo "✅ SETUP COMPLETE!"
echo "=============================================="
echo ""
echo "📋 INSTALLED TOOLS:"
echo "   • Firefox:      firefox"
echo "   • Chrome:       ~/chrome-launcher.sh"
echo "   • VS Code:      code"
echo "   • Gemini CLI:   gemini"
echo ""
echo "🔐 RDP CREDENTIALS:"
echo "   • Address:      localhost:3390 (after port forward)"
echo "   • Username:     codespace (or vscode)"
echo "   • Password:     vscode"
echo ""
echo "⚠️  ANTIGRAVITY IDE:"
echo "   Download manually from https://antigravity.google"
echo "   Then run: sudo dpkg -i antigravity*.deb"
echo ""
echo "=============================================="
