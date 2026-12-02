# Automate Windows Defender health verification through Unity

This read-only use case verifies WinRM connectivity and reports Microsoft Defender health on selected Windows VMs through Unity.

It does not install Defender, change policies, enable protection, update signatures, or restart services.

## Files

| File | Purpose |
|---|---|
| `check-windows-connectivity.yml` | Validates WinRM connectivity and authentication with `win_ping` |
| `check-windows-defender-health.yml` | Collects Defender service, protection, running-mode, and signature information |
| `Check-WindowsDefenderHealth.ps1` | Standalone PowerShell reference for direct testing on a Windows VM |

## Health classification

| Result | Meaning |
|---|---|
| `HEALTHY` | `WinDefend` is running, antivirus is enabled, and real-time protection is enabled |
| `NEEDS_ATTENTION` | Defender exists, but one or more required health conditions are not satisfied |
| `NOT_INSTALLED` | The `WinDefend` service was not found |
| Failed Ansible task / `CHECK_FAILED` | Defender information could not be collected reliably |

`NEEDS_ATTENTION` is an investigation result, not an automatic remediation instruction. Review policy, platform, tamper protection, passive mode, and any approved third-party antivirus before changing Defender.

## Workflow

1. Unity connects to the selected Windows VM over WinRM.
2. The connectivity playbook must return `pong`.
3. The health playbook checks for the `WinDefend` service.
4. If present, it calls `Get-MpComputerStatus`.
5. The final JSON report is displayed in Unity.
6. Collection errors fail the Ansible task instead of being presented as healthy data.

## Expected healthy output

```text
Windows connectivity successful: pong
Result: HEALTHY
ServiceStatus: Running
AntivirusEnabled: true
RealTimeProtectionEnabled: true
```

The report also includes the Windows computer name, Defender running mode, signature version, and signature update time.

## Unity execution order

Run the connectivity check first:

```bash
ansible-playbook check-windows-connectivity.yml
```

Then run the Defender health check:

```bash
ansible-playbook check-windows-defender-health.yml
```

The Windows host address and credentials should come from Unity inventory or protected runtime inputs. Do not commit them to Git.

## Direct PowerShell reference

Open an elevated PowerShell session on a Windows test VM and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Check-WindowsDefenderHealth.ps1
```

The script exits with code `1` if health information cannot be collected. `NOT_INSTALLED` and `NEEDS_ATTENTION` remain readable investigation outcomes.

## Acceptance criteria

- WinRM connectivity returns `pong`.
- Defender results are readable for the selected VM.
- `HEALTHY` requires the service running, antivirus enabled, and real-time protection enabled.
- A missing service reports `NOT_INSTALLED`.
- Collection errors fail visibly.
- Validation is performed on an approved Windows lab VM.
- No Defender configuration is changed.
