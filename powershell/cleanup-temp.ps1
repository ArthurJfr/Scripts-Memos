<#
.SYNOPSIS
    Liste (ou supprime avec -Apply) les fichiers temporaires plus vieux que N jours.

.DESCRIPTION
    Par défaut : DRY-RUN. Rien n'est supprimé sans -Apply.

.PARAMETER Path
    Dossier à nettoyer. Par défaut : $env:TEMP.

.PARAMETER Days
    Ancienneté minimale en jours (7 par défaut).

.PARAMETER Apply
    Supprime réellement les fichiers trouvés.

.EXAMPLE
    .\cleanup-temp.ps1
.EXAMPLE
    .\cleanup-temp.ps1 -Apply -Days 30
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Path = $env:TEMP,
    [int]$Days = 7,
    [switch]$Apply
)

if (-not (Test-Path $Path -PathType Container)) {
    Write-Error "'$Path' n'est pas un dossier."
    exit 1
}

$threshold = (Get-Date).AddDays(-$Days)
$files = Get-ChildItem -Path $Path -File -Recurse -ErrorAction SilentlyContinue |
         Where-Object LastWriteTime -lt $threshold

if (-not $files) {
    Write-Host "Aucun fichier de plus de $Days jours dans $Path."
    exit 0
}

$total = ($files | Measure-Object Length -Sum).Sum / 1MB

foreach ($f in $files) {
    if ($Apply -and $PSCmdlet.ShouldProcess($f.FullName, "Supprimer")) {
        Remove-Item $f.FullName -Force
        Write-Verbose "Supprimé : $($f.FullName)"
    } else {
        "{0,10:N2} MB  {1}" -f ($f.Length / 1MB), $f.FullName
    }
}

$action = if ($Apply) { "Supprimés" } else { "Trouvés (dry-run)" }
Write-Host "`n$action : $($files.Count) fichiers, $([math]::Round($total, 2)) MB"
