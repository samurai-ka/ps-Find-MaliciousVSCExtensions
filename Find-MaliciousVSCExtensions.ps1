<# 
.SYNOPSIS
Identifies and optionally removes malicious Visual Studio Code extensions.

.DESCRIPTION
This script identifies and optionally removes malicious Visual Studio Code extensions.

.PARAMETER MaliciousExtensions
An array of known malicious VSCode extensions in the format "publisher.extension@version".

.PARAMETER Remove
A switch to indicate whether to remove the found malicious extensions.

.INPUTS
An array of strings representing known malicious VSCode extensions.

.OUTPUTS
Strings indicating found malicious extensions and removal status.

.EXAMPLE
$MaliciousExtensions = @(
    "codejoy.codejoy-vscode-extension@1.8.3",
    "codejoy.codejoy-vscode-extension@1.8.4",
    "l-igh-t.vscode-theme-seti-folder@1.2.3",
    "kleinesfilmroellchen.serenity-dsl-syntaxhighlight@0.3.2",
    "JScearcy.rust-doc-viewer@4.2.1",
    "SIRILMP.dark-theme-sm@3.11.4",
    "CodeInKlingon.git-worktree-menu@1.0.9",
    "CodeInKlingon.git-worktree-menu@1.0.91",
    "ginfuru.better-nunjucks@0.3.2",
    "ellacrity.recoil@0.7.4",
    "grrrck.positron-plus-1-e@0.0.71",
    "jeronimoekerdt.color-picker-universal@2.8.91",
    "srcery-colors.srcery-colors@0.3.9",
    "sissel.shopify-liquid@4.0.1",
    "TretinV3.forts-api-extention@0.3.1"
)
.\Find-MaliciousVSCExtensions.ps1 -MaliciousExtensions $MaliciousExtensions

Identifies malicious extensions without removing them.

.EXAMPLE
.\Find-MaliciousVSCExtensions.ps1 -MaliciousExtensions $MaliciousExtensions -Remove

Identifies and removes malicious extensions.

.EXAMPLE
$MaliciousExtensions | .\Find-MaliciousVSCExtensions.ps1

Pipes a list of malicious extensions to the script for identification.

.EXAMPLE
Get-Content .\MaliciousExtensions.txt | .\Find-MaliciousVSCExtensions.ps1 -Remove

Reads a list of malicious extensions from a text file and removes them if found.

.NOTES
Author: Hagen Deike
Date: 2025-10-22    

#>

[CmdletBinding()]
param (
    [Parameter(Position=0, Mandatory=$true, ValueFromPipeline=$true)]
    [array]$MaliciousExtensions,

    [Parameter(Position=1, Mandatory=$false)]
    [switch]$Remove
)

function Get-InstalledVSCExtensions {
    $vscodeExtensionsPath = "$env:USERPROFILE\.vscode\extensions"
    if (Test-Path $vscodeExtensionsPath) {
        return Get-ChildItem -Path $vscodeExtensionsPath | Select-Object -ExpandProperty Name
    } else {
        Write-Error "VSCode extensions path not found."
        return @()
    }
}

function Find-MaliciousExtensions {
    param (
        [array]$InstalledExtensions,
        [array]$MaliciousExtensions
    )

    $foundMalicious = @()

    foreach ($malicious in $MaliciousExtensions) {
        if ($InstalledExtensions -contains $malicious) {
            $foundMalicious += $malicious
        }
    }

    return $foundMalicious
}

$installedExtensions = Get-InstalledVSCExtensions
$maliciousFound = Find-MaliciousExtensions -InstalledExtensions $installedExtensions -MaliciousExtensions $MaliciousExtensions
if ($maliciousFound.Count -gt 0) {
    Write-Output "Malicious VSCode extensions found:"
    $maliciousFound | ForEach-Object { Write-Output "- $_" }

    if ($Remove) {
        foreach ($extension in $maliciousFound) {
            $extensionPath = "$env:USERPROFILE\.vscode\extensions\$extension"
            if (Test-Path $extensionPath) {
                Remove-Item -Path $extensionPath -Recurse -Force
                Write-Output "Removed extension: $extension"
            } else {
                Write-Warning "Extension path not found for removal: $extension"
            }
        }
    }
} else {
    Write-Output "No malicious VSCode extensions found."
}
