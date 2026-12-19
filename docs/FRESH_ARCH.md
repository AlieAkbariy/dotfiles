# Fresh Arch setup

Install a bootable Arch Linux system, create a regular user with sudo access,
and connect to the network. The dotfiles are hardware-independent. Install
the appropriate graphics driver, firmware, and microcode for your machine.

From the login TTY as your regular user:

```bash
sudo pacman -Syu --needed chezmoi git
chezmoi init --apply git@github.com:AlieAkbariy/dotfiles.git
startx
```

Use the HTTPS form of the repository URL if this machine lacks your GitHub SSH
key. On a new machine using NetworkManager, enable its service and optionally
Bluetooth. If another network service is already in use, switch to
NetworkManager before starting its service.

```bash
sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
```

To add the developer packages used by this setup:

```bash
cd "$(chezmoi source-path)"
./tools/install-arch-packages.sh --dev
```

That adds Docker, DBeaver, fnm, and the CLI tools. Docker starts on demand.

```bash
~/.local/bin/docker-up
~/.local/bin/docker-down
```

These commands use the system Docker socket. With sudo, Docker can be started
without enabling it at boot. Your user needs access to the local Docker
socket to work with containers. On an existing machine, run `docker-down`
once to turn off Docker startup.

To bring your projects to another machine, copy their Compose files, local
environment files, and any required data privately. Create the containers
once with `docker compose create` from each project. After that,
`docker-up` starts existing containers in their recorded dependency order and waits for
required health checks.

Initialize your Node version separately if you use fnm.

## Workstation apps

The desktop bootstrap includes Yazi. Install the rest of the workstation
apps on a machine where you want them by running this from the chezmoi source
checkout:

```bash
cd "$(chezmoi source-path)"
./tools/install-workstation-apps.sh
```

The installer uses Paru for DBeaver, Telegram Desktop, Microsoft VS Code,
Postman, and MongoDB Compass. Compass uses MongoDB’s prebuilt x86-64 package
and its published release checksum. The ChatGPT desktop app uses the
[signed OpenAI Arch installer](https://learn.chatgpt.com/docs/linux/linux-app#install-on-arch-linux).
