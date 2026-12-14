# Scripts PowerShell

Scripts `.ps1` pour Windows (PowerShell 5.1 et 7+).

## Index

| Script | Description | OS |
|---|---|---|
| [disk-usage.ps1](disk-usage.ps1) | Usage disque par dossier, trié, avec limite de profondeur | Windows |
| [cleanup-temp.ps1](cleanup-temp.ps1) | Liste/supprime les fichiers temporaires anciens (mode `-DryRun` par défaut) | Windows |

## Exécution

```powershell
# Politique d'exécution (une fois par utilisateur)
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

# Lancer un script
.\disk-usage.ps1
```
