<#
.SYNOPSIS
    Usage disque par sous-dossier, trié du plus gros au plus léger.

.DESCRIPTION
    Affiche la taille de chaque sous-dossier du chemin cible.

.PARAMETER Path
    Dossier à analyser. Par défaut : le dossier courant.

.PARAMETER Depth
    Profondeur maximale de sous-dossiers (1 par défaut).

.EXAMPLE
    .\disk-usage.ps1
.EXAMPLE
    .\disk-usage.ps1 -Path C:\Users -Depth 2
#>
[CmdletBinding()]
param(
    [string]$Path = ".",
    [int]$Depth = 1
)

if (-not (Test-Path $Path -PathType Container)) {
    Write-Error "'$Path' n'est pas un dossier."
    exit 1
}

$base = (Resolve-Path $Path).Path

Get-ChildItem -Path $base -Directory | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue |
             Measure-Object -Property Length -Sum).Sum
    if ($null -eq $size) { $size = 0 }   # dossier vide : Sum vaut $null (compatible PS 5.1)
    [PSCustomObject]@{
        Dossier = $_.FullName
        TailleMB = [math]::Round($size / 1MB, 2)
    }
} | Sort-Object TailleMB -Descending | Format-Table -AutoSize
