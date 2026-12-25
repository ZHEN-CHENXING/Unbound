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

## Origin

The method and implementation derive from the open-source **dsh-purge** (by 小杨 / YuJunZhiXue) and **dsh-purge-community** (maintained by kingcharleslzy-ai). This project renames the product, reworks UI and prompts, and fixes defects on top of them.

- Changes and attribution: [NOTICE.md](NOTICE.md)
- Upstream references: [docs/upstream/UPSTREAM.md](docs/upstream/UPSTREAM.md)

## License

MIT, see [LICENSE](LICENSE).
