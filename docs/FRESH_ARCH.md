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

That adds Docker, DBeaver, fnm, and the CLI tools. Enable Docker and initialize
your Node version separately if you use them. Choose your browser, editor, and
any AUR apps independently.
