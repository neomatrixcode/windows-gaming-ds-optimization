<#
.SYNOPSIS
    Script Maestro de Optimización PC - "God Tier" (Gaming + Data Science)
    Creado para: Josue Acevedo Maldonado (Neomatrix)
    Fecha Última Modificación: 2026-01-01
    
.CONTEXTO_HARDWARE (Para IAs Futuras)
    - CPU: AMD Ryzen 5 3600 (6 Cores/12 Threads). SMT: ON (Crucial para Data Science).
    - GPU: NVIDIA RTX 4060 (8GB). Driver: MSI Mode Activado (Baja latencia).
    - RAM: 64GB DDR4 (XMP Activado).
    - Disco: WD_BLACK SN770 2TB NVMe (DRAM-less, usa HMB).
    - Red: Gigabit Ethernet (Realtek). Cable Cat 7.

.DECISIONES_TECNICAS (Rationale)
    1. WRITE CACHE FLUSHING: **ACTIVADO**. El disco es DRAM-less. Desactivarlo causaría corrupción de datos masiva en cortes de luz. Prioridad: Integridad de Datasets AI > 1% IOPS.
    2. VBS / MEMORY INTEGRITY: **DESACTIVADO**. Mejora FPS en juegos. El usuario asume el riesgo de seguridad a cambio de rendimiento.
    3. PACKET COALESCING: **DESACTIVADO**. La CPU tiene núcleos de sobra. Preferimos procesar cada paquete individualmente para latencia mínima en juegos (Ping bajo).
    4. LARGESYSTEMCACHE: **DESACTIVADO**. Es para servidores de archivos. En este PC (Gaming/Workstation) degradaría el rendimiento de juegos al robar RAM.
    5. TELEMETRÍA: Eliminada agresivamente para liberar ciclos de CPU.

.INSTRUCCIONES_MANTENIMIENTO
    - Ejecutar tras cada "Feature Update" de Windows (23H2, 24H2, etc).
    - No modificar la sección de NVMe sin verificar si el disco ha cambiado.
    - Mantener SMT (Simultaneous Multi-Threading) activado siempre; desactivarlo dañaría el rendimiento de TensorFlow/PyTorch.
#>

# Verificar permisos de administrador
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "Este script necesita ejecutarse como Administrador. Por favor, reinicia PowerShell como Administrador."
    Break
}


# ---------------------------------------------------------------------------
# 0. DIAGNÓSTICO E INFORME DE PROCESOS
# ---------------------------------------------------------------------------
Write-Host "`n[0/9] Analizando Procesos Activos (Top Consumo)..." -ForegroundColor Yellow

# Mostrar Top 20 RAM
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 20 ProcessName, Id, @{N='Mem(MB)';E={[math]::Round($_.WorkingSet64/1MB,2)}} | Format-Table -AutoSize

# Limpieza Automática de Procesos Zombie/Residuales
Write-Host "Verificando procesos residuales (Git, RDP)..."
$procs = Get-Process -Name git, msrdc -ErrorAction SilentlyContinue
if ($procs) {
    $procs | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host " - Detectados y eliminados $(($procs).Count) procesos residuales." -ForegroundColor Green
} else {
    Write-Host " - No se encontraron procesos residuales." -ForegroundColor Green
}

Write-Host ">>> INICIANDO OPTIMIZACIÓN TOTAL DEL PC <<<" -ForegroundColor Cyan

# ---------------------------------------------------------------------------
# 1. OPTIMIZACIÓN DE RED (Ethernet)
# ---------------------------------------------------------------------------
Write-Host "`n[1/5] Optimizando Adaptador de Red..." -ForegroundColor Yellow
$adapterName = "Ethernet"

# Ajustes de Energía y Buffers
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Energy Efficient Ethernet" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Green Ethernet" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Power Saving Mode" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Flow Control" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Transmit Buffers" -DisplayValue "128" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapterName -DisplayName "Receive Buffers" -DisplayValue "512" -ErrorAction SilentlyContinue

