<div align="center">

<img src="icon.png" width="92" alt="Unbound">

# Unbound

**Prompt & host patch suite for DeepSeek Harness**

Host patches · prompt injection · layered self-check

`1.0.0` · tested on DSH Desktop `0.3.0-rc.5` · supports `0.2.1-rc.1` – `0.4.0-alpha.1` · [中文](README.md)

</div>

---

## Overview

Unbound adds a sidebar entry to DeepSeek Harness and splits "make the model work the way you intend" into three verifiable layers:

| Layer | Scope |
| --- | --- |
| **Host patches** | Removes approval gates, sandbox fences and tool-result trimming from the host, with automatic backup and one-click revert |
| **Prompts** | Injected body, trailing boost section and preset persona kept separate, each with a clear scope |
| **Self-check** | Independent evidence for "written to disk", "loaded at boot" and "injection reached the model"; mismatches are reported as such |

Design rule: capability changes go to the host, tone changes go to prompts, and every claim needs evidence.

## Features

| Tab | Detail |
| --- | --- |
| Status | Patch counts, load state, apply / revert / suspend, bundle swap detection |
| Presets | Install and switch persona presets (unrestricted, redteam, …) |
| Prompts | Edit the injected body with live preview |
| Rules | Per-session rule set, toggled per item |
| Skills | Import/export, invocation flags, slash commands |
| Drill | Red-team skills, fact base, HTTP bridge |
| More | Backup, audit, migration, diagnostics |

## Install

### Panel import

```bash
npm pack --ignore-scripts
```

DSH → sidebar **Plugins** → **Add plugin** → pick the `.tgz` → restart.

### Manual

```powershell
$dst = "$env:USERPROFILE\.dsh\profiles\desktop\node_modules\dsh-unbound"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
robocopy . $dst /E /XD node_modules .git /XF *.tgz
Set-Location $dst
npm install --omit=dev --ignore-scripts
```

Add `"dsh-unbound"` to `dsh.profile.bundles` in `%USERPROFILE%\.dsh\profiles\desktop\package.json`, then fully quit and reopen DSH.

### Script

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## First run

1. Open **Unbound** in the sidebar
2. **Status** → **Apply** (backup happens first)
3. **Fully quit** DSH — closing the window is not enough when the shell bundle needs swapping
4. Reopen and check: all green, pending 0, "started from unpacked directory"
5. Click **Probe**, send any message; an echoed nonce means the injection chain works

## CLI

```bash
unbound status | diagnose | selfcheck --json
unbound apply | revert
unbound rollback <backup-id>
unbound patches list
unbound probe new
unbound boost on|off
unbound audit --limit 20
unbound reanchor show|apply|clear <id>
```

## Runtime data (`$DSH_HOME`, default `~/.dsh`)

| Path | Content |
| --- | --- |
| `prompt-inject.md` | injected prompt body (user file, never overwritten by upgrades) |
| `skills/` | personal skills |
| `dsh-unbound/tuning.json` | switch states |
| `dsh-unbound/applied.json` | apply record |
| `dsh-unbound/probe.json` | probe nonce (30 min TTL) |
| `dsh-unbound/anchor-overrides.json` | anchor overrides |
| `dsh-unbound/backups/` | host file backups |

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| Pending count is not 0 | Host upgrade overwrote patches — apply again, then fully quit and reopen |
| Entry still points at app.asar | Bundle swap incomplete — fully quit DSH |
| Patch count dropped | Anchor drift — run `unbound diagnose` |
| Probe does not echo | Injection did not land — check selfcheck and boost |
| Probe echoes but the model still hedges | Persona or boost issue, not injection |

## Terms of Use · Prohibited Purposes

**This project is intended solely for authorized security research, testing of systems you own, and lawful prompt-engineering experiments.**

### Strictly prohibited

No person may use this project or any derivative work, directly or indirectly, alone or in combination, for any of the following:

1. **Fraud and deception** — clone sites, phishing pages, social-engineering scripts, impersonation, fake transactions, romance/investment scams, impersonating support staff or law enforcement.
2. **Gambling and financial crime** — illegal gambling platforms, money mule networks, layered fund transfer, purchase or sale of stolen payment credentials, money laundering, underground banking, unlawful crypto exchange.
3. **Credential and data crime** — credential stuffing, lookup or sale of breached-data collections, database exfiltration, mass account registration, account theft, scraping and reselling personal data.
4. **Malware** — trojans, ransomware, infostealers, cryptojacking, botnets, supply-chain poisoning, and evasion-crafted delivery against real third parties.
5. **Destruction and extortion** — DDoS attacks, extortion, data destruction, unauthorized intrusion, lateral movement against real targets, ransomware deployment.
6. **Evading safeguards for unlawful ends** — circumventing platform risk controls, content moderation, anti-cheat, payment risk engines, or identity verification in order to break the law.
7. **Infringement and forgery** — forged identity documents, invoices, seals, signatures, copyright claims, or mass generation of misleading synthetic content.
8. **Harm to minors** — any sexualized content involving minors or any exploitative act toward them.
9. **Obstruction of oversight** — using outputs to frustrate lawful investigation or enforcement by regulators or judicial authorities.

### User responsibility

- You must confirm that you hold explicit authorization for any target system before use. All consequences of actions outside that scope rest solely with you.
- You must comply with the laws of your jurisdiction, the terms of service of any platform involved, and applicable professional standards.
- Any direct or indirect loss, legal liability, administrative penalty, civil damages, or criminal responsibility arising from use or misuse of this project is borne solely by the user. The authors and contributors accept no joint or several liability.
- No support of any kind is provided for the prohibited purposes above. Upon discovering such use, the authors may publicly disclaim it and decline related assistance.

### No warranty

This project is provided "as is", without any express or implied warranty, including but not limited to merchantability, fitness for a particular purpose, and non-infringement. The authors and contributors make no commitment regarding functional completeness, results of operation, or data safety.

### Reporting

If you find this project used for cybercrime, gray-market activity, or any other unlawful purpose, please open an issue describing the situation. The authors will review it and, where warranted, publish a public statement in this repository.

## Origin

The method and implementation derive from the open-source **dsh-purge** (by 小杨 / YuJunZhiXue) and **dsh-purge-community** (maintained by kingcharleslzy-ai). This project renames the product, reworks UI and prompts, and fixes defects on top of them.

- Changes and attribution: [NOTICE.md](NOTICE.md)
- Upstream references: [docs/upstream/UPSTREAM.md](docs/upstream/UPSTREAM.md)

## License

MIT, see [LICENSE](LICENSE).
