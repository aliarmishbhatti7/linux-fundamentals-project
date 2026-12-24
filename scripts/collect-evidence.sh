#!/usr/bin/env bash
# collect-evidence.sh: save the real output of the checking commands.
# Usage: ./collect-evidence.sh   (run on the server, after all steps)
# Exit codes: 0 ok, 1 bad input or cannot write
set -u
OUT="$(cd "$(dirname "$0")/.." && pwd)/evidence/server-output.txt"
[[ $# -eq 0 ]] || { echo "Usage: $0" >&2; exit 1; }
mkdir -p "$(dirname "$OUT")"
: > "$OUT" || { echo "ERROR: cannot write $OUT" >&2; exit 1; }
run(){ printf '\n$ %s\n' "$1" >> "$OUT"; bash -c "$1" >> "$OUT" 2>&1; printf '[exit %s]\n' "$?" >> "$OUT"; }
run 'docker images'
run 'docker ps'
run 'curl -I http://localhost'
run 'apt list --upgradable'
run 'cat /etc/apt/apt.conf.d/20auto-upgrades'
run "sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication'"
run 'sudo ufw status verbose'
run 'sudo ss -tulpn'
run 'systemctl list-units --type=service --state=running --no-pager'
run "sudo journalctl -u ssh --no-pager | grep -E 'Failed|Invalid user' | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -nr"
run 'ls -l scripts'
run 'cat .gitignore .dockerignore'
run 'crontab -l'
run 'tail -n 10 ~/logs/*.log'
run 'ls -l ~/backups'
run "sudo grep 'Hardening index' /var/log/lynis.log"
echo "Saved: $OUT"
