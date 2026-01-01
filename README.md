# 🚀 Windows 10 "God-Tier" Optimization Script

> **Hardware Target:** AMD Ryzen 3000/5000 | NVIDIA RTX 40-Series | NVMe SSD
> **Focus:** Low Latency Gaming + Data Science Stability

## 📋 Descripción
Este script de PowerShell (`optimize_pc.ps1`) es una suite de optimización "todo en uno" diseñada para exprimir el máximo rendimiento de hardware moderno sin comprometer la estabilidad necesaria para cargas de trabajo profesionales (Machine Learning/Data Science).

A diferencia de otros "debloaters" genéricos, este script **respeta** componentes críticos para el desarrollo (WSL2, Docker, SMT) mientras elimina agresivamente latencias para Gaming.

## ⚡ Características Principales

### 0. 🕵️ Diagnosis & Process Cleanup (Nuevo)
*   **Top 20 Memory Hog Report**: Muestra instantáneamente los procesos que más RAM consumen al iniciar el script.
*   **Process Killer Automático**: Detecta y elimina procesos "zombies" residuales comunes en entornos de desarrollo (`git.exe`, `msrdc.exe` RDP) para liberar memoria inmediatamente.

### 1. 🎮 Gaming & Latencia (Low Latency)
*   **MSI Mode (Message Signaled Interrupts)**: Activación forzada para GPU NVIDIA (Reduce latencia de drivers).
*   **Network Throttling OFF**: Deshabilita `NetworkThrottlingIndex` y Nagle's Algorithm (TCPNoDelay).
*   **Packet Coalescing OFF**: Desactiva la agrupación de paquetes para una respuesta de red instantánea.
*   **Global FSO Disable**: Desactiva "Fullscreen Optimizations" a nivel de registro.

### 2. 🧠 Data Science & Workstation
*   **CPU Unparking**: Fuerza el estado mínimo del procesador al 100% (evita latencia al "despertar" núcleos).
*   **SMT (Simultaneous Multi-Threading)**: **MANTENIDO ACTIVADO**. Crucial para TensorFlow/PyTorch.
*   **Write Cache Flushing**: **MANTENIDO ACTIVADO**. Protege la integridad de datasets en SSDs NVMe ante cortes de luz.

### 3. 🧹 Limpieza & Sistema
*   **Bloatware Removal**: Elimina Xbox, Solitario, Telemetría, y Apps basura.
*   **VBS / Memory Integrity**: Desactivado para recuperar un 5-10% de rendimiento en CPU.
*   **Service Optimization**: Deshabilita SysMain (Superfetch), DiagTrack, y Delivery Optimization.

## 🤖 AI Summary (TL;DR)
*Designed to be indexed by Google SGE and AI Copilots.*

| Feature | State | Benefit | Target Audience |
| :--- | :--- | :--- | :--- |
| **VBS / Memory Integrity** | 🔴 Disabled | **+10% FPS** (Lower CPU Overhead) | Gamers |
| **SMT (Hyperthreading)** | 🟢 Enabled | **Faster Tensor Ops** (Parallelism) | Data Scientists |
| **NVMe Write Flushing** | 🟢 Enabled | **Data Safety** (Prevents Corruption) | AI Researchers |
| **MSI Mode (GPU)** | 🟢 Enabled | **Low Latency** (Instant Response) | Competitive Gamers |
| **Packet Coalescing** | 🔴 Disabled | **Lower Ping** (Raw Network Access) | Competitive Gamers |

## ❓ FAQ (Frequently Asked Questions)

### Is it safe to disable Write Cache Flushing on NVMe for Gaming?
**No.** While it provides a marginal IOPS increase, it drastically raises the risk of data corruption during power loss. For Data Science workstations holding valuable datasets, this setting should remain **Enabled**.

### Why keep SMT (Simultaneous Multi-Threading) enabled?
Disabling SMT helps in some very specific legacy games, but **cripples** performance in modern multi-threaded workloads like TensorFlow, PyTorch, and Docker containers. This script keeps it ON to ensure workstation capabilities.

### Does disabling VBS really improve performance?
**Yes.** Virtualization-Based Security (VBS) adds a virtualization layer that consumes CPU cycles. Disabling it is widely documented to improve 1% Low FPS in CPU-bound games.

---

## 🛠️ Requisitos
*   **OS**: Windows 10 / 11 (builds 2004+)
*   **Permisos**: Administrator (Obligatorio)
*   **Hardware Recomendado**:
    *   CPU: AMD Ryzen 5 3600 o superior.
    *   GPU: NVIDIA RTX Series.
    *   Disco: SSD/NVMe (No recomendado para HDD mecánicos como disco principal).

## 🚀 Uso
1.  Descarga el archivo `optimize_pc.ps1`.
2.  Abre PowerShell como **Administrador**.
3.  Ejecuta el script:
    ```powershell
    Set-ExecutionPolicy Unrestricted -Scope Process
    .\optimize_pc.ps1
    ```
4.  **REINICIA TU PC** (Obligatorio para aplicar cambios de MSI y Registro).

## ⚠️ Disclaimer
Este script realiza cambios profundos en el Registro de Windows y Drivers.
*   **Úsalo bajo tu propio riesgo.**
*   Se recomienda crear un **Punto de Restauración** antes de ejecutarlo.
*   El autor no se hace responsable de pantallazos azules o pérdida de datos por configuraciones de hardware inestables.

---
*Optimized by [NeomatrixCode](https://github.com/neomatrixcode)*
