#!/bin/bash
# Phoenix Environment Bootstrap v3.0 - No-Build Edition
# Optimized for: 2012 MacBook Pro A1278 (Intel Core i5, 8GB RAM)
# Works on: macOS Catalina 10.15+ and Linux (Ubuntu/Debian/Fedora)

set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Phoenix Dev Environment (No-Build)${NC}"
echo -e "${GREEN}========================================${NC}"

# Detect OS
OS="$(uname -s)"
case "${OS}" in
    Linux*)     MACHINE=Linux;;
    Darwin*)    MACHINE=Mac;;
    *)          echo -e "${RED}Unsupported OS: ${OS}${NC}"; exit 1;;
esac
echo -e "${GREEN}Detected: ${MACHINE}${NC}"

# ============================================
# STEP 1: Install System Dependencies
# ============================================
if [ "$MACHINE" = "Mac" ]; then
    echo -e "${YELLOW}Installing Xcode Command Line Tools...${NC}"
    if ! xcode-select -p &>/dev/null; then
        xcode-select --install
        echo -e "${YELLOW}Press any key after installation completes...${NC}"
        read -n 1 -s
    else
        echo -e "${GREEN}✓ Xcode CLI tools found${NC}"
    fi
else
    # Linux
    echo -e "${YELLOW}Installing build essentials...${NC}"
    if command -v apt &>/dev/null; then
        sudo apt update
        sudo apt install -y build-essential curl wget git
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y gcc make curl wget git
    elif command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm base-devel curl wget git
    fi
fi

# ============================================
# STEP 2: Install Package Manager
# ============================================
if [ "$MACHINE" = "Mac" ]; then
    echo -e "${YELLOW}Installing Homebrew...${NC}"
    if ! command -v brew &>/dev/null; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        echo -e "${GREEN}✓ Homebrew found${NC}"
    fi
    # Install tools via Homebrew (pre-compiled binaries)
    echo -e "${YELLOW}Installing Node.js via Homebrew...${NC}"
    brew install node git wget
else
    # Linux: Install Node via NodeSource (pre-compiled)
    echo -e "${YELLOW}Installing Node.js via NodeSource...${NC}"
    if ! command -v node &>/dev/null; then
        curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
        sudo apt install -y nodejs git
    fi
fi

# ============================================
# STEP 3: Install VS Code
# ============================================
if [ "$MACHINE" = "Mac" ]; then
    echo -e "${YELLOW}Installing VS Code...${NC}"
    if ! command -v code &>/dev/null; then
        brew install --cask visual-studio-code
    else
        echo -e "${GREEN}✓ VS Code found${NC}"
    fi
else
    # Linux
    echo -e "${YELLOW}Installing VS Code...${NC}"
    if ! command -v code &>/dev/null; then
        if command -v apt &>/dev/null; then
            wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
            sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
            sudo sh -c 'echo "deb [arch=amd64] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
            sudo apt update
            sudo apt install -y code
            rm packages.microsoft.gpg
        elif command -v dnf &>/dev/null; then
            sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
            sudo sh -c 'echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" > /etc/yum.repos.d/vscode.repo'
            sudo dnf install -y code
        fi
    fi
fi

# ============================================
# STEP 4: Install Dev Containers Extension
# ============================================
echo -e "${YELLOW}Installing Dev Containers extension...${NC}"
code --install-extension ms-vscode-remote.remote-containers --force 2>/dev/null || echo "Install manually if this fails"

# ============================================
# STEP 5: Create the Hello World Project
# ============================================
echo -e "${YELLOW}Creating Hello World project...${NC}"
mkdir -p ~/projects/hello-web
cd ~/projects/hello-web

# Create .devcontainer folder and config
mkdir -p .devcontainer
cat > .devcontainer/devcontainer.json <<'EOF'
{
  "name": "Hello Phoenix",
  "image": "mcr.microsoft.com/devcontainers/javascript-node:18",
  "postCreateCommand": "npm install",
  "forwardPorts": [3000],
  "customizations": {
    "vscode": {
      "extensions": [
        "dbaeumer.vscode-eslint",
        "esbenp.prettier-vscode"
      ]
    }
  }
}
EOF

# Create package.json
cat > package.json <<'EOF'
{
  "name": "hello-phoenix",
  "version": "1.0.0",
  "description": "Hello World with Hybrid Dev Container",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "express": "^4.18.2"
  },
  "devDependencies": {
    "nodemon": "^3.0.0"
  }
}
EOF

