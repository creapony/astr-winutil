# ☾★ ASTR WinUtil v19

**%100 Ücretsiz** • **Türkçe & İngilizce (TR / EN)** • **Windows 10 & Windows 11 (Home, Pro, Enterprise, LTSC)**

Sistem sağlığı ve donanım tanılama, O&O ShutUp10++ gizlilik merkezi, 182+ gerçek simgeli uygulama kurulumu/güncellemesi/kaldırması, güvenli ince ayarlar ve servis yönetimi, DNS/hız testi ve sürücü yedekleme aracı.

## 🚀 Tek Satırda Çalıştırma (Hızlı Başlangıç)

**Başlat** menüsüne sağ tıklayıp **Terminal (Yönetici)** veya **PowerShell (Yönetici)** açın ve aşağıdaki komutu yapıştırıp **Enter**'a basın:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
$p = @("$env:USERPROFILE\Downloads\ASTR_WinUtil_v19.ps1", "$env:USERPROFILE\Desktop\ASTR_WinUtil_v19.ps1") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($p) { Unblock-File $p; & $p } else { Write-Host "ASTR_WinUtil_v19.ps1 Downloads veya Desktop klasöründe bulunamadı." -ForegroundColor Red }
