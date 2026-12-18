# ☾★ ASTR WinUtil v23

**%100 Ücretsiz • Türkçe & İngilizce (TR / EN) • Windows 10 & Windows 11 (Home, Pro, Enterprise, LTSC)**

Sistem sağlığı ve donanım tanılama, S.M.A.R.T. disk sıcaklığı, O&O ShutUp10++ gizlilik merkezi, 182+ gerçek simgeli uygulama kurulumu/tek tıkla PC'den kaldırma, 4 hazır planlı Windows 11 ayar & servis yönetimi, DNS/hız testi, sürücü yedekleme ve resmi Windows 11 USB merkezi.

## 🚀 Tek Satırda Çalıştırma (Hızlı Başlangıç)

**Başlat** menüsüne sağ tıklayıp **Terminal (Yönetici)** veya **PowerShell (Yönetici)** açın ve aşağıdaki komutu yapıştırıp **Enter**'a basın:

```powershell
irm "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" | iex
```

*(PowerShell 5.1 / ExecutionPolicy yedek komutu):*

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; iwr "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" -UseBasicParsing -OutFile $env:TEMP\a.ps1; & $env:TEMP\a.ps1
```

## ✨ Öne Çıkan Özellikler (TR)

- **♥ Sağlık & Donanım:** Anakart/BIOS, CPU, RAM, GPU, Windows lisansı, tüm disklerde S.M.A.R.T. sağlık & sıcaklık (`°C`), 10.000 puanlı PC Benchmark ve dahili Mini Görev Yöneticisi.
- **🛡 Gizlilik (ShutUp10++):** Resmi taşınabilir O&O ShutUp10++ tek tıkla başlatıcı.
- **📦 Uygulama Kur / Kaldır:** 182+ gerçek simgeli WinGet uygulaması, 16 kanallı paralel simge önbelleği, Başlangıç Paketi, her kurulu uygulamada tek tıkla `🗑` kaldırma ve **PC'deki tüm programları kaldırma** penceresi.
- **⚡ Ayarlar & Servisler:** 4 hazır plan (**Önerilen**, **Oyun**, **Laptop & Ofis**, **İleri Seviye**), `[AKTİF]` durum tarayıcı, seçili geri alma (Undo) ve 91 çift dilli açıklama balonu.
- **🌐 DNS & Onarım:** Tek tık en hızlı DNS, Ookla/Cloudflare Speedtest, oyun ping testi, kayıtlı Wi-Fi şifreleri ve Windows onarım araçları.
- **🔄 Güncelleme & Yedek:** Windows Update profilleri, tek tık sürücü yedekleme/geri yükleme (DISM/pnputil) ve resmi Windows 11 ISO / Rufus / lisans durumu merkezi.

## 🌍 English Overview

**100% Free • Bilingual (TR / EN) • Windows 10 & Windows 11 (Home, Pro, Enterprise, LTSC)**

Run in **Administrator PowerShell / Terminal**:

```powershell
irm "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" | iex
```

- **System Health & Hardware:** BIOS/CPU/RAM/GPU diagnostics, per-drive S.M.A.R.T. health & temperature (`°C`), 0–10,000 PC Benchmark, and built-in Mini Task Manager.
- **Privacy Hub:** 1-click official portable O&O ShutUp10++ launcher.
- **App Installer & PC Uninstaller:** 182+ WinGet apps with 16-thread cached icons, Starter Pack, inline 1-click uninstall on installed apps, and full PC uninstaller.
- **Windows 11 Tweaks & Services:** 4 quick plans (Recommended, Gaming, Laptop/Office, Advanced), live `[ACTIVE]` status scanner, selective Undo, and 91 bilingual hover tooltips.
- **DNS, Speedtest & Repair:** Auto-fastest DNS boost, Ookla/Cloudflare speedtest, gaming server ping, saved Wi-Fi passwords, and repair tools.
- **Updates, Backup & Official Win11 Center:** Update profiles, DISM driver backup/restore, and official Microsoft Win11 ISO / Rufus / `slmgr` license check.

**Author:** Ahmet Seval
