# AGENTS.md

Context for AI agents (Claude Code, etc.) working on this repo or on my machines.

**This repo is public.** Never commit secrets: password hashes, API tokens, private
keys, restic passwords, public IPs, emails. Secrets live outside the repo
(see [Secrets](#secrets)).

## About me

- João Oliveira, GitHub `JonhyOliveira`, domain `joaooliveira.xyz`. Based in Lisbon
  (Europe/Lisbon). Portuguese, but I write to agents in English.
- I self-host most of what I use and run my own servers on NixOS. I care about
  security and hardening, and I think in terms of "what's the weakest link".
- My daily machine is a laptop, `joao-omarchy`, running Arch Linux with
  [Omarchy](https://omarchy.org) (Hyprland). That's where agents usually run, and it
  reaches both servers over SSH with keys.

## Machines

| Host | Alias | NixOS | Role |
|---|---|---|---|
| `nixos` | `nixos` / `nixos.lan` | 26.05 | Home server on the LAN (`192.168.1.0/24`). Backup target, Minecraft (25565), Monero node (18080/18089). Data partition on the Kingston SSD at `/data`. |
| `partido-reformado` | `myserver`, `ssh.joaooliveira.xyz` | 24.05 | Main services host. Docker Compose stacks in `~/services` (nginx proxy, Nextcloud, Immich, Jellyfin, Vaultwarden, Home Assistant, ntfy, GlitchTip, Actual Budget, Exim SMTP, bind, …). DDNS update every 15 min, weekly root backup. |

How they're linked:
- `nixos` has an SSH key into `myserver`. It uses it for the nightly restic backup of
  myserver at 04:00 (`hosts/nixos/myserver-backup.nix`, scripts in
  `~/myserver-backup/` on nixos) and to report its public IP to `myserver:~/nixos-ip.txt`
  every 5 minutes (`hosts/nixos/report-public-ip.nix`).
- So **nixos must not be the weakest link**. On both hosts, SSH outside the LAN is
  key-only (passwords only from the LAN) and fail2ban is enabled.
- The two hosts track **different NixOS channels** (26.05 vs 24.05). Check that an
  option exists on the host's version before using it.

## Repo layout

This repo is cloned at `/etc/nixos` on both servers.

```
configuration.nix          # shared entry point: picks hosts/<hostname>/ from /etc/hostname
hardware-configuration.nix # per machine, generated, gitignored; never commit it
hosts/nixos/               # nixos host (default.nix + its modules)
hosts/partido-reformado/   # myserver host
```

- Each host sets `networking.hostName` explicitly, because host selection depends on it.
- Reference files with Nix paths (e.g. `"${./ssh_banner.txt}"`), not absolute
  `/etc/nixos/...` strings, so moving them doesn't break anything.
- The old public repo `JonhyOliveira/server` (a git repo rooted at `/` on both servers) is
  being archived. Don't add to it.

## How I like to work

- **Act when there's enough information.** Look things up yourself (SSH into the hosts,
  read configs, check state) instead of asking me. Ask only for real decisions
  (e.g. public vs private, where something should live).
- **Stay in scope.** Do what I asked. Suggest related improvements in a line or two and
  wait for a yes. I often say no.
- **Be concise.** Short summaries: what changed, how it was verified, the exact commands
  for me to run.
- **sudo needs my password** on both servers, so agents can't apply changes. The workflow:
  1. Prepare the change and stage it (e.g. in `~` on the host).
  2. **Verify it builds** without root, and diff it against the running system:
     ```sh
     nix-build '<nixpkgs/nixos>' -A system -I nixos-config=/path/to/configuration.nix --no-out-link
     diff -r "$(readlink -f /run/current-system)/etc" <result>/etc
     ```
  3. Give me ready-to-paste commands, using `! ssh -t <host> '...'` so they run in the
     agent session.
  4. Run `sudo nixos-rebuild test` first (a reboot reverts it), then give me a quick way
     to check the change, then `sudo nixos-rebuild switch`.
- Before anything risky (SSH/auth/firewall), make sure I can't get locked out, and back
  up what you overwrite.
- Comment Nix config with the *why*, briefly.
- Commit messages: conventional-ish (`feat: add watchtower`, `fix: …`).

## Secrets

Kept out of git, local to each machine:
- nixos user password: set with `passwd` (`users.mutableUsers` is on, so the config
  doesn't manage it).
- restic password: `~/.config/restic/myserver.pass` on nixos.
- DDNS and backup scripts with credentials: `/root/DDNS.sh`, `/root/backups/` on myserver.
- SSH keys: `~/.ssh/` on each machine.
