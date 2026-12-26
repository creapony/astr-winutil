# ☾★ ASTR WinUtil v34

**%100 Ücretsiz • Türkçe & İngilizce (TR / EN) • Windows 10 & Windows 11 (Home, Pro, Enterprise, LTSC)**

Sistem sağlığı ve donanım tanılama, **Format Sonrası Kurulum Sihirbazı**, canlı CPU/RAM/Ağ/Güç izleme, Oyun Hazırlık denetimi, S.M.A.R.T. disk sıcaklığı, dijital imza doğrulamalı O&O ShutUp10++ gizlilik merkezi, **238+ gerçek simgeli uygulama** (114 GitHub Açık Kaynak Yıldızı + Yerel AI), önizlemeli PC'den PC'ye `winget export/import` aktarma, 4 hazır planlı Windows 10/11 ayar & servis yönetimi, **Dry-Run Önizleme**, **Zamanlanmış Görev Temizleyici**, tek pencerede **Değişiklikler & Tek Tek Geri Al**, DNS/hız testi, akıllı disk temizleyici, sürücü yedekleme ve resmi Windows 11 USB merkezi.

## 🚀 Tek Satırda Çalıştırma (Hızlı Başlangıç)

**Başlat** menüsüne sağ tıklayıp **Terminal (Yönetici)** veya **PowerShell (Yönetici)** açın ve aşağıdaki komutu yapıştırıp **Enter**'a basın:

```powershell
irm "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" | iex
```

*(PowerShell 5.1 / ExecutionPolicy yedek komutu):*

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; iwr "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" -UseBasicParsing -OutFile "$env:TEMP\a.ps1"; [System.IO.File]::ReadAllText("$env:TEMP\a.ps1", [System.Text.Encoding]::UTF8) | iex
```

## 🆕 v34 Güvenlik ve Kararlılık Güncellemeleri

* **Tek Sürüm Kaynağı & Otomatik Güncelleme:** `# VERSION: 34` başlığı, güncelleme denetimi, rozet ve `User-Agent` tek merkezden (`$script:AppVersion`) beslenir.
* **Donmayan Toplu Güncelleme & Süreç Ağacı İptali:** `Tümünü Güncelle (winget upgrade --all)` artık ilerleme çubuğu, iptal butonu ve çıkış kodu doğrulamasıyla arayüzü kilitlemeden çalışır; kurulum iptal edildiğinde alt kurucu süreçler de (`taskkill /T`) güvenle sonlandırılır.
* **Güvenli `PC Aktar` (JSON Import) & İmza Doğrulaması:** `winget import` öncesi JSON içindeki paket listesi önizleme/onay penceresiyle gösterilir, tırnak kaçışı güvene alınır; O&O ShutUp10++ indirilirken dijital imza (`Get-AuthenticodeSignature`) doğrulanır.
* **Akıllı Geri Alma & Windows 10 Uyumu:** Fare ivmesi sıfırlaması `MouseThreshold1/2` değerlerini de geri yükler; servis geri alma her servisi gerçek Windows varsayılanına (`Spooler`/`WSearch`/`SysMain` → `Automatic`) döndürür; Windows 10 PowerShell 5.1 için Kayıt Defteri tabanlı servis durum okuma yedeği eklendi.
* **Kesintisiz Servis Koruması & Temiz Ayar Kaydı:** Akıllı Disk Temizleyici beklenmeyen hata alsa bile `wuauserv`/`bits` servislerini `finally` bloğunda geri başlatır; yakınlaştırma (`Zoom`) ayarı kalıcı kaydedilir, tüm JSON dosyaları BOM'suz UTF-8 yazılır ve Temp/WinGet temizliği silmeden önce adet/MB önizlemesi sunar.

## ✨ Öne Çıkan Özellikler (TR)

