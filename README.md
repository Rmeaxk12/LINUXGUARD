# MAKIBA LinuxGuard

**Linux Security Auditing & Hardening Intelligence**  
Version: 1.0.0  
License: MIT

MAKIBA LinuxGuard is a Bash-based Linux security auditing utility. It collects local system evidence, checks selected security configuration areas, and generates TXT, JSON, and HTML reports.

## Safety model

- Auditing is read-only by default.
- LinuxGuard does not exploit systems, scan external targets, install packages, change firewall rules, edit SSH configuration, or disable services.
- Hardening is provided as manual guidance only.
- Some checks need elevated read permissions to see all system details. Run without `sudo` first; use elevated privileges only when needed and appropriate.
- A finding is an indicator for review, not proof of compromise or a complete compliance verdict.

## Supported systems

Designed for Linux distributions that provide Bash and common userland utilities. Distribution detection reads `/etc/os-release`; package-manager recognition includes APT, DNF, YUM, Pacman, Zypper, and APK. Some checks are conditional on utilities such as `ss`, `journalctl`, `ufw`, `firewall-cmd`, `nft`, `sshd`, `sha256sum`, and `find`.

The tool degrades gracefully when optional utilities are missing. It does not guarantee full feature parity on every distribution.

## Requirements

- Bash 4. Bash 5+ recommended.
- Linux with `/etc/os-release` recommended.
- Standard utilities: `awk`, `sed`, `grep`, `find`, `date`, `hostname`.
- Optional: `ss`, `journalctl`, `sshd`, `ufw`, `firewall-cmd`, `nft`, `sha256sum` or `shasum`, `python3` for JSON test validation.

## Quick start

```bash
unzip makiba-linuxguard-v1.0.0.zip
cd makiba-linuxguard
chmod +x linuxguard.sh install.sh uninstall.sh tests/run.sh
./linuxguard.sh
```

Run a complete audit:

```bash
./linuxguard.sh --audit
```

Other commands:

```bash
./linuxguard.sh --system
./linuxguard.sh --users
./linuxguard.sh --ssh
./linuxguard.sh --firewall
./linuxguard.sh --services
./linuxguard.sh --packages
./linuxguard.sh --logs
./linuxguard.sh --help
```

## Interactive menu

```text
[1] Full security audit
[2] System information
[3] User and privilege audit
[4] SSH configuration audit
[5] Firewall audit
[6] Service exposure audit
[7] Package update audit
[8] Authentication log review
[9] File integrity baseline / verification
[10] View findings and recommendations
[11] Generate reports
[12] Hardening guidance
[0] Exit
```

## Installation

Install to `/usr/local` (requires permission to write there):

```bash
sudo ./install.sh
linuxguard --audit
```

Custom prefix:

```bash
sudo PREFIX=/opt ./install.sh
```

Uninstall:

```bash
sudo ./uninstall.sh
```

## File integrity

From the menu choose option 9, then create a baseline for paths you are authorized to monitor. Example paths:

```text
/etc/ssh /etc/passwd /etc/group
```

Verify the most recently created baseline later. Store a trusted copy of important baselines separately; a local attacker with write access could alter both files and baseline.

## Output

- `output/*.txt` - readable report
- `output/*.json` - machine-readable report
- `output/*.html` - standalone HTML report
- `logs/linuxguard.log` - audit activity log
- `data/baselines/*.sha256` - file integrity baselines

The report directory is inside the project by default. Protect reports because they may contain usernames, service details, and configuration information.

## Testing

Run:

```bash
bash tests/run.sh
```

Optional syntax validation:

```bash
find . -type f -name '*.sh' -print0 | while IFS= read -r -d '' f; do
  bash -n "$f" || exit 1
done
```

If ShellCheck is installed:

```bash
shellcheck linuxguard.sh install.sh uninstall.sh core/*.sh modules/*.sh reports/*.sh tests/*.sh
```

## Known limitations

- Package audit identifies the package manager but does not refresh repositories or calculate pending security updates.
- Log checks use simple keyword counts and may miss events or include benign matches.
- SSH configuration parsing is best-effort; `sshd -T` is preferred when available.
- Firewall status depends on available frontends; multiple simultaneous firewall managers require manual interpretation.
- Service inventory is informational and does not determine whether a service is malicious.
- Integrity baselines cover regular files only and do not capture every metadata attribute.
- The current version is a practical baseline, not a replacement for a full compliance scanner or professional security assessment.

## Contributing

Keep checks read-only, explain limitations, quote variables, handle missing commands, and include tests for new behavior. Do not add automatic system-changing behavior without a separate, explicit and reviewed design.

## License

MIT. See [LICENSE](LICENSE).
