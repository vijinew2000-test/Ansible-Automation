# Windows automation use cases

Windows use cases connect through WinRM and use Ansible Windows modules or controlled PowerShell for investigation and automation.

## Current use cases

- [Windows Defender health verification](windows-defender-health-verification/README.md) — validates WinRM connectivity and reports Defender service, protection, running-mode, and signature health without changing configuration.

Keep Windows credentials in Unity inventory, Ansible Vault, or an approved secret manager. Do not commit passwords to Git.