# Create server.js
cat > server.js <<'EOF'
const express = require('express');
const app = express();
const port = 3000;

app.get('/', (req, res) => {
  res.send(`
    <html>
      <head>
        <title>Hello Phoenix!</title>
        <style>
          body { font-family: Arial; text-align: center; padding: 50px; background: #f0f4f8; }
          h1 { color: #2d3748; }
          .info { background: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        </style>
      </head>
      <body>
        <div class="info">
          <h1>🚀 Hello from Phoenix!</h1>
          <p>Running on: ${process.platform} (${process.arch})</p>
          <p>Node version: ${process.version}</p>
          <p>Container: ${process.env.CONTAINER ? '✅ Yes' : '❌ No'}</p>
        </div>
      </body>
    </html>
  `);
});

app.listen(port, () => {
  console.log(`🔥 Phoenix server running at http://localhost:${port}`);
  console.log(`📦 Platform: ${process.platform}`);
});
EOF

# Install dependencies (just downloads, no builds)
echo -e "${YELLOW}Installing npm packages...${NC}"
npm install --no-audit --no-fund

# ============================================
# STEP 6: Create Helper Scripts
# ============================================
echo -e "${YELLOW}Creating helper scripts...${NC}"

# Start script
cat > ~/start-phoenix.sh <<'EOF'
#!/bin/bash
cd ~/projects/hello-web
code .
echo ""
echo "========================================="
echo "  VS Code is now open!"
echo "  Press F1 and type:"
echo "  'Dev Containers: Reopen in Container'"
echo "========================================="
EOF
chmod +x ~/start-phoenix.sh

# Quick status script
cat > ~/phoenix-status.sh <<'EOF'
#!/bin/bash
echo "========================================="
echo "  Phoenix Environment Status"
echo "========================================="
echo "Node version: $(node -v 2>/dev/null || echo 'Not installed')"
echo "npm version: $(npm -v 2>/dev/null || echo 'Not installed')"
echo "VS Code: $(code --version 2>/dev/null | head -1 || echo 'Not installed')"
echo "Project: ~/projects/hello-web"
echo ""
echo "To start: ~/start-phoenix.sh"
echo "========================================="
EOF
chmod +x ~/phoenix-status.sh

# ============================================
# STEP 7: Create Manifest and Git Repo
# ============================================
echo -e "${YELLOW}Creating manifest and Git repository...${NC}"

# Create manifest file
cat > ~/phoenix-env/dev.toml <<'EOF'
[global]
name = "Phoenix Dev Environment"
version = "3.0.0"
created = "2026-07-09"

[system]
os = ["macos", "linux"]
arch = ["x86_64", "arm64"]

[packages]
node = "18.x"
git = "latest"
vscode = "latest"

[project]
name = "hello-web"
path = "~/projects/hello-web"
container = "mcr.microsoft.com/devcontainers/javascript-node:18"
start_command = "npm start"
EOF

# Initialize Git repository
cd ~/phoenix-env
git init
git add .
git commit -m "Initial Phoenix Dev Environment (No-Build v3.0)"

# ============================================
# FINAL SUMMARY
# ============================================
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✅ Bootstrap Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${GREEN}📦 What was installed:${NC}"
echo "  • Xcode Command Line Tools (macOS) / build-essential (Linux)"
echo "  • Homebrew (macOS) / NodeSource (Linux)"
echo "  • Node.js 18.x (pre-compiled)"
echo "  • VS Code (pre-compiled)"
echo "  • Dev Containers extension"
echo "  • Express.js Hello World app"
echo ""
echo -e "${YELLOW}📋 Next steps:${NC}"
echo "1. Start your project:"
echo "   ~/start-phoenix.sh"
echo ""
echo "2. In VS Code, press F1 and select:"
echo "   'Dev Containers: Reopen in Container'"
echo ""
echo "3. Once the container builds, run your app:"
echo "   npm start"
echo ""
echo "4. Open http://localhost:3000 in your browser"
echo ""
echo -e "${YELLOW}📊 Check status anytime:${NC}"
echo "   ~/phoenix-status.sh"
echo ""
echo -e "${GREEN}⏱️  Total time: ~5-8 minutes (no compiling!)${NC}"
echo -e "${GREEN}========================================${NC}"
