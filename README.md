# 🚀 Dev Workstation

A fully configured Ubuntu development environment with graphical desktop (RDP), browsers, and development tools.

## 📦 What's Included

| Tool | Description | Command |
|------|-------------|---------|
| **XFCE Desktop** | Lightweight desktop environment | Via RDP |
| **XRDP** | Remote Desktop Protocol server | Port 3389 |
| **Firefox** | Web browser (Mozilla PPA) | `firefox` |
| **Google Chrome** | Web browser (container-safe) | `~/chrome-launcher.sh` |
| **VS Code** | Code editor | `code` |
| **Gemini CLI** | Google AI CLI tool | `gemini` |

## 🔧 Quick Start

### 1. Connect via RDP

After the Codespace is ready, forward the RDP port:

```bash
gh codespace ports forward 3389:3390 -c <codespace-name>
```

Then connect with your RDP client:
- **Address:** `localhost:3390`
- **Username:** `codespace` or `vscode`
- **Password:** `vscode`

### 2. Run Browsers

```bash
# Firefox
firefox

# Chrome (container-safe)
~/chrome-launcher.sh
```

### 3. Install Antigravity IDE (Manual)

1. Open Firefox: `firefox https://antigravity.google`
2. Download the Linux installer
3. Install: `sudo dpkg -i ~/Downloads/antigravity*.deb`

## ⚙️ Configuration

### RDP Settings
- Port: 3389
- Desktop: XFCE4
- User: codespace/vscode

### Chrome Container Flags
The Chrome launcher includes these flags for container compatibility:
- `--no-sandbox`
- `--disable-gpu`
- `--disable-software-rasterizer`
- `--disable-dev-shm-usage`

## 📋 System Requirements

- GitHub Codespace: 4-core / 32GB RAM recommended
- OS: Ubuntu 24.04 LTS

## 🆘 Troubleshooting

### Chrome crashes immediately
Use the launcher script: `~/chrome-launcher.sh`

### RDP connection refused
Restart XRDP: `sudo service xrdp restart`

### Firefox not starting
Check if installed from PPA: `apt policy firefox`
