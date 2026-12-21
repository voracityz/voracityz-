<#
  Installs ComfyUI with an anime image model (Anima) and a light video model (Wan 2.2 5B).
  Works in the Windows PowerShell that ships with Windows 10 and 11. No admin rights needed.
  Safe to run again: finished files are kept and interrupted downloads resume.
#>
param(
    [string]$InstallDir = (Join-Path $env:USERPROFILE 'ComfyUI-Anime'),
    [string]$Source = 'https://raw.githubusercontent.com/voracityz/voracityz-/claude/eager-goldberg-cb53wk/comfyui-anime'
)

& {
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$HF = 'https://huggingface.co'
$Engine = @{ Url = 'https://github.com/Comfy-Org/ComfyUI/releases/download/v0.49.0/ComfyUI_windows_portable_nvidia.7z'; File = 'downloads\ComfyUI.7z'; Size = 2061674932; Sha = 'e9b0c0ca2cb171082f814489e106e377aaa20034aa3a9acb3ffd32667e95405d' }
$Unzip  = @{ Url = 'https://github.com/ip7z/7zip/releases/download/26.02/7zr.exe'; File = 'downloads\7zr.exe'; Size = 602112; Sha = '56b8cc9f4971cef253644fafe54063ed7fdca551d4dee0f8c6baa81b855acd72' }
$Models = @(
    @{ Url = "$HF/circlestone-labs/Anima/resolve/main/split_files/diffusion_models/anima-base-v1.0.safetensors"; File = 'diffusion_models\anima-base-v1.0.safetensors'; Size = 4182218328; Sha = 'bd43b7cffe1ed1153d9c41e7beb2f18cb1273eafbaa3af3edd6a173dc90a006e' }
    @{ Url = "$HF/circlestone-labs/Anima/resolve/main/split_files/text_encoders/qwen_3_06b_base.safetensors"; File = 'text_encoders\qwen_3_06b_base.safetensors'; Size = 1192135096; Sha = 'cd2a512003e2f9f3cd3c32a9c3573f820bb28c940f73c57b1ddaa983d9223eba' }
    @{ Url = "$HF/circlestone-labs/Anima/resolve/main/split_files/vae/qwen_image_vae.safetensors"; File = 'vae\qwen_image_vae.safetensors'; Size = 253806246; Sha = 'a70580f0213e67967ee9c95f05bb400e8fb08307e017a924bf3441223e023d1f' }
    @{ Url = "$HF/circlestone-labs/Anima-Official-LoRAs/resolve/main/anima-turbo-lora-v0.2.safetensors"; File = 'loras\anima-turbo-lora-v0.2.safetensors'; Size = 148902616; Sha = '1b55e40bdb1d0e5a78cb498f245fccfdaae97823265db957d2aabdcf4cd3caf1' }
    @{ Url = "$HF/Comfy-Org/Wan-2.2/resolve/main/split_files/diffusion_models/wan2.2_ti2v_5B_fp16.safetensors"; File = 'diffusion_models\wan2.2_ti2v_5B_fp16.safetensors'; Size = 9999658848; Sha = '456f901338bd9eadbded3828b819109a9b68e8a525ca5cf8d0049a69fcfeca1e' }
    @{ Url = "$HF/Comfy-Org/Wan-2.2/resolve/main/split_files/vae/wan2.2_vae.safetensors"; File = 'vae\wan2.2_vae.safetensors'; Size = 1409400960; Sha = 'e40321bd36b9709991dae2530eb4ac303dd168276980d3e9bc4b6e2b75fed156' }
    @{ Url = "$HF/Comfy-Org/Wan-2.1/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors"; File = 'text_encoders\umt5_xxl_fp8_e4m3fn_scaled.safetensors'; Size = 6735906897; Sha = 'c3355d30191f1f066b26d93fba017ae9809dce6c627dda5f6a66eaa651204f68' }
)
$Workflows = @('1 - Anime picture (Anima).json', '2 - Animate a picture (Wan 2.2).json')

function Say($text) { Write-Host "`n== $text" -ForegroundColor Cyan }

function Get-Verified($item, $root) {
    $target = Join-Path $root $item.File
    $name = Split-Path $target -Leaf
    if (Test-Path -LiteralPath $target) {
        if ((Get-Item -LiteralPath $target).Length -eq $item.Size) { Write-Host "Already have $name"; return }
        throw "$target exists but is not the file this installer expects. Move it somewhere else, then run this again."
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    $part = "$target.part"
    Write-Host ("Downloading {0} ({1:N1} GB)" -f $name, ($item.Size / 1e9))
    for ($try = 1; $try -le 5; $try++) {
        $have = 0
        if (Test-Path -LiteralPath $part) { $have = (Get-Item -LiteralPath $part).Length }
        if ($have -gt $item.Size) { Remove-Item -LiteralPath $part; $have = 0 }
        if ($have -lt $item.Size) {
            & $curl --location --fail --progress-bar --connect-timeout 30 --continue-at - --output $part $item.Url
            if ($LASTEXITCODE -ne 0) {
                Write-Host "Connection problem (attempt $try of 5)." -ForegroundColor Yellow
                Start-Sleep -Seconds 5
                continue
            }
        }
        Write-Host "Checking $name"
        if ((Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash -eq $item.Sha) {
            Move-Item -LiteralPath $part -Destination $target
            return
        }
        Write-Host "The download was damaged, starting it again." -ForegroundColor Yellow
        Remove-Item -LiteralPath $part
    }
    throw "Could not download $name. Check your internet connection and run this again; it continues where it stopped."
}

$curlCommand = Get-Command curl.exe, curl -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $curlCommand) { throw 'curl.exe was not found. Update Windows, then run this again.' }
$curl = $curlCommand.Source

Say 'Checking your PC'
$gpu = $null
try { $gpu = & nvidia-smi --query-gpu=name,memory.total --format=csv,noheader } catch { }
if (-not $gpu) { throw 'No NVIDIA GPU or driver found. Install the driver from nvidia.com, then run this again.' }
Write-Host "GPU: $gpu"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$InstallDir = (Resolve-Path -LiteralPath $InstallDir).Path
$portable = Join-Path $InstallDir 'ComfyUI_windows_portable'
$comfy = Join-Path $portable 'ComfyUI'
$modelRoot = Join-Path $comfy 'models'
$ready = Join-Path $InstallDir 'engine-installed.txt'

$needed = 5GB   # working room for Windows and for your pictures and videos
if (-not (Test-Path -LiteralPath $ready)) { $needed += 5GB + $Engine.Size }
foreach ($m in $Models) {
    $file = Join-Path $modelRoot $m.File
    if (Test-Path -LiteralPath $file) { continue }
    $needed += $m.Size
    if (Test-Path -LiteralPath "$file.part") { $needed -= (Get-Item -LiteralPath "$file.part").Length }
}
$free = (New-Object System.IO.DriveInfo ([System.IO.Path]::GetPathRoot($InstallDir))).AvailableFreeSpace
Write-Host ("Folder: {0}`nFree space: {1:N0} GB, needed: {2:N0} GB" -f $InstallDir, ($free / 1GB), ($needed / 1GB))
if ($free -lt $needed) { throw 'Not enough free disk space. Free some up, then run this again.' }

if (-not (Test-Path -LiteralPath $ready)) {
    Say 'Installing ComfyUI'
    Get-Verified $Unzip $InstallDir
    Get-Verified $Engine $InstallDir
    Write-Host 'Unpacking, this takes a few minutes'
    & (Join-Path $InstallDir $Unzip.File) x (Join-Path $InstallDir $Engine.File) "-o$InstallDir" -y -bso0
    if ($LASTEXITCODE -ne 0) { throw 'Unpacking ComfyUI failed. Run this again.' }
    Set-Content -LiteralPath $ready -Value 'ComfyUI v0.49.0'
    Remove-Item -LiteralPath (Join-Path $InstallDir $Engine.File)
}

Say 'Downloading the models (24 GB the first time)'
foreach ($m in $Models) { Get-Verified $m $modelRoot }

Say 'Adding the workflows'
$workflowDir = Join-Path $comfy 'user\default\workflows'
New-Item -ItemType Directory -Force -Path $workflowDir | Out-Null
foreach ($w in $Workflows) {
    $target = Join-Path $workflowDir $w
    if (Test-Path -LiteralPath $target) { Write-Host "Keeping your copy of $w"; continue }
    & $curl --location --fail --silent --show-error --retry 3 --output $target ("$Source/workflows/" + [uri]::EscapeDataString($w))
    if ($LASTEXITCODE -ne 0) { throw "Could not download the workflow $w. Run this again." }
}

$start = Join-Path $portable 'run_nvidia_gpu.bat'
try {
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'ComfyUI Anime.lnk'))
    $link.TargetPath = $start
    $link.WorkingDirectory = $portable
    $link.Save()
    Write-Host 'Added "ComfyUI Anime" to your desktop'
} catch { Write-Host "No desktop shortcut was made. Start it with: $start" -ForegroundColor Yellow }

Say 'Done. Double-click "ComfyUI Anime" on your desktop, then press W in ComfyUI to open the workflows.'
}