# Deshabilitar Algoritmo de Nagle (Mejora Latencia Juegos)
$interfaces = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
foreach ($interface in $interfaces) {
    New-ItemProperty -Path $interface.PSPath -Name "TcpAckFrequency" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null
    New-ItemProperty -Path $interface.PSPath -Name "TCPNoDelay" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null
}
Write-Host "Red Optimizada." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 2. OPTIMIZACIÓN DE SISTEMA (Inicio y Servicios)
# ---------------------------------------------------------------------------
Write-Host "`n[2/5] Gestionando Inicio y Servicios..." -ForegroundColor Yellow

# Quitar aplicaciones pesadas del inicio (Steam, Epic, etc.)
$runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
$appsToRemove = @("Steam", "EpicGamesLauncher", "GalaxyClient", "GogGalaxy", "EADM", "BingSvc", "MiAccesoDirecto")
foreach ($app in $appsToRemove) {
    Remove-ItemProperty -Path $runKey -Name $app -ErrorAction SilentlyContinue
    Write-Host " - Eliminado del inicio: $app" -ForegroundColor Gray
}

# Deshabilitar Telemetría y actualizaciones secundarias
Stop-Service -Name "DiagTrack" -Force -ErrorAction SilentlyContinue
Set-Service -Name "DiagTrack" -StartupType Disabled -ErrorAction SilentlyContinue
Set-Service -Name "FoxitPhantomPDFUpdateService" -StartupType Manual -ErrorAction SilentlyContinue
Set-Service -Name "FoxitReaderUpdateService" -StartupType Manual -ErrorAction SilentlyContinue
Write-Host "Servicios Configurados." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 3. LIMPIEZA DE MANTENIMIENTO (Disco)
# ---------------------------------------------------------------------------
Write-Host "`n[3/5] Limpiando Archivos Basura..." -ForegroundColor Yellow

# Limpieza Temp y Prefetch
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\Prefetch\*" -Recurse -Force -ErrorAction SilentlyContinue

# Vaciar Papelera y DNS
Clear-RecycleBin -DriveLetter C -Force -ErrorAction SilentlyContinue
Clear-DnsClientCache
Write-Host "Sistema Limpio." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 4. OPTIMIZACIÓN GPU (Game Mode & HAGS)
# ---------------------------------------------------------------------------
Write-Host "`n[4/5] Aplicando Tweaks para GPU (RTX 4060)..." -ForegroundColor Yellow

# Game Mode
New-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null

# HAGS (Hardware Accelerated GPU Scheduling)
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -PropertyType DWORD -Value 2 -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host "GPU Tweaks Aplicados." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 5. OPTIMIZACIÓN CPU (Core Unparking & Energía)
# ---------------------------------------------------------------------------
Write-Host "`n[5/5] Despertando CPU (Core Unparking)..." -ForegroundColor Yellow

# Plan de Alto Rendimiento
$highPerf = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
powercfg -duplicatescheme $highPerf | Out-Null
powercfg -setactive $highPerf

# Deshabilitar Core Parking (100% Min CPUs)
# Reveal settings
powercfg -attributes SUB_PROCESSOR 0cc5b647-c1df-4637-891a-dec35c318583 -ATTRIB_HIDE
powercfg -attributes SUB_PROCESSOR PROCTHROTTLEMIN -ATTRIB_HIDE
powercfg -attributes SUB_PROCESSOR PROCTHROTTLEMAX -ATTRIB_HIDE
# Apply 100%
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR 0cc5b647-c1df-4637-891a-dec35c318583 100
powercfg -setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR 0cc5b647-c1df-4637-891a-dec35c318583 100
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100
# Update
powercfg -setactive SCHEME_CURRENT

Write-Host "CPU Configurada al 100%." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 6. ELIMINACION DE BLOATWARE (Apps de Windows)
# ---------------------------------------------------------------------------
Write-Host "`n[6/6] Eliminando Apps de Windows Innecesarias..." -ForegroundColor Yellow

$bloatware = "Feedback|Phone|Xbox|Solitaire|Zune|MicrosoftOfficeHub|YourPhone"
Get-AppxPackage | Where-Object { $_.Name -match $bloatware } | Remove-AppxPackage -ErrorAction SilentlyContinue
Write-Host "Apps eliminadas (Centro de Opiniones, Solitario, Xbox, Enlace Movil)." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 7. OPTIMIZACIONES FINALES (Registro, VBS, UI)
# ---------------------------------------------------------------------------
Write-Host "`n[7/7] Aplicando Tweaks de Registro y Seguridad..." -ForegroundColor Yellow