* **♥ Sağlık & Donanım + Format Sihirbazı:** **🚀 Format Sonrası Kurulum Sihirbazı** (Oyuncu / İş / Minimal profilleri), Anakart/BIOS, CPU, RAM, GPU, Windows lisansı, canlı CPU/RAM/Ağ/Güç şeridi, Oyun Hazırlık denetimi (HAGS, Game Mode, VC++, .NET, DirectX 12, Nihai Performans), tüm disklerde S.M.A.R.T. sağlık & sıcaklık (`°C`), 10.000 puanlı PC Benchmark ve dahili Mini Görev Yöneticisi.
* **🛡 Gizlilik (ShutUp10++):** Dijital imza doğrulamalı resmi taşınabilir O&O ShutUp10++ tek tıkla başlatıcı ve canlı Windows gizlilik durum özeti (Telemetri, Reklam ID, Copilot, Etkinlik).
* **📦 Uygulama Kur / Kaldır (238+ Uygulama):** **114 GitHub Açık Kaynak Yıldızı**, **`AI` Hızlı Filtresi** (Ollama, LM Studio, Jan, Upscayl, Claude, Cursor), önizlemeli **`📤 PC Aktar`** (`winget export/import`), sağ tıkla resmi site açma, otomatik WinGet + bağımlılık (`VCLibs`/`UI.Xaml`) kurtarma motoru, 4 aşamalı kurulum, 3 aşamalı kaldırma (güvenli `/I{GUID} → /X{GUID}` Kayıt Defteri yedeği dahil) ve **PC'deki tüm programları kaldırma** penceresi.
* **⚡ Ayarlar & Servisler:** 4 hazır plan (**Önerilen**, **Oyun**, **Laptop & Ofis**, **İleri Seviye**), **👁 Dry-Run Önizleme** (değişiklik yapmadan Kayıt Defteri/Servis farklarını görme), onaylı **⏱ Zamanlanmış Görev & Telemetri Temizleyici**, otomatik **`[AKTİF]`** durum tarayıcı, **📋 Değişiklikler / Geri Al** penceresi (tek tek geri alma), IP doğrulamalı Birleşik PC Profili (`.json`) ve 105+ çift dilli açıklama balonu.
* **🌐 DNS & Onarım:** Tek tık en hızlı DNS, Ookla/Cloudflare Speedtest, oyun ping testi, Ağ Özeti (`hosts` & açık portlar), kayıtlı Wi-Fi şifreleri ve Windows onarım araçları.
* **🔄 Güncelleme & Yedek:** Windows Update profilleri, tek tık geri yükleme noktası, Akıllı Disk Temizleyici & En Büyük 15 Klasör, sürücü yedekleme/geri yükleme (DISM/pnputil) ve resmi Windows 11 ISO / Rufus / lisans durumu merkezi.

## 🌍 English Overview

**100% Free • Bilingual (TR / EN) • Windows 10 & Windows 11 (Home, Pro, Enterprise, LTSC)**

Run in **Administrator PowerShell / Terminal**:

```powershell
irm "https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1" | iex
```

* **What's New in v34:** Single `$script:AppVersion` source (`# VERSION: 34`), non-blocking `winget upgrade --all` with progress bar & cancel, installer process-tree termination (`taskkill /T`), JSON package preview & safe quoting for `winget import`, Authenticode signature verification for O&O ShutUp10++, guaranteed `wuauserv`/`bits` recovery in `finally`, real default service startup restoration + Win10 registry fallback, persisted UI zoom, IP-validated profile DNS, and BOM-less UTF-8 JSON output.
* **System Health & Post-Format Wizard:** Guided **🚀 Post-Format Setup Wizard** (Gaming / Work / Minimal), BIOS/CPU/RAM/GPU diagnostics, live CPU/RAM/Net/Power strip, Gaming Readiness audit, per-drive S.M.A.R.T. health & temperature (`°C`), 0–10,000 PC Benchmark, and built-in Mini Task Manager.
* **Privacy Hub:** Signature-verified official portable O&O ShutUp10++ launcher + live read-only Windows privacy status strip.
* **App Installer & PC Uninstaller (238+ Apps):** **114 GitHub Open-Source Stars**, **`AI` quick filter** (Ollama, LM Studio, Jan, Upscayl, Claude, Cursor), previewed **`📤 PC Transfer`** (`winget export/import`), right-click official website launcher, automatic WinGet + dependencies (`VCLibs`/`UI.Xaml`) recovery, 4-stage installer, 3-stage uninstaller (with safe `/I{GUID} → /X{GUID}` Registry fallback), and full PC uninstaller.
* **Windows 10/11 Tweaks & Services:** 4 quick plans (Recommended, Gaming, Laptop/Office, Advanced), **👁 Dry-Run Preview**, **⏱ Scheduled Task & Telemetry Cleaner** with bulk confirmation, automatic `[ACTIVE]` status scanner, **📋 Applied Changes / Individual Undo** manager, Unified PC Setup Profile (`.json`), and 105+ bilingual hover tooltips.
* **DNS, Speedtest & Repair:** Auto-fastest DNS boost, Ookla/Cloudflare speedtest, gaming server ping, Network Summary (`hosts` & open ports), saved Wi-Fi passwords, and repair tools.
* **Updates, Backup & Official Win11 Center:** Update profiles, 1-click restore point, Smart Disk Cleaner & Top 15 Largest Folders, DISM driver backup/restore, and official Microsoft Win11 ISO / Rufus / `slmgr` license check.

**Author:** Ahmet Seval