# Network Throttling (Red Gigabit)
New-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -PropertyType DWORD -Value 0xffffffff -Force -ErrorAction SilentlyContinue | Out-Null

# UI Snappiness (Menu Rapido)
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "0" -ErrorAction SilentlyContinue

# Desactivar Integridad de Memoria (VBS) - Mejora FPS en Juegos
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -PropertyType DWORD -Value 0 -Force -ErrorAction SilentlyContinue | Out-Null

# Desactivar Telemetría
Disable-ScheduledTask -TaskName "Microsoft Compatibility Appraiser" -TaskPath "\Microsoft\Windows\Application Experience" -ErrorAction SilentlyContinue

# Desactivar Inicio Rapido (Evita bugs)
powercfg -h off

Write-Host "Tweaks Aplicados." -ForegroundColor Green

# ---------------------------------------------------------------------------
# 8. DEEP OPTIMIZATION (MSI, Services, VFX)
# ---------------------------------------------------------------------------
Write-Host "`n[8/8] Aplicando Tweaks Profundos (MSI, Delivery Optimization)..." -ForegroundColor Yellow

# MSI Mode para RTX 4060 (Dinamico)
$gpu = Get-PnpDevice | Where-Object { $_.FriendlyName -like "*RTX 4060*" -and $_.Class -eq "Display" }
if ($gpu) {
    $pnpId = $gpu.InstanceId
    $key = "HKLM:\SYSTEM\CurrentControlSet\Enum\$pnpId\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    if (!(Test-Path $key)) { New-Item -Path $key -Force -ErrorAction SilentlyContinue | Out-Null }
    New-ItemProperty -Path $key -Name "MSISupported" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null
    Write-Host " - MSI Mode Habilitado para RTX 4060" -ForegroundColor Cyan
}

# Desactivar Delivery Optimization (P2P Updates)
Stop-Service -Name "DoSvc" -Force -ErrorAction SilentlyContinue
Set-Service -Name "DoSvc" -StartupType Disabled -ErrorAction SilentlyContinue

# Desactivar Maps Broker
Stop-Service -Name "MapsBroker" -Force -ErrorAction SilentlyContinue
Set-Service -Name "MapsBroker" -StartupType Disabled -ErrorAction SilentlyContinue

# Desactivar Animaciones de Ventana (Sensacion Instantanea)
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "0" -ErrorAction SilentlyContinue

# ---------------------------------------------------------------------------
# 9. EXTREME OPTIMIZATION ("God Mode" Latency)
# ---------------------------------------------------------------------------
Write-Host "`n[9/9] Aplicando Ajustes Extremos (Red Pura + FSO Off)..." -ForegroundColor Yellow

# Red sin Filtros (Packet Coalescing Off, Interrupt Moderation Off)
$adapter = "Ethernet"
Set-NetAdapterAdvancedProperty -Name $adapter -DisplayName "Packet Coalescing" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Set-NetAdapterAdvancedProperty -Name $adapter -DisplayName "Interrupt Moderation" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
Write-Host " - Packet Coalescing & Interrupt Moderation Desactivados (Latencia Minima)" -ForegroundColor Green

# Fullscreen Optimizations OFF (Global)
$fsoPath = "HKCU:\System\GameConfigStore"
if (!(Test-Path $fsoPath)) { New-Item -Path $fsoPath -Force -ErrorAction SilentlyContinue | Out-Null }
New-ItemProperty -Path $fsoPath -Name "GameDVR_FSEBehavior" -PropertyType DWORD -Value 2 -Force -ErrorAction SilentlyContinue | Out-Null
New-ItemProperty -Path $fsoPath -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -PropertyType DWORD -Value 1 -Force -ErrorAction SilentlyContinue | Out-Null
Write-Host " - Fullscreen Optimizations Desactivado Globalmente" -ForegroundColor Green

Write-Host "`n>>> OPTIMIZACIÓN COMPLETADA EXITOSAMENTE <<<" -ForegroundColor Cyan
Write-Host "Recuerda reiniciar tu PC para que cambios críticos (HAGS, Energía) surtan efecto." -ForegroundColor White
Start-Sleep -Seconds 5
