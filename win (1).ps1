# VERSION: 20
<#
.SYNOPSIS
    ASTR WinUtil v20 - Ahmet Seval imzali Windows 11 LTSC Hepsi-Bir-Arada Sistem Araci.
.DESCRIPTION
    Tek dosya, sifir dis bagimlilik, Windows PowerShell 5.1+ uyumlu WPF arayuzu.
    Sekmeler:
      1. Sistem Ozeti (Dashboard): CPU, RAM MHz/Slot, GPU, Disk doluluk/saglik, Windows surum,
         calisan surec sayisi, en cok RAM kullananlar, baslangicta otomatik acilan programlar.
      2. Gizlilik (ShutUp10 tarzi): 40+ gercek kayit defteri ayari, evet/kosullu/hayir
         renk rozetleri (Yesil/Sari/Kirmizi), TR/EN arama, Onerilenleri Uygula, Geri Al + OOSU10++.
      3. Uygulama Kur (Install): 51 uygulama, YESIL=Yuklu, MAVI=Onerilen, GRI=Yuklu Degil, canli arama.
      4. Ayarlar & Debloat: Essential Tweaks, Win11Debloat, Risk Tooltip, Undo/Reset All,
         Profil Kaydet/Yukle (.json), Otomatik Restore Point + Disk/Temp Temizligi, Explorer Restart.
      5. Yapilandirma & DNS: Tek tik DNS Degistirici, Features, Fixes, 13 Legacy Windows Paneli.
      6. Guncellemeler & Yedekleme.
.NOTES
    Author : Ahmet Seval (ASTR WinUtil)
#>

$ErrorActionPreference = "Continue"

$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$script:IsAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$script:Lang = "TR"

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# ==============================================================================
# 1. UYGULAMA KATALOĞU & EKOSİSTEMLER (75 Doğrulanmış WinGet Paketi)
# ==============================================================================
$script:AppCatalog = @(
    # --- Google Ekosistemi ---
    @{ Category = "Browser"; Name = "Google Chrome"; Id = "Google.Chrome"; Recommended = $true; Eco = "Google" }
    @{ Category = "Utilities"; Name = "Google Drive (Desktop)"; Id = "Google.GoogleDrive"; Recommended = $false; Eco = "Google" }
    @{ Category = "Browser"; Name = "Brave Browser"; Id = "Brave.Brave"; Recommended = $true }
    @{ Category = "Browser"; Name = "Mozilla Firefox"; Id = "Mozilla.Firefox"; Recommended = $false }
    @{ Category = "Browser"; Name = "Tor Browser"; Id = "TorProject.TorBrowser"; Recommended = $false }

    # --- Microsoft Ekosistemi ---
    @{ Category = "Microsoft Ecosystem"; Name = "Microsoft 365 (Word/Excel/PPT)"; Id = "Microsoft.Office"; Recommended = $false; Eco = "Microsoft" }
    @{ Category = "Microsoft Ecosystem"; Name = "Microsoft OneDrive"; Id = "Microsoft.OneDrive"; Recommended = $false; Eco = "Microsoft" }
    @{ Category = "Microsoft Ecosystem"; Name = "Microsoft Outlook"; Id = "Microsoft.Outlook"; Recommended = $false; Eco = "Microsoft" }
    @{ Category = "Microsoft"; Name = "PowerToys"; Id = "Microsoft.PowerToys"; Recommended = $true; Eco = "Microsoft"; GH = $true }
    @{ Category = "Microsoft"; Name = "Windows Terminal"; Id = "Microsoft.WindowsTerminal"; Recommended = $true; Eco = "Microsoft" }
    @{ Category = "Microsoft"; Name = "PowerShell 7"; Id = "Microsoft.PowerShell"; Recommended = $true }
    @{ Category = "Microsoft"; Name = ".NET Desktop Runtime 6"; Id = "Microsoft.DotNet.DesktopRuntime.6"; Recommended = $false }
    @{ Category = "Microsoft"; Name = ".NET Desktop Runtime 8"; Id = "Microsoft.DotNet.DesktopRuntime.8"; Recommended = $true }
    @{ Category = "Microsoft"; Name = ".NET Desktop Runtime 9"; Id = "Microsoft.DotNet.DesktopRuntime.9"; Recommended = $false }
    @{ Category = "Microsoft"; Name = "Visual C++ AIO (All-in-One)"; Id = "abbodi1406.vcredist"; Recommended = $true; Eco = "Core" }
    @{ Category = "Microsoft"; Name = "Visual C++ 2015-2022 x64"; Id = "Microsoft.VCRedist.2015+.x64"; Recommended = $false }

    # --- İletişim ---
    @{ Category = "Communication"; Name = "Discord"; Id = "Discord.Discord"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Communication"; Name = "WhatsApp Desktop"; Id = "9NKSQGP7F2NH"; Source = "msstore"; Recommended = $false }

    # --- Geliştirme ---
    @{ Category = "Development"; Name = "VS Code"; Id = "Microsoft.VisualStudioCode"; Recommended = $true; GH = $true }
    @{ Category = "Development"; Name = "Git"; Id = "Git.Git"; Recommended = $true; GH = $true }
    @{ Category = "Development"; Name = "GitHub Desktop"; Id = "GitHub.GitHubDesktop"; Recommended = $false }
    @{ Category = "Development"; Name = "GitHub CLI"; Id = "GitHub.cli"; Recommended = $false }
    @{ Category = "Development"; Name = "Python 3.12"; Id = "Python.Python.3.12"; Recommended = $false }
    @{ Category = "Development"; Name = "Node.js LTS"; Id = "OpenJS.NodeJS.LTS"; Recommended = $false }
    @{ Category = "Development"; Name = "Notepad++"; Id = "Notepad++.Notepad++"; Recommended = $true; Eco = "Core" }
    @{ Category = "Development"; Name = "Claude Desktop"; Id = "Anthropic.Claude"; Recommended = $false }
    @{ Category = "Development"; Name = "Claude Code"; Id = "Anthropic.ClaudeCode"; Recommended = $false }

    # --- Doküman ---
    @{ Category = "Document"; Name = "SumatraPDF"; Id = "SumatraPDF.SumatraPDF"; Recommended = $true; Eco = "Core" }
    @{ Category = "Document"; Name = "Adobe Acrobat Reader"; Id = "Adobe.Acrobat.Reader.64-bit"; Recommended = $false }
    @{ Category = "Document"; Name = "Obsidian"; Id = "Obsidian.Obsidian"; Recommended = $false }
    @{ Category = "Document"; Name = "ONLYOFFICE Desktop"; Id = "ONLYOFFICE.DesktopEditors"; Recommended = $false }

    # --- Oyun (Gaming) Ekosistemi ---
    @{ Category = "Gaming"; Name = "Steam"; Id = "Valve.Steam"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Epic Games Launcher"; Id = "EpicGames.EpicGamesLauncher"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Ubisoft Connect"; Id = "Ubisoft.Connect"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "EA App"; Id = "ElectronicArts.EADesktop"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Battle.net"; Id = "Blizzard.BattleNet"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Playnite"; Id = "Playnite.Playnite"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "MSI Afterburner (+RTSS)"; Id = "Guru3D.Afterburner"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "FanControl"; Id = "Rem0o.FanControl"; Recommended = $false; Eco = "Gaming"; GH = $true }

    # --- Multimedya ---
    @{ Category = "Multimedia"; Name = "VLC media player"; Id = "VideoLAN.VLC"; Recommended = $true; Eco = "Core" }
    @{ Category = "Multimedia"; Name = "ShareX"; Id = "ShareX.ShareX"; Recommended = $true; Eco = "Core"; GH = $true }
    @{ Category = "Multimedia"; Name = "EarTrumpet"; Id = "File-New-Project.EarTrumpet"; Recommended = $true }
    @{ Category = "Multimedia"; Name = "MPC-HC (Home Cinema)"; Id = "clsid2.mpc-hc"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "OBS Studio"; Id = "OBSProject.OBSStudio"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Multimedia"; Name = "K-Lite Codec Standard"; Id = "CodecGuide.K-LiteCodecPack.Standard"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "Audacity"; Id = "Audacity.Audacity"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Multimedia"; Name = "HandBrake"; Id = "HandBrake.HandBrake"; Recommended = $false; GH = $true; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "GIMP"; Id = "GIMP.GIMP"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "Paint.NET"; Id = "dotPDN.PaintDotNet"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "Blender"; Id = "BlenderFoundation.Blender"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Inkscape"; Id = "Inkscape.Inkscape"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Krita"; Id = "KDE.Krita"; Recommended = $false; GH = $true }

    # --- Pro Araçlar & GPU Kurtarma ---
    @{ Category = "Pro Tools"; Name = "HWiNFO64"; Id = "REALiX.HWiNFO"; Recommended = $true; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "HWMonitor"; Id = "CPUID.HWMonitor"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "Display Driver Uninstaller (DDU)"; Id = "Wagnardsoft.DisplayDriverUninstaller"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "CPU-Z"; Id = "CPUID.CPU-Z"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "OCCT"; Id = "OCBase.OCCT.Personal"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "Rufus"; Id = "Rufus.Rufus"; Recommended = $true; GH = $true }
    @{ Category = "Pro Tools"; Name = "Raspberry Pi Imager"; Id = "RaspberryPiFoundation.RaspberryPiImager"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "simplewall"; Id = "Henry++.simplewall"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "O&O ShutUp10++"; Id = "OO-Software.ShutUp10"; Recommended = $true }
    @{ Category = "Pro Tools"; Name = "WizTree"; Id = "AntibodySoftware.WizTree"; Recommended = $true }

    # --- Temel Sistem & Yardımcı Araçlar ---
    @{ Category = "Utilities"; Name = "7-Zip"; Id = "7zip.7zip"; Recommended = $true; Eco = "Core" }
    @{ Category = "Utilities"; Name = "WinRAR"; Id = "RARLab.WinRAR"; Recommended = $false }
    @{ Category = "Utilities"; Name = "NanaZip"; Id = "M2Team.NanaZip"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Everything"; Id = "voidtools.Everything"; Recommended = $true; Eco = "Core"; GH = $true }
    @{ Category = "Utilities"; Name = "Bitwarden"; Id = "Bitwarden.Bitwarden"; Recommended = $true; Eco = "Core"; GH = $true }
    @{ Category = "Utilities"; Name = "LocalSend"; Id = "LocalSend.LocalSend"; Recommended = $true; GH = $true }
    @{ Category = "Utilities"; Name = "Revo Uninstaller"; Id = "RevoUninstaller.RevoUninstaller"; Recommended = $false }
    @{ Category = "Utilities"; Name = "Cloudflare WARP"; Id = "Cloudflare.Warp"; Recommended = $false }
    @{ Category = "Utilities"; Name = "CrystalDiskMark"; Id = "CrystalDewWorld.CrystalDiskMark"; Recommended = $false }
    @{ Category = "Utilities"; Name = "AnyDesk"; Id = "AnyDesk.AnyDesk"; Recommended = $false }
    @{ Category = "Utilities"; Name = "Flow Launcher"; Id = "Flow-Launcher.Flow-Launcher"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "qBittorrent"; Id = "qBittorrent.qBittorrent"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "CrystalDiskInfo"; Id = "CrystalDewWorld.CrystalDiskInfo"; Recommended = $false; Eco = "GitHub"; GH = $true }
    @{ Category = "Utilities"; Name = "UniGetUI"; Id = "Devolutions.UniGetUI"; Recommended = $false; Eco = "GitHub"; GH = $true }
    @{ Category = "Utilities"; Name = "Bulk Crap Uninstaller"; Id = "Klocman.BulkCrapUninstaller"; Recommended = $false; Eco = "GitHub"; GH = $true }
    @{ Category = "Utilities"; Name = "KeePassXC"; Id = "KeePassXCTeam.KeePassXC"; Recommended = $false; Eco = "GitHub"; GH = $true }
    @{ Category = "Communication"; Name = "Thunderbird"; Id = "Mozilla.Thunderbird"; Recommended = $false; Eco = "GitHub"; GH = $true }
    @{ Category = "Communication"; Name = "Telegram Desktop"; Id = "Telegram.TelegramDesktop"; Recommended = $false }
    @{ Category = "Microsoft Ecosystem"; Name = "Wintoys (MS Store)"; Id = "9P8LTPGCBZXD"; Source = "msstore"; Recommended = $false; Eco = "Microsoft" }

    # --- Gaming Stores & Yayıncı Ekosistemi (Genişletilmiş) ---
    @{ Category = "Gaming"; Name = "GOG Galaxy"; Id = "GOG.Galaxy"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Heroic Games Launcher"; Id = "HeroicGamesLauncher.HeroicGamesLauncher"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "Itch.io"; Id = "ItchIo.Itch"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "CurseForge"; Id = "Overwolf.CurseForge"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Modrinth App"; Id = "Modrinth.ModrinthApp"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "Prism Launcher"; Id = "PrismLauncher.PrismLauncher"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "GeForce NOW"; Id = "Nvidia.GeForceNow"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Gaming"; Name = "Roblox"; Id = "Roblox.Roblox"; Recommended = $false; Eco = "Gaming" }

    # --- Ek Tarayıcılar ---
    @{ Category = "Browser"; Name = "Vivaldi"; Id = "VivaldiTechnologies.Vivaldi"; Recommended = $false }
    @{ Category = "Browser"; Name = "Opera"; Id = "Opera.Opera"; Recommended = $false }
    @{ Category = "Browser"; Name = "LibreWolf"; Id = "LibreWolf.LibreWolf"; Recommended = $false; GH = $true }
    @{ Category = "Browser"; Name = "Zen Browser"; Id = "Zen-Team.Zen-Browser"; Recommended = $false; GH = $true }
    @{ Category = "Browser"; Name = "Floorp"; Id = "Ablaze.Floorp"; Recommended = $false; GH = $true }
    @{ Category = "Browser"; Name = "Waterfox"; Id = "Waterfox.Waterfox"; Recommended = $false }
    @{ Category = "Browser"; Name = "Mullvad Browser"; Id = "MullvadVPN.MullvadBrowser"; Recommended = $false }

    # --- Ek İletişim ---
    @{ Category = "Communication"; Name = "Zoom"; Id = "Zoom.Zoom"; Recommended = $false }
    @{ Category = "Communication"; Name = "Slack"; Id = "SlackTechnologies.Slack"; Recommended = $false }
    @{ Category = "Communication"; Name = "Signal"; Id = "OpenWhisperSystems.Signal"; Recommended = $false; GH = $true }
    @{ Category = "Communication"; Name = "Microsoft Teams"; Id = "Microsoft.Teams"; Recommended = $false; Eco = "Microsoft" }
    @{ Category = "Communication"; Name = "Element"; Id = "Element.Element"; Recommended = $false; GH = $true }
    @{ Category = "Communication"; Name = "Proton Mail"; Id = "Proton.ProtonMail"; Recommended = $false }
    @{ Category = "Communication"; Name = "Betterbird"; Id = "Betterbird.Betterbird"; Recommended = $false; GH = $true }

    # --- Ek Geliştirme & Runtime ---
    @{ Category = "Development"; Name = "Cursor"; Id = "Anysphere.Cursor"; Recommended = $false }
    @{ Category = "Development"; Name = "Docker Desktop"; Id = "Docker.DockerDesktop"; Recommended = $false }
    @{ Category = "Development"; Name = "Postman"; Id = "Postman.Postman"; Recommended = $false }
    @{ Category = "Development"; Name = "DBeaver Community"; Id = "dbeaver.dbeaver"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Sublime Text 4"; Id = "SublimeHQ.SublimeText.4"; Recommended = $false }
    @{ Category = "Development"; Name = "Neovim"; Id = "Neovim.Neovim"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "FileZilla Client"; Id = "TimKosse.FileZilla.Client"; Recommended = $false }
    @{ Category = "Development"; Name = "WinSCP"; Id = "WinSCP.WinSCP"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "PuTTY"; Id = "PuTTY.PuTTY"; Recommended = $false }
    @{ Category = "Development"; Name = "WinMerge"; Id = "WinMerge.WinMerge"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Go (Golang)"; Id = "GoLang.Go"; Recommended = $false }
    @{ Category = "Development"; Name = "Rust (rustup)"; Id = "Rustlang.Rustup"; Recommended = $false }
    @{ Category = "Development"; Name = "CMake"; Id = "Kitware.CMake"; Recommended = $false }
    @{ Category = "Development"; Name = "OpenJDK 21 (Temurin)"; Id = "EclipseAdoptium.Temurin.21.JDK"; Recommended = $false }
    @{ Category = "Development"; Name = "Amazon Corretto 17"; Id = "Amazon.Corretto.17.JDK"; Recommended = $false }
    @{ Category = "Development"; Name = "Arduino IDE 2"; Id = "ArduinoSA.IDE.stable"; Recommended = $false }
    @{ Category = "Development"; Name = "Visual Studio 2022 Community"; Id = "Microsoft.VisualStudio.2022.Community"; Recommended = $false; Eco = "Microsoft" }

    # --- Ek Doküman & Notlar ---
    @{ Category = "Document"; Name = "LibreOffice"; Id = "TheDocumentFoundation.LibreOffice"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Foxit PDF Reader"; Id = "Foxit.FoxitReader"; Recommended = $false }
    @{ Category = "Document"; Name = "PDF24 Creator"; Id = "geeksoftwareGmbH.PDF24Creator"; Recommended = $false }
    @{ Category = "Document"; Name = "PDFgear"; Id = "PDFgear.PDFgear"; Recommended = $false }
    @{ Category = "Document"; Name = "draw.io Desktop"; Id = "JGraph.Draw"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Joplin"; Id = "Joplin.Joplin"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Zotero"; Id = "DigitalScholar.Zotero"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Simplenote"; Id = "Automattic.Simplenote"; Recommended = $false; GH = $true }

    # --- Ek Multimedya & Görsel ---
    @{ Category = "Multimedia"; Name = "Spotify"; Id = "Spotify.Spotify"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "AIMP"; Id = "AIMP.AIMP"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "foobar2000"; Id = "PeterPawlowski.foobar2000"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "MusicBee"; Id = "MusicBee.MusicBee"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "IrfanView"; Id = "IrfanSkiljan.IrfanView"; Recommended = $false }
    @{ Category = "Multimedia"; Name = "Greenshot"; Id = "Greenshot.Greenshot"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "ImageGlass"; Id = "DuongDieuPhap.ImageGlass"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Shotcut"; Id = "Meltytech.Shotcut"; Recommended = $false; GH = $true; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "Kdenlive"; Id = "KDE.Kdenlive"; Recommended = $false; GH = $true; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "mpv"; Id = "mpv.net"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "nomacs"; Id = "nomacs.nomacs"; Recommended = $false; GH = $true }

    # --- Ek Güvenlik, Ağ & Pro Araçlar ---
    @{ Category = "Pro Tools"; Name = "Wireshark"; Id = "WiresharkFoundation.Wireshark"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "Nmap"; Id = "Insecure.Nmap"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "Tailscale"; Id = "Tailscale.Tailscale"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "WireGuard"; Id = "WireGuard.WireGuard"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "balenaEtcher"; Id = "Balena.Etcher"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "Oracle VirtualBox"; Id = "Oracle.VirtualBox"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "Malwarebytes"; Id = "Malwarebytes.Malwarebytes"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "GPU-Z"; Id = "TechPowerUp.GPU-Z"; Recommended = $false; Eco = "Gaming" }

    # --- Ek Yardımcı Araçlar & Depolama ---
    @{ Category = "Utilities"; Name = "PeaZip"; Id = "Giorgiotani.Peazip"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "TeraCopy"; Id = "CodeSector.TeraCopy"; Recommended = $false }
    @{ Category = "Utilities"; Name = "TreeSize Free"; Id = "JAMSoftware.TreeSize.Free"; Recommended = $false }
    @{ Category = "Utilities"; Name = "WinDirStat"; Id = "WinDirStat.WinDirStat"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Open-Shell"; Id = "Open-Shell.Open-Shell-Menu"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Parsec"; Id = "Parsec.Parsec"; Recommended = $false }
    @{ Category = "Utilities"; Name = "TranslucentTB"; Id = "CharlesMilette.TranslucentTB"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Dropbox"; Id = "Dropbox.Dropbox"; Recommended = $false }
    @{ Category = "Utilities"; Name = "Proton Drive"; Id = "Proton.ProtonDrive"; Recommended = $false }
    @{ Category = "Utilities"; Name = "Proton Pass"; Id = "Proton.ProtonPass"; Recommended = $false }
    @{ Category = "Utilities"; Name = "1Password"; Id = "AgileBits.1Password"; Recommended = $false }
    @{ Category = "Utilities"; Name = "KeePass 2"; Id = "DominikReichl.KeePass"; Recommended = $false }
    @{ Category = "Utilities"; Name = "TeamViewer"; Id = "TeamViewer.TeamViewer"; Recommended = $false }
    @{ Category = "Utilities"; Name = "RustDesk"; Id = "RustDesk.RustDesk"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "ImgBurn"; Id = "LIGHTNINGUK.ImgBurn"; Recommended = $false }
    @{ Category = "Communication"; Name = "Mumble"; Id = "Mumble.Mumble.Client"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Communication"; Name = "TeamSpeak 3"; Id = "TeamSpeakSystems.TeamSpeakClient"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Communication"; Name = "Vesktop (Discord Mod)"; Id = "Vencord.Vesktop"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Communication"; Name = "Chatterino (Twitch Chat)"; Id = "Chatterino.Chatterino"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Multimedia"; Name = "Streamlabs Desktop"; Id = "Streamlabs.Streamlabs"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "Elgato Stream Deck"; Id = "Elgato.StreamDeck"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "Elgato Camera Hub"; Id = "Elgato.CameraHub"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "Voicemeeter"; Id = "VB-Audio.Voicemeeter"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "Voicemeeter Banana"; Id = "VB-Audio.Voicemeeter.Banana"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Multimedia"; Name = "FFmpeg"; Id = "Gyan.FFmpeg"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Pro Tools"; Name = "RivaTuner (RTSS)"; Id = "Guru3D.RTSS"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "AIDA64 Extreme"; Id = "FinalWire.AIDA64.Extreme"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "OpenRGB"; Id = "OpenRGB.OpenRGB"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Pro Tools"; Name = "SignalRGB"; Id = "WhirlwindFX.SignalRGB"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "Logitech G HUB"; Id = "Logitech.GHUB"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "Corsair iCUE 5"; Id = "Corsair.iCUE.5"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "SteelSeries GG"; Id = "SteelSeries.GG"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "G-Helper (ASUS)"; Id = "seerge.g-helper"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Pro Tools"; Name = "Process Lasso"; Id = "Bitsum.ProcessLasso"; Recommended = $false; Eco = "Gaming" }
    @{ Category = "Pro Tools"; Name = "NVCleanstall"; Id = "TechPowerUp.NVCleanstall"; Recommended = $false; Eco = "Gaming" }
)

# ==============================================================================
# 2. GİZLİLİK (SHUTUP10++ TARZI) GERÇEK KAYIT DEFTERİ KATALOĞU (40 Ayar)
#    Rec: "Yes" (Yeşil / Önerilen), "Limited" (Sarı / Koşullu), "No" (Kırmızı / Dikkat)
# ==============================================================================
$script:PrivacyCatalog = @(
    # Gizlilik & Reklam (Privacy)
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Reklam kimliğini ve kişiselleştirmeyi kapat"; EN="Disable advertising ID and ad tracking"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo"; Name="Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Başlat menüsündeki önerileri kapat"; EN="Disable suggestions in Start Menu"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SubscribedContent-338388Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Windows kullanırken ipuçları ve önerileri kapat"; EN="Disable Windows tips and tricks suggestions"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SoftLandingEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Ayarlar uygulamasında önerilen içeriği kapat"; EN="Disable suggested content in Settings app"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SubscribedContent-338393Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Kilit ekranı reklam ve ipuçlarını kapat"; EN="Disable lock screen tips and spotlight overlays"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="RotatingLockScreenOverlayEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Cihaz kurulumu tamamlama önerilerini kapat"; EN="Disable device setup welcome suggestions"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement"; Name="ScoobeSystemSettingEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Yazma bilgilerinin Microsoft'a iletilmesini kapat"; EN="Disable sending typing info to Microsoft"; Path="HKCU:\Software\Microsoft\Input\TIPC"; Name="Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Yes"; Admin=$false; TR="Otomatik önerilen uygulama kurulumunu kapat"; EN="Disable silent app installations"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SilentInstalledAppsEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Limited"; Admin=$false; TR="Uygulama bildirimlerini devre dışı bırak"; EN="Disable app toast notifications"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"; Name="ToastEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Gizlilik"; Rec="Limited"; Admin=$false; TR="Tarayıcıların dil listesine erişimini kapat"; EN="Disable website access to language list"; Path="HKCU:\Control Panel\International\User Profile"; Name="HttpAcceptLanguageOptOut"; Val=1; Def=0; Type="DWord" }

    # Etkinlik & Pano (Activity & Clipboard)
    @{ Cat="Pano & Etkinlik"; Rec="Yes"; Admin=$false; TR="Pano geçmişi saklanmasını devre dışı bırak"; EN="Disable clipboard history storage"; Path="HKCU:\Software\Microsoft\Clipboard"; Name="EnableClipboardHistory"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Pano & Etkinlik"; Rec="Yes"; Admin=$true;  TR="Etkinlik geçmişi (Activity Feed) kapat"; EN="Disable Activity Feed history"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name="EnableActivityFeed"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Pano & Etkinlik"; Rec="Yes"; Admin=$true;  TR="Kullanıcı etkinliklerinin yayınlanmasını kapat"; EN="Disable publishing user activities"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name="PublishUserActivities"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Pano & Etkinlik"; Rec="Yes"; Admin=$true;  TR="Etkinliklerin buluta yüklenmesini kapat"; EN="Disable uploading user activities"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name="UploadUserActivities"; Val=0; Def=$null; Type="DWord" }

    # Uygulamalarda Gizlilik (App Privacy)
    @{ Cat="Uygulama İzinleri"; Rec="Yes"; Admin=$false; TR="Uygulama başlatma takibini kapat (Start_TrackProgs)"; EN="Disable app launch tracking"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="Start_TrackProgs"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Uygulama İzinleri"; Rec="Yes"; Admin=$false; TR="Arka plan uygulamalarını kullanıcı bazlı kapat"; EN="Disable background apps for current user"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"; Name="GlobalUserDisabled"; Val=1; Def=0; Type="DWord" }
    @{ Cat="Uygulama İzinleri"; Rec="Yes"; Admin=$true;  TR="Tanılama bilgilerine uygulama erişimini kapat"; EN="Deny app access to diagnostic info"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Konum erişimini tüm uygulamalar için kapat"; EN="Deny location access for all apps"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Kamera erişimini tüm uygulamalar için kapat"; EN="Deny camera access for all apps"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="No"; Admin=$true; TR="Mikrofon erişimini kapat (Discord/oyunları etkiler!)"; EN="Deny microphone access (breaks Discord/games!)"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Kişiler (Contacts) erişimini kapat"; EN="Deny app access to Contacts"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Takvim erişimini kapat"; EN="Deny app access to Calendar"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="E-posta erişimini kapat"; EN="Deny app access to Email"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Arama geçmişi erişimini kapat"; EN="Deny app access to Call History"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }
    @{ Cat="Uygulama İzinleri"; Rec="Limited"; Admin=$true; TR="Mesajlaşma erişimini kapat"; EN="Deny app access to Messaging"; Path="HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat"; Name="Value"; Val="Deny"; Def="Allow"; Type="String" }

    # Yapay Zekâ & Copilot (AI)
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$false; TR="Windows Copilot'u devre dışı bırak"; EN="Disable Windows Copilot"; Path="HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot"; Name="TurnOffWindowsCopilot"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$false; TR="Windows AI veri analizini (Recall) kapat"; EN="Disable Windows AI data analysis (Recall)"; Path="HKCU:\Software\Policies\Microsoft\Windows\WindowsAI"; Name="DisableAIDataAnalysis"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true;  TR="Uygulamaların AI veri analizine erişimini kapat"; EN="Disable system AI data analysis policy"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name="AllowRecallEnablement"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true;  TR="Copilot'u makine düzeyinde kapat"; EN="Disable Copilot machine-wide"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"; Name="TurnOffWindowsCopilot"; Val=1; Def=$null; Type="DWord" }

    # Arama & Görev Çubuğu (Search)
    @{ Cat="Arama & Görev Çubuğu"; Rec="Yes"; Admin=$false; TR="Arama kutusunda Bing web önerilerini kapat"; EN="Disable Bing web suggestions in Search"; Path="HKCU:\Software\Policies\Microsoft\Windows\Explorer"; Name="DisableSearchBoxSuggestions"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="Arama & Görev Çubuğu"; Rec="Yes"; Admin=$false; TR="Widgets / Haberler butonunu gizle"; EN="Hide Taskbar Widgets / News button"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="TaskbarDa"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Arama & Görev Çubuğu"; Rec="Yes"; Admin=$false; TR="Chat / Teams butonunu gizle"; EN="Hide Taskbar Chat / Teams button"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="TaskbarMn"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Arama & Görev Çubuğu"; Rec="Yes"; Admin=$true;  TR="Bulut tabanlı aramayı (Cortana) kapat"; EN="Disable Cortana / cloud search policy"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; Name="AllowCortana"; Val=0; Def=$null; Type="DWord" }

    # Telemetri & Sistem (Telemetry)
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="Windows Telemetri seviyesini 0 yap"; EN="Set Windows Telemetry level to 0"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name="AllowTelemetry"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="Müşteri Deneyimi Geliştirme (CEIP) kapat"; EN="Disable Consumer Features / CEIP"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"; Name="DisableWindowsConsumerFeatures"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="Geri bildirim sıklığını kapat"; EN="Disable Windows Feedback prompts"; Path="HKCU:\Software\Microsoft\Siuf\Rules"; Name="NumberOfSIUFInPeriod"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="Windows Hata Raporlamayı (WER) kapat"; EN="Disable Windows Error Reporting (WER)"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting"; Name="Disabled"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="P2P Güncelleme Dağıtımını (DO) kapat"; EN="Disable Delivery Optimization (P2P)"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"; Name="DODownloadMode"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="WPBT BIOS yazılım enjeksiyonunu engelle"; EN="Disable WPBT firmware executable injection"; Path="HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager"; Name="DisableWpbtExecution"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="Telemetri & Sistem"; Rec="Yes"; Admin=$true;  TR="Güvenli önyükleme / Uzaktan Yardım kapat"; EN="Disable Remote Assistance invitations"; Path="HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance"; Name="fAllowToGetHelp"; Val=0; Def=1; Type="DWord" }
    # Ek Doğrulanmış Gizlilik & AI/Edge/Arama Ayarları
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true; TR="Windows AI Recall Analizini Kapat"; EN="Disable Windows AI Recall Analysis"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name="DisableAIDataAnalysis"; Val=1; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true; TR="Edge Kenar Çubuğu / Copilot Kapat"; EN="Disable Edge Sidebar & Copilot"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="HubsSidebarEnabled"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true; TR="Edge Tanılama Verisini Kapat"; EN="Disable Edge Diagnostic Data"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="DiagnosticData"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true; TR="Edge Kişiselleştirilmiş Reklamları Kapat"; EN="Disable Edge Personalization Ads"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="PersonalizationReportingEnabled"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="AI & Copilot"; Rec="Yes"; Admin=$true; TR="Edge Alışveriş Asistanını Kapat"; EN="Disable Edge Shopping Assistant"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name="EdgeShoppingAssistantEnabled"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Explorer & UI"; Rec="Yes"; Admin=$false; TR="Dosya Gezgini Senkron Reklamlarını Kapat"; EN="Disable Explorer Sync Provider Ads"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="ShowSyncProviderNotifications"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Explorer & UI"; Rec="Yes"; Admin=$false; TR="Kilit Ekranı İpuçlarını Kapat"; EN="Disable Lock Screen Fun Facts & Tips"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SubscribedContent-338387Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Explorer & UI"; Rec="Yes"; Admin=$false; TR="Karşılama Ekranı Deneyimini Kapat"; EN="Disable Windows Welcome Experience"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SubscribedContent-310093Enabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Explorer & UI"; Rec="Yes"; Admin=$false; TR="Başlat Menüsü Önerilen Uygulamaları Kapat"; EN="Disable Start Menu Suggested Apps"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name="SystemPaneSuggestionsEnabled"; Val=0; Def=1; Type="DWord" }
    @{ Cat="Telemetry"; Rec="Limited"; Admin=$true; TR="Windows Hata Raporlamayı Kapat (WER)"; EN="Disable Windows Error Reporting (WER)"; Path="HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting"; Name="Disabled"; Val=1; Def=0; Type="DWord" }
    @{ Cat="Telemetry"; Rec="Yes"; Admin=$true; TR="CEIP Müşteri Deneyimi Programını Kapat"; EN="Disable CEIP Telemetry Program"; Path="HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows"; Name="CEIPEnable"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="Search & Cloud"; Rec="Yes"; Admin=$true; TR="Bulut Tabanlı Arama Sonuçlarını Kapat"; EN="Disable Cloud Search Content"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"; Name="AllowCloudSearch"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="System"; Rec="Yes"; Admin=$false; TR="Otomatik Oynatma (AutoPlay) Kapat"; EN="Disable AutoPlay for All Media"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers"; Name="DisableAutoplay"; Val=1; Def=0; Type="DWord" }
    @{ Cat="System"; Rec="Yes"; Admin=$true; TR="Wi-Fi Sense Otomatik Bağlantıyı Kapat"; EN="Disable Wi-Fi Sense Reporting"; Path="HKLM:\SOFTWARE\Microsoft\WcmSvc\wifinetworkmanager\config"; Name="AutoConnectAllowedOEM"; Val=0; Def=1; Type="DWord" }
    @{ Cat="System"; Rec="No"; Admin=$true; TR="Windows SmartScreen Kapat (Riskli)"; EN="Disable Windows SmartScreen (Risky)"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name="EnableSmartScreen"; Val=0; Def=$null; Type="DWord" }
    @{ Cat="System"; Rec="Limited"; Admin=$true; TR="Windows Update Otomatik Sürücü Hariç Tut"; EN="Exclude Drivers from Windows Update"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"; Name="ExcludeWUDriversInQualityUpdate"; Val=1; Def=$null; Type="DWord" }

)

$script:TweakMeta = @{
    "TwRestorePoint"      = @{ Risk = "Safe";     TR = "İşlem öncesi Sistem Geri Yükleme Noktası oluşturur."; EN = "Creates a System Restore Point before changes." }
    "TwTempFiles"         = @{ Risk = "Safe";     TR = "1 günden eski geçici dosyaları temizler."; EN = "Removes temporary files older than 1 day." }
    "TwDiskCleanup"       = @{ Risk = "Safe";     TR = "Windows Disk Temizleme aracını (cleanmgr) açar."; EN = "Opens Windows Disk Cleanup utility." }
    "TwEndTaskRightClick" = @{ Risk = "Safe";     TR = "Görev çubuğunda sağ tıkla 'Görevi Sonlandır' açar."; EN = "Adds 'End Task' to taskbar right-click menu." }
    "TwFolderDiscovery"   = @{ Risk = "Safe";     TR = "Otomatik klasör görünümü değiştirmeyi durdurur."; EN = "Stops automatic folder template changes." }
    "TwClassicRightClick" = @{ Risk = "Safe";     TR = "Windows 10 tarzı klasik tam sağ tık menüsünü açar."; EN = "Restores classic Windows 10 context menu." }
    "DbExplorerHome"      = @{ Risk = "Safe";     TR = "Explorer'ın 'Bu Bilgisayar' ile açılmasını sağlar."; EN = "Opens File Explorer directly to 'This PC'." }
    "TwSearchIndexing"    = @{ Risk = "Advanced"; TR = "Arama dizinleme servisini (WSearch) kapatır."; EN = "Disables WSearch indexing service." }
}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ASTR WinUtil v20 — Sistem Sağlığı &amp; Donanım — by Ahmet Seval"
        Height="860" Width="1240"
        MinHeight="720" MinWidth="1020"
        WindowStartupLocation="CenterScreen"
        Background="#111318"
        FontFamily="Segoe UI"
        Foreground="#F8FAFC">
    <Window.Resources>
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Margin" Value="0,3,0,3"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>
        <Style TargetType="Button" x:Key="WinBtn">
            <Setter Property="Background" Value="#1E222B"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="11,6"/>
            <Setter Property="BorderBrush" Value="#3F4654"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Margin" Value="0,2,0,2"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#2A2F3A"/>
                                <Setter Property="BorderBrush" Value="#E30A17"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter Property="Background" Value="#181B22"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="Button" x:Key="PrimaryBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#C8102E"/>
            <Setter Property="BorderBrush" Value="#E30A17"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Padding" Value="14,6"/>
        </Style>
        <Style TargetType="Button" x:Key="GreenBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#065F46"/>
            <Setter Property="BorderBrush" Value="#22C55E"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
        </Style>
        <Style TargetType="Button" x:Key="WarnBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#451A03"/>
            <Setter Property="BorderBrush" Value="#F59E0B"/>
            <Setter Property="Foreground" Value="#FDE68A"/>
        </Style>
        <Style TargetType="Button" x:Key="DangerBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#3B1219"/>
            <Setter Property="Foreground" Value="#FCA5A5"/>
            <Setter Property="BorderBrush" Value="#B91C1C"/>
        </Style>
        <Style TargetType="TabItem">
            <Setter Property="Foreground" Value="#CBD5E1"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="14,6"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Background="#1A1D24" BorderBrush="#3F4654" BorderThickness="1" Margin="0,0,5,0" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#C8102E"/>
                                <Setter TargetName="Border" Property="BorderBrush" Value="#F8FAFC"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Border" Property="BorderBrush" Value="#E30A17"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="#161B26"/>
            <Setter Property="BorderBrush" Value="#3F4654"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton Name="ToggleButton" Focusable="False" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press">
                                <ToggleButton.Template>
                                    <ControlTemplate TargetType="ToggleButton">
                                        <Border Background="#161B26" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="4" Padding="6,2,18,2">
                                            <ContentPresenter VerticalAlignment="Center" HorizontalAlignment="Left"/>
                                        </Border>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                                <ContentPresenter IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" TextBlock.Foreground="#FFFFFF"/>
                            </ToggleButton>
                            <TextBlock Text="▾" Foreground="#94A3B8" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,6,0" IsHitTestVisible="False" FontSize="10"/>
                            <Popup Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Slide">
                                <Border Background="#161B26" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="4" MinWidth="{TemplateBinding ActualWidth}">
                                    <ScrollViewer MaxHeight="180"><ItemsPresenter/></ScrollViewer>
                                </Border>
                            </Popup>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ComboBoxItem">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="#161B26"/>
            <Setter Property="Padding" Value="8,4"/>
        </Style>
    </Window.Resources>

    <Grid Name="RootGrid" Margin="0">
        <Grid.LayoutTransform>
            <ScaleTransform x:Name="UiScale" ScaleX="1" ScaleY="1"/>
        </Grid.LayoutTransform>
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="236"/>
            <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <!-- SOL DİKEY NAVİGASYON PANELİ (ÖZGÜN ASTR TASARIMI) -->
        <Border Name="HeaderBorder" Grid.Column="0" Background="#0C0F14" BorderBrush="#C8102E" BorderThickness="0,0,2,0" Padding="14,16">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <!-- Logo & Marka: Ay-Yıldız + Büyük A & S -->
                <StackPanel Grid.Row="0" Margin="0,0,0,14">
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,0,8">
                        <Border Background="#E30A17" Width="46" Height="30" CornerRadius="4" BorderBrush="#FFFFFF" BorderThickness="1" Margin="0,0,10,0">
                            <Canvas Width="46" Height="30">
                                <Ellipse Fill="#FFFFFF" Width="15" Height="15" Canvas.Left="9" Canvas.Top="7.5"/>
                                <Ellipse Fill="#E30A17" Width="12" Height="12" Canvas.Left="12.5" Canvas.Top="9"/>
                                <Polygon Fill="#FFFFFF" Points="28.5,11 29.6,14 32.8,14.1 30.3,15.9 31.1,19 28.5,17.2 25.9,19 26.7,15.9 24.2,14.1 27.4,14"/>
                            </Canvas>
                        </Border>
                        <StackPanel VerticalAlignment="Center">
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="A" FontSize="24" FontWeight="ExtraBold" Foreground="#FFFFFF"/>
                                <TextBlock Text="S" FontSize="24" FontWeight="ExtraBold" Foreground="#FFFFFF"/>
                                <TextBlock Text="TR" FontSize="15" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Bottom" Margin="2,0,0,3"/>
                            </StackPanel>
                            <TextBlock Text="WinUtil v20 • Ahmet Seval" FontSize="9.5" Foreground="#94A3B8" Margin="0,-3,0,0"/>
                        </StackPanel>
                    </StackPanel>
                    <TextBlock Name="TxtAppSubtitle" Text="Özgün Sistem Sağlığı, Gizlilik &amp; Kurulum Merkezi" FontSize="10.2" Foreground="#94A3B8" TextWrapping="Wrap"/>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                        <Border Name="FreeBadge" Background="#0C4A6E" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="10" Padding="8,2" HorizontalAlignment="Left">
                            <TextBlock Name="FreeBadgeText" Text="100% Ücretsiz" FontSize="10" FontWeight="SemiBold" Foreground="#BAE6FD"/>
                        </Border>
                        <Button Name="BtnVersionNotes" Content="v20" Style="{StaticResource WinBtn}" Padding="7,1" FontSize="10" Margin="6,0,0,0" ToolTip="Sürüm notlarını görüntüle"/>
                    </StackPanel>
                </StackPanel>

                <Border Grid.Row="1" Height="1" Background="#1F2430" Margin="0,0,0,12"/>

                <!-- Dikey Menü Butonları -->
                <StackPanel Grid.Row="2">
                    <Button Name="NavSystem"  Content="♥  Sağlık &amp; Donanım"   HorizontalContentAlignment="Left" Background="#C8102E" Foreground="#FFFFFF" BorderBrush="#FFFFFF" BorderThickness="1,0,0,0" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavPrivacy" Content="🛡  Gizlilik (ShutUp10)" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"       Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavInstall" Content="📦  Uygulama Kur"        HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"       Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavTweaks"  Content="⚡  Ayarlar &amp; Servisler" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"   Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavConfig"  Content="🌐  DNS &amp; Onarım"       HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"       Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavUpdates" Content="🔄  Güncelleme &amp; Yedek" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"      Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                </StackPanel>

                <!-- Alt Kontrol Merkezi (Yetki / Dil / Tema / Yakınlaştırma) -->
                <StackPanel Grid.Row="3">
                    <Border Height="1" Background="#1F2430" Margin="0,8,0,10"/>
                    <Border Name="AdminBadge" Background="#334155" CornerRadius="6" Padding="8,5" Margin="0,0,0,8">
                        <TextBlock Name="AdminBadgeText" Text="Yetki..." FontSize="10.8" FontWeight="SemiBold" Foreground="#FFFFFF" HorizontalAlignment="Center"/>
                    </Border>
                    <Grid Margin="0,0,0,6">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="6"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnLangTR" Grid.Column="0" Content="TR" Style="{StaticResource PrimaryBtn}" Padding="6,5" FontSize="11.5"/>
                        <Button Name="BtnLangEN" Grid.Column="2" Content="EN" Style="{StaticResource WinBtn}" Padding="6,5" FontSize="11.5"/>
                    </Grid>
                    <Button Name="BtnThemeCycle" Content="Tema: Koyu" Style="{StaticResource WinBtn}" Padding="8,5" FontSize="11" Margin="0,0,0,6" ToolTip="Koyu / Açık / Otomatik tema değiştir"/>
                    <Grid>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="4"/>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="4"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnZoomOut"   Grid.Column="0" Content="A-"   Style="{StaticResource WinBtn}" Padding="4,4" FontSize="11" ToolTip="Küçült (Ctrl + Tekerlek)"/>
                        <Button Name="BtnZoomReset" Grid.Column="2" Content="100%" Style="{StaticResource WinBtn}" Padding="2,4" FontSize="10.5" ToolTip="Yakınlaştırmayı sıfırla"/>
                        <Button Name="BtnZoomIn"    Grid.Column="4" Content="A+"   Style="{StaticResource WinBtn}" Padding="4,4" FontSize="11" ToolTip="Büyüt (Ctrl + Tekerlek)"/>
                    </Grid>
                </StackPanel>
            </Grid>
        </Border>

        <!-- SAĞ ANA ÇALIŞMA ALANI -->
        <Grid Grid.Column="1" Margin="12,10,12,10">
            <Grid.RowDefinitions>
                <RowDefinition Height="*"/>
                <RowDefinition Height="118"/>
            </Grid.RowDefinitions>

            <!-- SEKMELER (ÜST ŞERİT GİZLİ — SOL MENÜ İLE KONTROL EDİLİR) -->
            <TabControl Name="MainTabControl" Grid.Row="0" Background="Transparent" BorderThickness="0" Margin="0,0,0,8">
                <TabControl.ItemContainerStyle>
                    <Style TargetType="TabItem">
                        <Setter Property="Visibility" Value="Collapsed"/>
                    </Style>
                </TabControl.ItemContainerStyle>

            <!-- SEKME 1: SAĞLIK & DONANIM ÖZETİ (GRAFİKSEL DASHBOARD) -->
            <TabItem Name="TabSystem" Header="Sağlık &amp; Donanım" IsSelected="True">
                <Border Background="#151820" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="12" Margin="0,8,0,0">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel Margin="0,0,4,0">
                            <!-- Sağlık Puanı & Hızlı Aksiyon Barı -->
                            <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="8" Padding="12,10" Margin="0,0,0,10">
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>

                                    <!-- Skor Dairesi -->
                                    <Border Name="ScoreBadge" Grid.Column="0" Width="64" Height="64" CornerRadius="32" Background="#052E16" BorderBrush="#22C55E" BorderThickness="3" Margin="0,0,12,0" VerticalAlignment="Center">
                                        <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                                            <TextBlock Name="ValHealthScore" Text="--" FontSize="20" FontWeight="Bold" Foreground="#FFFFFF" HorizontalAlignment="Center"/>
                                            <TextBlock Text="/100" FontSize="9" Foreground="#94A3B8" HorizontalAlignment="Center" Margin="0,-3,0,0"/>
                                        </StackPanel>
                                    </Border>

                                    <!-- Başlık + Progress + Rozetler -->
                                    <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="0,0,12,0">
                                        <TextBlock Name="LblSysHeader" Text="Sistem Sağlığı, BIOS ve Donanım Tanılama" FontSize="14.5" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        <ProgressBar Name="BarHealthScore" Height="7" Minimum="0" Maximum="100" Value="0" Background="#252A36" Foreground="#22C55E" BorderThickness="0" Margin="0,5,0,6"/>
                                        <StackPanel Orientation="Horizontal">
                                            <Border Background="#3B0A14" BorderBrush="#EF4444" BorderThickness="1" CornerRadius="4" Padding="7,2" Margin="0,0,6,0">
                                                <TextBlock Name="BadgeCritCount" Text="● 0 Kritik" FontSize="10.5" FontWeight="SemiBold" Foreground="#FCA5A5"/>
                                            </Border>
                                            <Border Background="#3B2506" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="4" Padding="7,2" Margin="0,0,6,0">
                                                <TextBlock Name="BadgeWarnCount" Text="▲ 0 Uyarı" FontSize="10.5" FontWeight="SemiBold" Foreground="#FCD34D"/>
                                            </Border>
                                            <Border Background="#052E16" BorderBrush="#22C55E" BorderThickness="1" CornerRadius="4" Padding="7,2">
                                                <TextBlock Name="BadgeOkCount" Text="✓ 0 İyi" FontSize="10.5" FontWeight="SemiBold" Foreground="#86EFAC"/>
                                            </Border>
                                        </StackPanel>
                                    </StackPanel>

                                    <!-- Sağ Aksiyon Butonları -->
                                    <WrapPanel Grid.Column="2" HorizontalAlignment="Right" VerticalAlignment="Center" MaxWidth="460">
                                        <Button Name="BtnDrvAmd"    Content="AMD Sürücü" Style="{StaticResource WinBtn}" Margin="0,0,4,4" Padding="8,5" FontSize="10.5"/>
                                        <Button Name="BtnDrvNvidia" Content="NVIDIA Sürücü" Style="{StaticResource WinBtn}" Margin="0,0,4,4" Padding="8,5" FontSize="10.5"/>
                                        <Button Name="BtnDrvIntel"  Content="Intel Sürücü" Style="{StaticResource WinBtn}" Margin="0,0,6,4" Padding="8,5" FontSize="10.5"/>
                                        <Button Name="BtnOpenHWiNFO" Content="Fan RPM / Sıcaklık" Style="{StaticResource WinBtn}" Margin="0,0,6,4" Padding="10,5" FontSize="11"/>
                                        <Button Name="BtnOpenTaskMgr" Content="Görev Yöneticisi" Style="{StaticResource WinBtn}" Margin="0,0,6,4" Padding="10,5" FontSize="11"/>
                                        <Button Name="BtnRefreshSys" Content="Yeniden Tara" Style="{StaticResource GreenBtn}" Margin="0,0,0,4" Padding="11,5" FontSize="11"/>
                                    </WrapPanel>
                                </Grid>
                            </Border>

                            <!-- 4 Modern KPI Kartı -->
                            <Grid Margin="0,0,0,10">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="10"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <!-- Anakart & BIOS -->
                                <Border Grid.Column="0" Background="#10131A" BorderBrush="#C8102E" BorderThickness="1" CornerRadius="8" Padding="10">
                                    <StackPanel>
                                        <TextBlock Name="LblCardMobo" Text="ANAKART &amp; BIOS" FontSize="10" FontWeight="Bold" Foreground="#F1F5F9"/>
                                        <TextBlock Name="ValMobo" Text="..." FontSize="12" FontWeight="Bold" Foreground="#FFFFFF" TextTrimming="CharacterEllipsis" Margin="0,3,0,2"/>
                                        <TextBlock Name="SubMobo" Text="..." FontSize="10" Foreground="#94A3B8" TextTrimming="CharacterEllipsis"/>
                                        <TextBlock Name="TagBiosAge" Text="..." FontSize="10" FontWeight="SemiBold" Foreground="#CBD5E1" Margin="0,4,0,0"/>
                                    </StackPanel>
                                </Border>

                                <!-- İşlemci & GPU -->
                                <Border Grid.Column="2" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="8" Padding="10">
                                    <StackPanel>
                                        <TextBlock Name="LblCardCPU" Text="İŞLEMCİ &amp; EKRAN KARTI" FontSize="10" FontWeight="Bold" Foreground="#38BDF8"/>
                                        <TextBlock Name="ValCPU" Text="..." FontSize="12" FontWeight="Bold" Foreground="#FFFFFF" TextTrimming="CharacterEllipsis" Margin="0,3,0,2"/>
                                        <TextBlock Name="SubCPU" Text="..." FontSize="10" Foreground="#94A3B8" TextTrimming="CharacterEllipsis"/>
                                        <TextBlock Name="TagGpuInfo" Text="..." FontSize="10" FontWeight="SemiBold" Foreground="#CBD5E1" TextTrimming="CharacterEllipsis" Margin="0,4,0,0"/>
                                    </StackPanel>
                                </Border>

                                <!-- RAM / MHz / XMP / Dual-Channel -->
                                <Border Grid.Column="4" Background="#10131A" BorderBrush="#22C55E" BorderThickness="1" CornerRadius="8" Padding="10">
                                    <StackPanel>
                                        <TextBlock Name="LblCardRAM" Text="BELLEK (RAM / XMP / MHz)" FontSize="10" FontWeight="Bold" Foreground="#22C55E"/>
                                        <TextBlock Name="ValRAM" Text="..." FontSize="12" FontWeight="Bold" Foreground="#FFFFFF" TextTrimming="CharacterEllipsis" Margin="0,3,0,2"/>
                                        <ProgressBar Name="BarRamUsage" Height="5" Minimum="0" Maximum="100" Value="0" Background="#252A36" Foreground="#22C55E" BorderThickness="0" Margin="0,2,0,3"/>
                                        <TextBlock Name="SubRAM" Text="..." FontSize="10" Foreground="#94A3B8" TextTrimming="CharacterEllipsis"/>
                                    </StackPanel>
                                </Border>

                                <!-- Windows & Lisans -->
                                <Border Grid.Column="6" Background="#10131A" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="8" Padding="10">
                                    <StackPanel>
                                        <TextBlock Name="LblCardOS" Text="WINDOWS &amp; LİSANS" FontSize="10" FontWeight="Bold" Foreground="#F59E0B"/>
                                        <TextBlock Name="ValOS" Text="..." FontSize="12" FontWeight="Bold" Foreground="#FFFFFF" TextTrimming="CharacterEllipsis" Margin="0,3,0,2"/>
                                        <TextBlock Name="SubOS" Text="..." FontSize="10" Foreground="#94A3B8" TextTrimming="CharacterEllipsis"/>
                                        <TextBlock Name="TagWinLicense" Text="..." FontSize="10" FontWeight="SemiBold" Foreground="#CBD5E1" Margin="0,4,0,0"/>
                                    </StackPanel>
                                </Border>
                            </Grid>

                            <!-- Alt 2 Sütun: Sol (Tanı & BIOS Önerileri Kartları) | Sağ (Grafiksel Disk + Neden Dolu + Süreçler/Startup) -->
                            <!-- V12: PC Performans Testi & Puanı Kartı -->
                            <Border Background="#10131A" BorderBrush="#C8102E" BorderThickness="1" CornerRadius="8" Padding="12,10" Margin="0,0,0,10">
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                        <StackPanel Orientation="Horizontal">
                                            <TextBlock Name="LblBenchTitle" Text="PC Performans Testi &amp; Puanı" FontSize="13" FontWeight="Bold" Foreground="#FFFFFF"/>
                                            <Border Name="BenchScoreBadge" Background="#1E293B" CornerRadius="6" Padding="8,2" Margin="10,0,0,0">
                                                <TextBlock Name="TxtBenchScore" Text="— / 1000" FontSize="11.5" FontWeight="Bold" Foreground="#38BDF8"/>
                                            </Border>
                                        </StackPanel>
                                        <StackPanel Orientation="Horizontal" Margin="0,5,0,2">
                                            <CheckBox Name="ChkBenchCPU" Content="CPU" IsChecked="True" Foreground="#E2E8F0" Margin="0,0,12,0" FontSize="11"/>
                                            <CheckBox Name="ChkBenchRAM" Content="RAM" IsChecked="True" Foreground="#E2E8F0" Margin="0,0,12,0" FontSize="11"/>
                                            <CheckBox Name="ChkBenchDisk" Content="Disk:" IsChecked="True" Foreground="#E2E8F0" Margin="0,0,6,0" FontSize="11"/>
                                            <ComboBox Name="CmbBenchDrive" Width="62" FontSize="11" Background="#161B26" Foreground="#FFFFFF" BorderBrush="#3F4654" VerticalAlignment="Center"/>
                                        </StackPanel>
                                        <TextBlock Name="TxtBenchDetail" Text="Baz: CPU (%40 matematik döngüsü), RAM (%25 bellek kopyalama hızı), Disk (%35 seçili sürücüde 64 MB yazma/okuma)." FontSize="10.5" Foreground="#94A3B8" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                    </StackPanel>
                                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                                        <Button Name="BtnRunBenchmark" Content="⚡ Testi Başlat" Style="{StaticResource PrimaryBtn}" Padding="12,7" Margin="0,0,6,0"/>
                                        <Button Name="BtnExportReport" Content="📄 Rapor Kaydet" Style="{StaticResource WinBtn}" Padding="10,7" Margin="0,0,6,0"/>
                                        <Button Name="BtnOemKey" Content="🔑 Anahtar" Style="{StaticResource WinBtn}" Padding="9,7" Margin="0,0,6,0"/>
                                        <Button Name="BtnGameModeHags" Content="🎮 HAGS/Oyun" Style="{StaticResource WinBtn}" Padding="9,7" Margin="0,0,6,0"/>
                                        <Button Name="BtnBatteryHealth" Content="🔋 Pil" Style="{StaticResource WinBtn}" Padding="9,7" Visibility="Collapsed" ToolTip="Laptop pil sağlığı ve kapasite raporu"/>
                                    </StackPanel>
                                </Grid>
                            </Border>

                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="1.15*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="1*"/>
                                </Grid.ColumnDefinitions>

                                <!-- Sol Panel: Akıllı Tanı Kartları -->
                                <Border Grid.Column="0" Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="10">
                                    <StackPanel>
                                        <TextBlock Name="LblDiagTitle" Text="Otomatik Tanı &amp; Önerilen BIOS / Donanım Kontrolleri" FontSize="12.5" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,8"/>
                                        <StackPanel Name="DiagnosticsPanel"/>
                                    </StackPanel>
                                </Border>

                                <!-- Sağ Panel: Disk Barları + Neden Dolu + RAM/Startup -->
                                <StackPanel Grid.Column="2">
                                    <!-- Disk Doluluk & Sağlık Barları -->
                                    <Border Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="10" Margin="0,0,0,10">
                                        <StackPanel>
                                            <TextBlock Name="LblDiskBarsTitle" Text="Disk Doluluk ve Sağlık Durumu" FontSize="12.5" FontWeight="Bold" Foreground="#38BDF8" Margin="0,0,0,8"/>
                                            <StackPanel Name="DiskBarsPanel"/>
                                        </StackPanel>
                                    </Border>

                                    <!-- En Çok RAM Kullananlar & Otomatik Başlayanlar -->
                                    <Border Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="10">
                                        <StackPanel>
                                            <StackPanel Margin="0,0,0,6">
                                                <TextBlock Name="LblProcStartTitle" Text="Açık Uygulamalar &amp; Görev Yöneticisi" FontSize="12.5" FontWeight="Bold" Foreground="#22C55E" Margin="0,0,0,5"/>
                                                <StackPanel Orientation="Horizontal">
                                                    <Button Name="BtnMiniTmApps" Content="Açık Uygulamalar" Style="{StaticResource PrimaryBtn}" Padding="9,3" FontSize="10.5" Margin="0,0,5,0"/>
                                                    <Button Name="BtnMiniTmStart" Content="Otomatik Başlatma" Style="{StaticResource WinBtn}" Padding="9,3" FontSize="10.5" Margin="0,0,5,0"/>
                                                    <Button Name="BtnMiniTmRefresh" Content="↻" Style="{StaticResource WinBtn}" Padding="8,3" FontSize="10.5" ToolTip="Hızlı Yenile"/>
                                                </StackPanel>
                                            </StackPanel>
                                            <ScrollViewer Name="ScrollMiniTm" MaxHeight="240" VerticalScrollBarVisibility="Auto">
                                                <StackPanel Name="TopAppsPanel"/>
                                            </ScrollViewer>
                                            <Border Height="1" Background="#252A36" Margin="0,6,0,6"/>
                                            <TextBlock Name="TxtStartupSummary" Text="..." FontSize="10.5" Foreground="#CBD5E1" TextWrapping="Wrap" FontFamily="Consolas"/>
                                        </StackPanel>
                                    </Border>
                                </StackPanel>
                            </Grid>
                        </StackPanel>
                    </ScrollViewer>
                </Border>
            </TabItem>

            <!-- SEKME 2: GİZLİLİK (RESMİ O&O SHUTUP10++ MERKEZİ) -->
            <TabItem Name="TabPrivacy" Header="Gizlilik (ShutUp10)">
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="24" Margin="0,8,0,0">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel MaxWidth="820" HorizontalAlignment="Center" VerticalAlignment="Center">
                            <Border Background="#10131A" BorderBrush="#C8102E" BorderThickness="1.5" CornerRadius="12" Padding="26" Margin="0,8,0,16">
                                <StackPanel>
                                    <StackPanel Orientation="Horizontal" Margin="0,0,0,10">
                                        <Border Background="#22C55E" CornerRadius="6" Padding="8,3" Margin="0,0,10,0">
                                            <TextBlock Text="O&amp;O ShutUp10++" FontSize="12" FontWeight="Bold" Foreground="#052E16"/>
                                        </Border>
                                        <TextBlock Name="LblPrivHubBadge" Text="Resmi Taşınabilir Sürüm (346 Ayar)" FontSize="12.5" FontWeight="SemiBold" Foreground="#94A3B8" VerticalAlignment="Center"/>
                                    </StackPanel>
                                    <TextBlock Name="LblPrivHubTitle" Text="Windows Gizlilik ve Telemetri Yönetimi" FontSize="20" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                    <TextBlock Name="LblPrivHubDesc" Text="O&amp;O ShutUp10++ kendi içinde 346 gizlilik ayarını 'Önerilen', 'Minimal', 'Varsayılanları Geri Al' ve yapay zeka (AI/Copilot) kategorileriyle güvenle yönetir. Aşağıdaki butona bastığınızda resmi OOSU10.exe doğrudan oo-software.com üzerinden indirilir ve hemen açılır." FontSize="12.5" Foreground="#CBD5E1" TextWrapping="Wrap" LineHeight="20" Margin="0,0,0,18"/>
                                    <StackPanel Orientation="Horizontal">
                                        <Button Name="BtnRunShutUp10" Content="O&amp;O ShutUp10++ İndir ve Başlat" Style="{StaticResource GreenBtn}" Padding="18,10" FontSize="13.5" Margin="0,0,10,0"/>
                                        <Button Name="BtnOpenShutUpSite" Content="Resmi Web Sitesini Aç" Style="{StaticResource WinBtn}" Padding="14,10" FontSize="12.5"/>
                                    </StackPanel>
                                </StackPanel>
                            </Border>

                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Border Grid.Column="0" Background="#092114" BorderBrush="#22C55E" BorderThickness="1" CornerRadius="8" Padding="14">
                                    <StackPanel>
                                        <TextBlock Name="LblPrivCard1T" Text="● Önerilen (Sadece Güvenli)" FontSize="12.5" FontWeight="Bold" Foreground="#22C55E" Margin="0,0,0,4"/>
                                        <TextBlock Name="LblPrivCard1D" Text="ShutUp10++ içindeki Eylemler menüsünden 'Yalnızca önerilen ayarları uygula' seçeneği çoğu kullanıcı için en dengeli ayardır." FontSize="11" Foreground="#CBD5E1" TextWrapping="Wrap"/>
                                    </StackPanel>
                                </Border>
                                <Border Grid.Column="2" Background="#23190B" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="8" Padding="14">
                                    <StackPanel>
                                        <TextBlock Name="LblPrivCard2T" Text="▲ Orta / Koşullu Ayarlar" FontSize="12.5" FontWeight="Bold" Foreground="#F59E0B" Margin="0,0,0,4"/>
                                        <TextBlock Name="LblPrivCard2D" Text="Kamera, mikrofon veya bildirimleri kapatabileceğinden uygulama bazlı ihtiyacınıza göre seçin." FontSize="11" Foreground="#CBD5E1" TextWrapping="Wrap"/>
                                    </StackPanel>
                                </Border>
                                <Border Grid.Column="4" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="8" Padding="14">
                                    <StackPanel>
                                        <TextBlock Name="LblPrivCard3T" Text="↺ Geri Alma (Yedekli)" FontSize="12.5" FontWeight="Bold" Foreground="#38BDF8" Margin="0,0,0,4"/>
                                        <TextBlock Name="LblPrivCard3D" Text="Değişikliklerden önce sistem geri yükleme noktası oluşturun; ShutUp10++ 'Tüm ayarları geri al' ile her şeyi sıfırlar." FontSize="11" Foreground="#CBD5E1" TextWrapping="Wrap"/>
                                    </StackPanel>
                                </Border>
                            </Grid>

                            <!-- Gizli uyumluluk kontrolleri (eski kod referansları patlamasın diye kapalı tutulur) -->
                            <StackPanel Visibility="Collapsed">
                                <Button Name="PrivLegYes"/><Button Name="PrivLegLim"/><Button Name="PrivLegNo"/>
                                <TextBlock Name="LblPrivSearch"/><TextBox Name="TxtPrivSearch"/><StackPanel Name="PrivacyPanel"/>
                                <Button Name="BtnPrivSelectRec"/><Button Name="BtnPrivClear"/><Button Name="BtnPrivScan"/><Button Name="BtnPrivUndo"/><Button Name="BtnPrivApply"/>
                            </StackPanel>
                        </StackPanel>
                    </ScrollViewer>
                </Border>
            </TabItem>

            <!-- SEKME 3: UYGULAMA KUR (INSTALL) -->
            <TabItem Name="TabInstall" Header="Uygulama Kur">
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,8,0,0">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <StackPanel Grid.Row="0" Margin="0,0,0,8">
                            <!-- EKOSİSTEM HIZLI SEÇİM ÇUBUĞU -->
                            <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="6" Padding="8,6" Margin="0,0,0,8">
                                <WrapPanel VerticalAlignment="Center">
                                    <TextBlock Name="LblEcoTitle" Text="Hızlı Ekosistemler:" FontSize="11.5" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                    <Button Name="BtnEcoAll" Content="Tümü" Style="{StaticResource PrimaryBtn}" Padding="10,4" FontSize="11" Margin="0,0,6,2"/>
                                    <Button Name="BtnToggleAllCats" Content="▾ Tümünü Daralt" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" Margin="0,0,6,2" ToolTip="Tüm kategori kutularını tek tıkla daraltır veya genişletir"/>
                                    <Button Name="BtnEcoGaming" Content="Oyun &amp; Yayıncı" Style="{StaticResource WinBtn}" Padding="10,4" FontSize="11" Margin="0,0,6,2"/>
                                    <Button Name="BtnEcoGitHub" Content="GitHub Yıldızları" Style="{StaticResource WinBtn}" Padding="10,4" FontSize="11" Margin="0,0,6,2"/>
                                    <Button Name="BtnFixStore" Content="MS Store Kur/Onar" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" Margin="0,0,6,2"/>
                                    <Button Name="BtnEcoGpu" Content="GPU Kurtarma (DDU)" Style="{StaticResource WarnBtn}" Padding="10,4" FontSize="11" Margin="0,0,8,2"/>
                                </WrapPanel>
                            </Border>
                            <Grid>
                                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                    <Button Name="LegInstalled"    Content="● Yüklü (Yeşil)" Background="#052E16" BorderBrush="#22C55E" Foreground="#22C55E" BorderThickness="1" Padding="8,3" FontSize="11" FontWeight="SemiBold" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece yüklü uygulamaları göster"/>
                                    <Button Name="LegOutdated"     Content="▲ Güncel Değil"  Background="#451A03" BorderBrush="#F59E0B" Foreground="#F59E0B" BorderThickness="1" Padding="8,3" FontSize="11" FontWeight="SemiBold" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece güncelleme bekleyen uygulamaları göster"/>
                                    <Button Name="LegNotInstalled" Content="○ Yüklü Değil"   Background="#1E222B" BorderBrush="#64748B" Foreground="#CBD5E1" BorderThickness="1" Padding="8,3" FontSize="11" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece henüz kurulu olmayan uygulamaları göster"/>
                                    <Button Name="BtnCustomWinget" Content="+ Özel ID" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="11" ToolTip="Listede olmayan bir uygulamayı WinGet ID ile kur"/>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                    <TextBlock Name="LblSearch" Text="Ara:" FontSize="11.5" Foreground="#CBD5E1" VerticalAlignment="Center" Margin="0,0,5,0"/>
                                    <TextBox Name="TxtAppSearch" Width="145" Background="#111318" Foreground="#FFFFFF" BorderBrush="#3F4654" BorderThickness="1" Padding="6,3" FontSize="11.5" Margin="0,0,4,0"/>
                                    <Button Name="BtnClearSearch" Content="✕" Style="{StaticResource WinBtn}" Padding="6,3" FontSize="11" Margin="0,0,5,0" ToolTip="Aramayı temizle"/>
                                    <Button Name="BtnSaveFavs" Content="⭐ Kaydet" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="11" Margin="0,0,4,0" ToolTip="Seçili uygulamaları favorilere kaydet"/>
                                    <Button Name="BtnLoadFavs" Content="⭐ Seç" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="11" Margin="0,0,5,0" ToolTip="Kayıtlı favorileri seç"/>
                                    <Button Name="BtnScanInstalled" Content="Yüklü Durumu Tara" Style="{StaticResource GreenBtn}"/>
                                </StackPanel>
                            </Grid>
                            <TextBlock Name="TxtScanStatus" Text="Durum: Taranmadı" FontSize="10.8" Foreground="#94A3B8" Margin="2,4,0,0"/>
                        </StackPanel>

                        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
                            <StackPanel Name="AppsWrapPanel" Orientation="Vertical"/>
                        </ScrollViewer>

                        <StackPanel Grid.Row="2" Margin="0,6,0,0">
                            <Border Name="InstallProgressBorder" Background="#10131A" BorderBrush="#22C55E" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,8" Visibility="Collapsed">
                                <StackPanel>
                                    <Grid Margin="0,0,0,4">
                                        <TextBlock Name="TxtInstallProgress" Text="Hazırlanıyor..." FontSize="11" FontWeight="SemiBold" Foreground="#E2E8F0" HorizontalAlignment="Left"/>
                                        <TextBlock Name="TxtInstallPct" Text="0%" FontSize="11" FontWeight="Bold" Foreground="#22C55E" HorizontalAlignment="Right"/>
                                    </Grid>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <ProgressBar Name="BarInstallProgress" Grid.Column="0" Height="10" Minimum="0" Maximum="100" Value="0" Background="#222733" Foreground="#22C55E" BorderThickness="0" VerticalAlignment="Center"/>
                                        <StackPanel Grid.Column="1" Orientation="Horizontal" Margin="8,0,0,0">
                                            <Button Name="BtnCancelInstall" Content="İptal Et" Style="{StaticResource DangerBtn}" Padding="8,2" FontSize="10.5"/>
                                            <Button Name="BtnRetryFailed" Content="Başarısızları Tekrar Dene" Style="{StaticResource WarnBtn}" Padding="8,2" FontSize="10.5" Margin="0,0,6,0" Visibility="Collapsed"/>
                                            <Button Name="BtnCloseProgress" Content="✓ Kapat" Style="{StaticResource GreenBtn}" Padding="8,2" FontSize="10.5" Visibility="Collapsed"/>
                                        </StackPanel>
                                    </Grid>
                                </StackPanel>
                            </Border>
                            <Border BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,10,0,0">
                            <Grid>
                                <StackPanel Orientation="Horizontal" HorizontalAlignment="Left">
                                    
                                    <Button Name="BtnSelectAllApps" Content="Tümünü Seç" Style="{StaticResource WinBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnClearApps" Content="Temizle" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                    <TextBlock Name="TxtSelectedCount" Text="Seçili: 0" FontSize="12" Foreground="#CBD5E1" VerticalAlignment="Center" Margin="0,0,12,0"/>
                                    <Button Name="BtnUninstallApps" Content="Seçilenleri Kaldır" Style="{StaticResource WarnBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnUpgradeAllApps" Content="Tümünü Güncelle" Style="{StaticResource WinBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnInstallApps" Content="Seçilenleri Kur / Güncelle" Style="{StaticResource PrimaryBtn}"/>
                                </StackPanel>
                            </Grid>
                        </Border>
                        </StackPanel>
                    </Grid>
                </Border>
            </TabItem>

            <!-- SEKME 4: AYARLAR, SERVİSLER & PROFİLLER (EXCEL REHBERİ DAHİL) -->
            <TabItem Name="TabTweaks" Header="Ayarlar &amp; Debloat">
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,8,0,0">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>

                        <!-- Üst: Hazır Kullanıcı Profilleri (Tek Tık) -->
                        <Border Grid.Row="0" Background="#10131A" BorderBrush="#C8102E" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,8">
                            <WrapPanel VerticalAlignment="Center">
                                <TextBlock Name="LblProfilesBar" Text="Araçlar:" FontSize="11.5" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center" Margin="0,0,8,0"/>
                                <Button Name="BtnSaveProfile" Content="Profil Kaydet (.json)" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" Margin="0,0,6,2"/>
                                <Button Name="BtnLoadProfile" Content="Profil Yükle" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" Margin="0,0,6,2"/>
                                <Button Name="BtnCleanWingetCache" Content="WinGet &amp; Temp Temizle" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" Margin="0,0,0,2"/>
                            </WrapPanel>
                        </Border>

                        <Border Name="ProfileInfoBorder" Grid.Row="1" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="3,1,1,1" CornerRadius="6" Padding="10,7" Margin="0,0,0,8">
                            <TextBlock Name="LblTweakHint" Text="● Önerilen (Güvenli)   ▲ Orta Riskli / Dikkat (Kullanımına bağlı)   ■ Riskli (İleri kullanıcı) — Her ayarın üzerine fareyle gelince açıklaması görünür." FontSize="11" Foreground="#E2E8F0" TextWrapping="Wrap"/>
                        </Border>

                        <Grid Grid.Row="2">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <!-- Sütun 1: Bakım & Oyun Optimizasyonu -->
                            <ScrollViewer Grid.Column="0" VerticalScrollBarVisibility="Auto">
                                <StackPanel Margin="0,0,6,0">
                                    <TextBlock Name="LblEssential" Text="Bakım &amp; Oyun İnce Ayarları" FontSize="12.5" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,5"/>
                                    <CheckBox Name="TwRestorePoint" Content="● Önce Sistem Geri Yükleme Noktası Al" Foreground="#22C55E" IsChecked="True"/>
                                    <CheckBox Name="TwTempFiles" Content="● Geçici Dosyaları Temizle (&gt;1 gün)" Foreground="#22C55E" IsChecked="True"/>
                                    <CheckBox Name="TwDiskCleanup" Content="● Disk Temizleme Aç (cleanmgr)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="TwEndTaskRightClick" Content="● Görev Çubuğu Sağ Tık 'Görevi Sonlandır'" Foreground="#22C55E" IsChecked="True"/>
                                    <CheckBox Name="TwFolderDiscovery" Content="● Otomatik Klasör Tipi Keşfini Kapat" Foreground="#22C55E" IsChecked="True"/>
                                    <CheckBox Name="DbExplorerHome" Content="● Gezgin 'Bu Bilgisayar' ile Açılsın" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="TwClassicRightClick" Content="● Klasik Sağ Tık Menüsü (Win10)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="TwPowerThrottling" Content="● Güç Kısıtlamasını Kapat (PowerThrottling)" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwUsbPciePower" Content="● PCIe &amp; USB Güç Tasarrufunu Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwPrioritySep" Content="● Öndeki Pencere CPU Önceliği (Oyun)" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwGameDvrOff" Content="● Game DVR Gizli Video Kaydını Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwMenuDelay" Content="● Menü Gecikmesi &amp; Yapışkan Tuş Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwNagleOff" Content="● Nagle Algoritmasını Kapat (TCPNoDelay)" Foreground="#38BDF8" IsChecked="False"/>
                                    <CheckBox Name="TwHiberOff" Content="▲ Hazırda Bekletmeyi Kapat (15-20GB yer açar)" Foreground="#F59E0B" IsChecked="False"/>
                                </StackPanel>
                            </ScrollViewer>

                            <!-- Sütun 2: Sistem Tercihleri & Güç Planı -->
                            <ScrollViewer Grid.Column="2" VerticalScrollBarVisibility="Auto">
                                <StackPanel Margin="0,0,6,0">
                                    <TextBlock Name="LblPrefs" Text="Sistem Tercihleri" FontSize="12.5" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,5"/>
                                    <CheckBox Name="PrefDarkTheme" Content="Windows Koyu Tema" IsChecked="True"/>
                                    <CheckBox Name="PrefFileExt" Content="Dosya Uzantılarını Göster" IsChecked="True"/>
                                    <CheckBox Name="PrefHiddenFiles" Content="Gizli Dosyaları Göster" IsChecked="False"/>
                                    <CheckBox Name="PrefGameMode" Content="Oyun Modu" IsChecked="True"/>
                                    <CheckBox Name="PrefLockScreenDisable" Content="Kilit Ekranını Kapat" IsChecked="False"/>
                                    <CheckBox Name="PrefMouseAccel" Content="Fare İvmesi (1:1 Raw için kapalı)" IsChecked="False"/>
                                    <CheckBox Name="PrefNumLock" Content="Açılışta Num Lock Açık" IsChecked="True"/>
                                    <CheckBox Name="PrefScrollbarsVisible" Content="Kaydırma Çubukları Hep Görünür" IsChecked="True"/>
                                    <CheckBox Name="PrefTaskbarCentered" Content="Görev Çubuğu Simgeleri Ortada" IsChecked="True"/>
                                    <CheckBox Name="PrefTaskbarSearchIcon" Content="Görev Çubuğunda Arama Simgesi" IsChecked="False"/>
                                    <CheckBox Name="PrefTaskbarTaskView" Content="Görev Görünümü Düğmesi" IsChecked="False"/>
                                    <CheckBox Name="PrefWindowSnapping" Content="Pencere Yapıştırma (Snap)" IsChecked="True"/>
                                    <TextBlock Name="LblPower" Text="Güç / Performans Planları" FontSize="12.5" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,12,0,5"/>
                                    <Button Name="BtnUltimateEnable" Content="Nihai Performans Planını Aç" Style="{StaticResource WinBtn}"/>
                                    <Button Name="BtnUltimateDisable" Content="Dengeli Plana Geri Dön" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                            </ScrollViewer>

                            <!-- Sütun 3: Güvenli Servis Yönetimi (Excel Sekme 3) -->
                            <ScrollViewer Grid.Column="4" VerticalScrollBarVisibility="Auto">
                                <StackPanel Margin="0,0,4,0">
                                    <TextBlock Name="LblServicesTitle" Text="Gereksiz Windows Servisleri (Kapat)" FontSize="12.5" FontWeight="Bold" Foreground="#F59E0B" Margin="0,0,0,5"/>
                                    <CheckBox Name="SvcDiagTrack" Content="● DiagTrack (Telemetri)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcWapPush" Content="● dmwappushservice (WAP Push)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcSysMain" Content="● SysMain (Superfetch — NVMe için)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="TwSearchIndexing" Content="● WSearch (Arama Dizinleme)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcWerSvc" Content="● WerSvc (Hata Raporlama)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcMapsBroker" Content="● MapsBroker (Harita Yöneticisi)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcRetailDemo" Content="● RetailDemo (Mağaza Demosu)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcRemoteRegistry" Content="● RemoteRegistry (Uzak Kayıt)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcLfsvc" Content="● lfsvc (Coğrafi Konum)" Foreground="#22C55E" IsChecked="False"/>
                                    <CheckBox Name="SvcSpooler" Content="▲ Spooler (Yazıcı kullanmıyorsan)" Foreground="#F59E0B" IsChecked="False"/>
                                    <CheckBox Name="SvcWbioSrvc" Content="▲ WbioSrvc (Biyometrik yoksa)" Foreground="#F59E0B" IsChecked="False"/>
                                </StackPanel>
                            </ScrollViewer>
                        </Grid>

                        <Border Grid.Row="3" BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,10,0,0" Margin="0,8,0,0">
                            <Grid>
                                <StackPanel Orientation="Horizontal" HorizontalAlignment="Left">
                                    <Button Name="BtnRunTweaks" Content="Seçilenleri Uygula" Style="{StaticResource PrimaryBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnAppxCleaner" Content="🧹 AppX Temizle" Style="{StaticResource WinBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnUndoSelected" Content="Seçilenleri Geri Al" Style="{StaticResource WarnBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnUndoLastTw" Content="↩ Son İşlemi Geri Al" Style="{StaticResource WinBtn}" Margin="0,0,6,0" ToolTip="En son yapılan değişikliği tek tıkla geri alır"/>
                                    <Button Name="BtnResetAll" Content="Windows'u İlk Haline Döndür" Style="{StaticResource DangerBtn}"/>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                    <Button Name="BtnSelectAllTweaks" Content="Tümünü Seç" Style="{StaticResource WinBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnClearAllTweaks" Content="Seçimleri Temizle" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                            </Grid>
                        </Border>
                    </Grid>
                </Border>
            </TabItem>

            <!-- SEKME 5: YAPILANDIRMA, GÖRSEL DNS & ONARIM -->
            <TabItem Name="TabConfig" Header="Yapılandırma &amp; DNS">
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,8,0,0">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel>
                            <!-- GÖRSEL DNS MERKEZİ -->
                            <Border Background="#10131A" BorderBrush="#C8102E" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,12">
                                <StackPanel>
                                    <Grid Margin="0,0,0,8">
                                        <TextBlock Name="LblDnsTitle" Text="Tek Tık DNS Merkezi" FontSize="14.5" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center"/>
                                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                                            <Border Background="#1A202C" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="5" Padding="9,3" Margin="0,0,6,0">
                                                <TextBlock Name="TxtActiveDns" Text="Aktif DNS: --" FontSize="11" Foreground="#38BDF8" FontWeight="SemiBold"/>
                                            </Border>
                                            <Button Name="BtnCheckDns" Content="DNS'i Kontrol Et" Style="{StaticResource WinBtn}" Padding="9,3" FontSize="11" Margin="0,0,6,0"/>
                                            <Button Name="BtnTestDns" Content="DNS Hız Testi (Ping)" Style="{StaticResource GreenBtn}" Padding="9,3" FontSize="11" Margin="0,0,6,0"/>
                                            <Button Name="BtnBoostInternet" Content="⚡ İnterneti Hızlandır" Style="{StaticResource PrimaryBtn}" Padding="9,3" FontSize="11" ToolTip="En düşük pingli DNS sunucusunu bulup uygular ve DNS önbelleğini temizler."/>
                                        </StackPanel>
                                    </Grid>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="8"/>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="8"/>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="8"/>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="8"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>

                                        <Border Grid.Column="0" Background="#161A24" BorderBrush="#475569" BorderThickness="1" CornerRadius="7" Padding="9">
                                            <StackPanel>
                                                <TextBlock Name="DnsDefTitle" Text="Otomatik (DHCP)" FontSize="11.5" FontWeight="Bold" Foreground="#FFFFFF"/>
                                                <TextBlock Name="DnsDefSub" Text="ISS varsayılan DNS" FontSize="10" Foreground="#94A3B8" Margin="0,2,0,6"/>
                                                <Button Name="BtnDnsDefault" Content="Uygula" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11"/>
                                            </StackPanel>
                                        </Border>
                                        <Border Grid.Column="2" Background="#161A24" BorderBrush="#F97316" BorderThickness="1" CornerRadius="7" Padding="9">
                                            <StackPanel>
                                                <TextBlock Text="Cloudflare" FontSize="11.5" FontWeight="Bold" Foreground="#FB923C"/>
                                                <TextBlock Name="DnsCfSub" Text="1.1.1.1 • En Hızlı" FontSize="10" Foreground="#94A3B8" Margin="0,2,0,6"/>
                                                <Button Name="BtnDnsCloudflare" Content="Uygula" Style="{StaticResource PrimaryBtn}" Padding="8,4" FontSize="11"/>
                                            </StackPanel>
                                        </Border>
                                        <Border Grid.Column="4" Background="#161A24" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="7" Padding="9">
                                            <StackPanel>
                                                <TextBlock Text="Google DNS" FontSize="11.5" FontWeight="Bold" Foreground="#38BDF8"/>
                                                <TextBlock Name="DnsGgSub" Text="8.8.8.8 • Kararlı" FontSize="10" Foreground="#94A3B8" Margin="0,2,0,6"/>
                                                <Button Name="BtnDnsGoogle" Content="Uygula" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11"/>
                                            </StackPanel>
                                        </Border>
                                        <Border Grid.Column="6" Background="#161A24" BorderBrush="#A855F7" BorderThickness="1" CornerRadius="7" Padding="9">
                                            <StackPanel>
                                                <TextBlock Text="Quad9" FontSize="11.5" FontWeight="Bold" Foreground="#C084FC"/>
                                                <TextBlock Name="DnsQ9Sub" Text="9.9.9.9 • Zararlı Engel" FontSize="10" Foreground="#94A3B8" Margin="0,2,0,6"/>
                                                <Button Name="BtnDnsQuad9" Content="Uygula" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11"/>
                                            </StackPanel>
                                        </Border>
                                        <Border Grid.Column="8" Background="#161A24" BorderBrush="#22C55E" BorderThickness="1" CornerRadius="7" Padding="9">
                                            <StackPanel>
                                                <TextBlock Text="AdGuard DNS" FontSize="11.5" FontWeight="Bold" Foreground="#22C55E"/>
                                                <TextBlock Name="DnsAgSub" Text="94.140.14.14 • Reklamsız" FontSize="10" Foreground="#94A3B8" Margin="0,2,0,6"/>
                                                <Button Name="BtnDnsAdGuard" Content="Uygula" Style="{StaticResource GreenBtn}" Padding="8,4" FontSize="11"/>
                                            </StackPanel>
                                        </Border>
                                    </Grid>
                                </StackPanel>
                            </Border>

                            <!-- V12: İnternet Hız Testi (Speedtest) Kartı -->
                            <Border Background="#10131A" BorderBrush="#2563EB" BorderThickness="1" CornerRadius="8" Padding="12,9" Margin="0,0,0,10">
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                        <StackPanel Orientation="Horizontal">
                                            <TextBlock Name="LblSpeedTitle" Text="İnternet Hız Testi (Speedtest)" FontSize="13" FontWeight="Bold" Foreground="#60A5FA"/>
                                            <TextBlock Name="TxtSpeedResult" Text="Ping: — ms • İndirme: — Mbps" FontSize="11.5" FontWeight="SemiBold" Foreground="#E2E8F0" Margin="12,0,0,0" VerticalAlignment="Center"/>
                                        </StackPanel>
                                        <TextBlock Name="TxtSpeedSub" Text="Cloudflare sunucusu üzerinden anlık indirme hızı ve gecikme ölçümü yapar." FontSize="11" Foreground="#94A3B8" Margin="0,2,0,0"/>
                                    </StackPanel>
                                    <Button Grid.Column="1" Name="BtnRunSpeedTest" Content="⚡ Hızlı Test Yap" Style="{StaticResource PrimaryBtn}" Padding="12,6" Margin="0,0,8,0" VerticalAlignment="Center"/>
                                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                                        <Button Name="BtnGamePing" Content="🎮 Oyun Ping" Style="{StaticResource WinBtn}" Padding="10,6" Margin="0,0,8,0"/>
                                        <Button Name="BtnInstallOokla" Content="Ookla CLI Kur" Style="{StaticResource WinBtn}" Padding="9,6" Margin="0,0,6,0" ToolTip="Resmi Ookla Speedtest CLI aracını WinGet ile kurar"/>
                                        <Button Name="BtnOpenSpeedTestNet" Content="🌐 Speedtest.net" Style="{StaticResource WinBtn}" Padding="9,6"/>
                                    </StackPanel>
                                </Grid>
                            </Border>

                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <!-- Sütun 1: Windows Özellikleri & Onarım -->
                                <Border Grid.Column="0" Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="11">
                                    <StackPanel>
                                        <TextBlock Name="LblFeatures" Text="Windows Özellikleri" FontSize="13" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,5"/>
                                        <CheckBox Name="FeatDotNet3" Content=".NET Framework (2, 3, 4) Etkinleştir"/>
                                        <CheckBox Name="FeatHyperV" Content="Hyper-V Sanallaştırmayı Etkinleştir"/>
                                        <CheckBox Name="FeatSandbox" Content="Windows Korumalı Alan (Sandbox)"/>
                                        <CheckBox Name="FeatWsl" Content="Linux Alt Sistemi (WSL)"/>
                                        <Button Name="BtnInstallFeatures" Content="Seçili Özellikleri Kur" Style="{StaticResource PrimaryBtn}" Margin="0,8,0,0"/>
                                    </StackPanel>
                                </Border>

                                <!-- Sütun 2: Sistem Onarımları & Excel Tanılama Araçları -->
                                <Border Grid.Column="2" Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="11">
                                    <StackPanel>
                                        <TextBlock Name="LblFixes" Text="Sistem Onarımları &amp; Test Araçları" FontSize="13" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,5"/>
                                        <Button Name="BtnFixNetwork" Content="Ağ Sıfırlama (DNS ve Winsock)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixSfcDism" Content="Sistem Onarımı (DISM + SFC)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixWinSxS" Content="WinSxS Temizliği (SSD Yer Aç)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixReTrim" Content="NVMe / SSD ReTrim (C:)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixWinget" Content="WinGet Kaynaklarını Güncelle" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnToolMdSched" Content="RAM Bellek Tanılama (mdsched)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnToolMrt" Content="Zararlı Yazılım Tarama (mrt)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnToolPerfMon" Content="60sn Sistem Raporu (perfmon)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixIpRenew" Content="Hızlı IP Yenile (release/renew)" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnWifiPasswords" Content="📶 Kayıtlı Wi-Fi Şifreleri" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnFixIconsTime" Content="İkon Önbelleği &amp; Saat Eşitle" Style="{StaticResource WinBtn}"/>
                                        <Button Name="BtnRestartExplorer2" Content="Masaüstü Arayüzünü Yenile (explorer.exe)" Style="{StaticResource GreenBtn}" ToolTip="Eski tarayıcı değildir! Masaüstü, görev çubuğu ve Başlat menüsünü 1-2 saniyede yeniler; açık programlarına ve dosyalarına zarar vermez."/>
                                    </StackPanel>
                                </Border>

                                <!-- Sütun 3: Klasik Windows Panelleri -->
                                <Border Grid.Column="4" Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="11">
                                    <StackPanel>
                                        <TextBlock Name="LblPanels" Text="Klasik Windows Panelleri" FontSize="13" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,5"/>
                                        <Button Name="PanCompMgmt" Content="Bilgisayar Yönetimi" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanControl" Content="Denetim Masası" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanMouse" Content="Fare Özellikleri" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanNet" Content="Ağ Bağlantıları" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanPower" Content="Güç Seçenekleri" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanPrinter" Content="Yazıcılar ve Tarayıcılar" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanPrograms" Content="Programlar ve Özellikler" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanRegion" Content="Bölge ve Dil" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanSound" Content="Ses Ayarları" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanSysProp" Content="Sistem Özellikleri" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanTime" Content="Tarih ve Saat" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanFirewall" Content="Windows Defender Güvenlik Duvarı" Style="{StaticResource WinBtn}"/>
                                        <Button Name="PanRestore" Content="Sistem Geri Yükleme" Style="{StaticResource WinBtn}"/>
                                    </StackPanel>
                                </Border>
                            </Grid>
                        </StackPanel>
                    </ScrollViewer>
                </Border>
            </TabItem>

            <!-- SEKME 6: GÜNCELLEMELER & YEDEKLEME -->
            <TabItem Name="TabUpdates" Header="Güncelleme &amp; Yedek">
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="18" Margin="0,8,0,0">
                    <StackPanel>
                        <TextBlock Name="LblUpdTitle" Text="Windows Update Profilleri" FontSize="16" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,10"/>
                        <Grid Margin="0,0,0,18">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <Border Grid.Column="0" Background="#111318" BorderBrush="#22C55E" BorderThickness="1.5" CornerRadius="8" Padding="12">
                                <StackPanel>
                                    <TextBlock Name="LblUpdRecTitle" Text="Önerilen" FontSize="14" FontWeight="Bold" Foreground="#FFFFFF"/>
                                    <TextBlock Name="LblUpdRecDesc" Text="365g özellik / 4g kalite erteleme, sürücüler hariç" FontSize="11" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                    <Button Name="BtnUpdRecommended" Content="Önerileni Uygula" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                            </Border>
                            <Border Grid.Column="2" Background="#111318" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="8" Padding="12">
                                <StackPanel>
                                    <TextBlock Name="LblUpdDefTitle" Text="Windows Varsayılanı" FontSize="14" FontWeight="Bold" Foreground="#FFFFFF"/>
                                    <TextBlock Name="LblUpdDefDesc" Text="Politikaları kaldırır, varsayılan ayarlara döner" FontSize="11" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                    <Button Name="BtnUpdDefault" Content="Varsayılana Dön" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                            </Border>
                            <Border Grid.Column="4" Background="#111318" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="8" Padding="12">
                                <StackPanel>
                                    <TextBlock Name="LblUpdDisTitle" Text="Güncellemeleri Kapat" FontSize="14" FontWeight="Bold" Foreground="#EF4444"/>
                                    <TextBlock Name="LblUpdDisDesc" Text="Güvenlik güncellemeleri kurulmaz (İleri seviye)" FontSize="11" Foreground="#F1F5F9" TextWrapping="Wrap" Margin="0,4,0,10"/>
                                    <Button Name="BtnUpdDisable" Content="Güncellemeleri Kapat" Style="{StaticResource DangerBtn}"/>
                                </StackPanel>
                            </Border>
                        </Grid>

                        <Border BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,14,0,0">
                            <StackPanel>
                                <TextBlock Name="LblBackupDir" Text="Hızlı Profil Yedekleme" FontSize="15" FontWeight="Bold" Foreground="#F1F5F9" Margin="0,0,0,8"/>
                                <Grid Margin="0,0,0,10">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBox Name="TxtBackupPath" Grid.Column="0" Background="#111318" Foreground="#F8FAFC" BorderBrush="#3F4654" BorderThickness="1" Padding="8,5" FontSize="12.5"/>
                                    <Button Name="BtnBrowseBackup" Grid.Column="1" Content="Klasör Seç" Style="{StaticResource WinBtn}" Margin="8,0,0,0"/>
                                </Grid>
                                <WrapPanel Margin="0,0,0,10">
                                    <CheckBox Name="ChkBkThunderbird" Content="Thunderbird" IsChecked="True" Margin="0,0,18,0"/>
                                    <CheckBox Name="ChkBkBrave" Content="Brave" IsChecked="True" Margin="0,0,18,0"/>
                                    <CheckBox Name="ChkBkShareX" Content="ShareX" IsChecked="True" Margin="0,0,18,0"/>
                                    <CheckBox Name="ChkBkWinget" Content="Winget Export (.json)" IsChecked="True"/>
                                </WrapPanel>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="BtnRunBackup" Content="Seçilenleri Yedekle" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnBackupDrivers" Content="💾 Sürücüleri Yedekle (DISM)" Style="{StaticResource WinBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnRestoreDrivers" Content="📥 Sürücüleri Geri Yükle" Style="{StaticResource WinBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </Border>
            </TabItem>
        </TabControl>

            <!-- ALT CANLI GÜNLÜK -->
            <Grid Grid.Row="1">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            <Grid Grid.Row="0" Margin="0,0,0,4">
                <TextBlock Name="LblLogTitle" Text="Canlı İşlem Günlüğü" FontSize="11.5" FontWeight="SemiBold" Foreground="#CBD5E1" VerticalAlignment="Center"/>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                    <Button Name="BtnUndoLastAction" Content="↩ Son İşlemi Geri Al" Style="{StaticResource WarnBtn}" Padding="10,2" FontSize="11" Margin="0,0,6,0" ToolTip="Son yapılan kayıt defteri / ayar değişikliğini geri alır"/>
                    <Button Name="BtnToggleLog" Content="Daralt ▼" Style="{StaticResource WinBtn}" Padding="10,2" FontSize="11" Margin="0,0,6,0"/>
                    <Button Name="BtnClearLog" Content="Temizle" Style="{StaticResource WinBtn}" Padding="10,2" FontSize="11"/>
                </StackPanel>
            </Grid>
            <TextBox Name="TxtLog" Grid.Row="1" Background="#0A0C10" Foreground="#F1F5F9" FontFamily="Consolas" FontSize="11.5" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" BorderBrush="#262B36" Padding="8"/>
            </Grid>
        </Grid>
    
        <!-- V17: Global İşlem Kilidi & İlerleme Çubuğu (BusyOverlay) -->
        <Grid Name="BusyOverlay" Visibility="Collapsed" Background="#B8080A0F" Panel.ZIndex="999" Grid.RowSpan="10" Grid.ColumnSpan="10">
            <Border Background="#121620" BorderBrush="#C8102E" BorderThickness="1.5" CornerRadius="12" Padding="24,18" Width="460" VerticalAlignment="Center" HorizontalAlignment="Center">
                <StackPanel>
                    <TextBlock Name="TxtBusyTitle" Text="Lütfen bekleyin..." FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,4"/>
                    <TextBlock Name="TxtBusyDetail" Text="İşlem devam ediyor, tamamlanana kadar lütfen bekleyin." FontSize="11.5" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,0,0,12"/>
                    <ProgressBar Name="BarBusyProgress" Height="12" Minimum="0" Maximum="100" Value="0" IsIndeterminate="True" Background="#222733" Foreground="#C8102E" BorderThickness="0"/>
                    <Grid Margin="0,8,0,0">
                        <TextBlock Name="TxtBusyPct" Text="" FontSize="11" FontWeight="SemiBold" Foreground="#CBD5E1" VerticalAlignment="Center"/>
                        <Button Name="BtnBusyCancel" Content="İptal Et" Style="{StaticResource DangerBtn}" Padding="12,4" FontSize="11" HorizontalAlignment="Right"/>
                    </Grid>
                </StackPanel>
            </Border>
        </Grid>
</Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$names = @(
    "RootGrid","UiScale","HeaderBorder","MainTabControl","NavSystem","NavPrivacy","NavInstall","NavTweaks","NavConfig","NavUpdates","BtnZoomOut","BtnZoomReset","BtnZoomIn","BtnThemeCycle","TxtAppSubtitle","AdminBadge","AdminBadgeText","BtnLangTR","BtnLangEN",
    "TabSystem","TabPrivacy","TabInstall","TabTweaks","TabConfig","TabUpdates",
    "LblSysHeader","BtnOpenHWiNFO","BtnOpenTaskMgr","BtnRefreshSys","LblBenchTitle","BenchScoreBadge","TxtBenchScore","TxtBenchDetail","ChkBenchCPU","ChkBenchRAM","ChkBenchDisk","CmbBenchDrive","BtnRunBenchmark","BtnExportReport","BtnOemKey","BtnGameModeHags","BtnBatteryHealth","LblSpeedTitle","TxtSpeedResult","TxtSpeedSub","BtnRunSpeedTest","BtnGamePing","BtnInstallOokla","BtnOpenSpeedTestNet",
    "ScoreBadge","ValHealthScore","BarHealthScore","BadgeCritCount","BadgeWarnCount","BadgeOkCount",
    "BtnDrvAmd","BtnDrvNvidia","BtnDrvIntel","LblPrivHubBadge","LblPrivHubTitle","LblPrivHubDesc","BtnOpenShutUpSite","LblPrivCard1T","LblPrivCard1D","LblPrivCard2T","LblPrivCard2D","LblPrivCard3T","LblPrivCard3D","ProfileInfoBorder","BtnEcoAll","BtnToggleAllCats","BtnEcoGitHub","BtnFixStore",
    "LblCardMobo","ValMobo","SubMobo","TagBiosAge",
    "LblCardCPU","ValCPU","SubCPU","TagGpuInfo",
    "LblCardRAM","ValRAM","BarRamUsage","SubRAM",
    "LblCardOS","ValOS","SubOS","TagWinLicense",
    "LblDiagTitle","DiagnosticsPanel","LblDiskBarsTitle","DiskBarsPanel",
    "LblProcStartTitle","BtnMiniTmApps","BtnMiniTmStart","BtnMiniTmRefresh","ScrollMiniTm","TopAppsPanel","TxtStartupSummary",
    "PrivLegYes","PrivLegLim","PrivLegNo","LblPrivSearch","TxtPrivSearch","BtnRunShutUp10","PrivacyPanel",
    "BtnPrivSelectRec","BtnPrivClear","BtnPrivScan","BtnPrivUndo","BtnPrivApply",
    "LegInstalled","LegOutdated","LegNotInstalled","BtnCustomWinget","TxtScanStatus","LblSearch","TxtAppSearch","BtnClearSearch","BtnSaveFavs","BtnLoadFavs","LblEcoTitle","BtnEcoGaming","BtnEcoGpu","BtnScanInstalled","AppsWrapPanel",
    "BtnSelectAllApps","BtnClearApps","InstallProgressBorder","TxtInstallProgress","TxtInstallPct","BarInstallProgress","BtnCancelInstall","BtnRetryFailed","BtnCloseProgress","TxtSelectedCount","BtnUninstallApps","BtnUpgradeAllApps","BtnInstallApps",
    "BtnSaveProfile","BtnLoadProfile","BtnCleanWingetCache","FreeBadge","FreeBadgeText","BtnVersionNotes","LblProfilesBar","LblTweakHint","LblEssential","LblPrefs","LblPower","LblServicesTitle","TwPowerThrottling","TwUsbPciePower","TwPrioritySep","TwGameDvrOff","TwMenuDelay","TwNagleOff","TwHiberOff","SvcDiagTrack","SvcWapPush","SvcSysMain","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry","SvcLfsvc","SvcSpooler","SvcWbioSrvc",
    "TwRestorePoint","TwTempFiles","TwDiskCleanup","TwEndTaskRightClick","TwFolderDiscovery","DbExplorerHome","TwClassicRightClick","TwSearchIndexing",
    "PrefDarkTheme","PrefFileExt","PrefHiddenFiles","PrefGameMode","PrefLockScreenDisable","PrefMouseAccel","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefTaskbarSearchIcon","PrefTaskbarTaskView","PrefWindowSnapping",
    "BtnUltimateEnable","BtnUltimateDisable","BtnRunTweaks","BtnAppxCleaner","BtnUndoSelected","BtnUndoLastTw","BtnResetAll","BtnSelectAllTweaks","BtnClearAllTweaks",
    "LblDnsTitle","TxtActiveDns","BtnCheckDns","BtnTestDns","BtnBoostInternet","DnsDefTitle","DnsDefSub","DnsCfSub","DnsGgSub","DnsQ9Sub","DnsAgSub","BtnDnsDefault","BtnDnsCloudflare","BtnDnsGoogle","BtnDnsQuad9","BtnDnsAdGuard","BtnFixWinSxS","BtnToolMdSched","BtnToolMrt","BtnToolPerfMon",
    "LblFeatures","LblFixes","LblPanels","FeatDotNet3","FeatHyperV","FeatSandbox","FeatWsl","BtnInstallFeatures",
    "BtnFixNetwork","BtnFixSfcDism","BtnFixReTrim","BtnFixWinget","BtnFixIpRenew","BtnWifiPasswords","BtnFixIconsTime","BtnRestartExplorer2",
    "PanCompMgmt","PanControl","PanMouse","PanNet","PanPower","PanPrinter","PanPrograms","PanRegion","PanSound","PanSysProp","PanTime","PanFirewall","PanRestore",
    "LblUpdTitle","LblUpdRecTitle","LblUpdRecDesc","LblUpdDefTitle","LblUpdDefDesc","LblUpdDisTitle","LblUpdDisDesc","BtnUpdRecommended","BtnUpdDefault","BtnUpdDisable","LblBackupDir","TxtBackupPath","BtnBrowseBackup","ChkBkThunderbird","ChkBkBrave","ChkBkShareX","ChkBkWinget","BtnRunBackup","BtnBackupDrivers","BtnRestoreDrivers",
    "LblLogTitle","BtnUndoLastAction","BtnToggleLog","BtnClearLog","TxtLog","BusyOverlay","TxtBusyTitle","TxtBusyDetail","BarBusyProgress","TxtBusyPct","BtnBusyCancel"
)
foreach ($n in $names) { Set-Variable -Name $n -Value $window.FindName($n) }

$TxtBackupPath.Text = Join-Path $env:USERPROFILE "Desktop\ASTR WinUtil_Yedek"

function Update-UI { $window.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background) }
function Write-Log { param([string]$Message, [string]$Level = "INFO"); $TxtLog.AppendText("[$(Get-Date -Format 'HH:mm:ss')] [$Level] $Message`r`n"); $TxtLog.ScrollToEnd(); Update-UI }
$script:ActionHistory = New-Object System.Collections.Generic.Stack[object]
function Set-Reg {
    param([string]$Path, [string]$Name, $Value, [string]$Type = "DWord")
    try {
        $prevExists = $false; $prevVal = $null
        if (Test-Path $Path) {
            $curObj = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
            if ($null -ne $curObj -and $null -ne $curObj.$Name) { $prevExists = $true; $prevVal = $curObj.$Name }
        } else {
            New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
        }
        Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -ErrorAction Stop
        $script:ActionHistory.Push(@{ Kind = "Reg"; Path = $Path; Name = $Name; HadPrev = $prevExists; PrevVal = $prevVal; Type = $Type })
        return $true
    } catch {
        Write-Log "Registry atlandı ($Name): $($_.Exception.Message)" "WARN"
        return $false
    }
}
function Remove-RegValue {
    param([string]$Path, [string]$Name)
    try {
        if (Test-Path $Path) { Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue }
    } catch {}
}
function Need-Admin { param([string]$ActionName); if (-not $script:IsAdmin) { Write-Log "$ActionName skipped (Admin required)." "WARN"; return $false }; return $true }
function Restart-ExplorerNow { Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue; Start-Sleep -Milliseconds 600; Start-Process explorer.exe; Write-Log "Explorer restarted." "OK" }

# ==============================================================================
# GRAFİKSEL TANI & DONANIM ÖZETİ (BIOS, XMP, DUAL-CHANNEL, DİSK, LİSANS)
# ==============================================================================
$script:DetectedMoboQuery = ""

function New-Brush([string]$Hex) {
    return (New-Object System.Windows.Media.BrushConverter).ConvertFromString($Hex)
}

function Add-DiagCard {
    param(
        [string]$Level,   # "OK", "WARN", "CRIT", "INFO"
        [string]$Title,
        [string]$Detail
    )
    $accent = switch ($Level) {
        "CRIT" { "#EF4444" }
        "WARN" { "#F59E0B" }
        "OK"   { "#22C55E" }
        default { "#38BDF8" }
    }
    $bg = switch ($Level) {
        "CRIT" { "#230E12" }
        "WARN" { "#23190B" }
        "OK"   { "#092114" }
        default { "#0D1C2E" }
    }
    $icon = switch ($Level) {
        "CRIT" { "✖" }
        "WARN" { "▲" }
        "OK"   { "✓" }
        default { "ℹ" }
    }

    $b = New-Object System.Windows.Controls.Border
    $b.Background = New-Brush $bg
    $b.BorderBrush = New-Brush $accent
    $b.BorderThickness = New-Object System.Windows.Thickness(4,1,1,1)
    $b.CornerRadius = New-Object System.Windows.CornerRadius(6)
    $b.Padding = New-Object System.Windows.Thickness(9,7,9,7)
    $b.Margin = New-Object System.Windows.Thickness(0,0,0,6)

    $sp = New-Object System.Windows.Controls.StackPanel
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = "$icon  $Title"
    $t.FontSize = 11.5
    $t.FontWeight = "Bold"
    $t.Foreground = New-Brush $accent
    $t.TextWrapping = "Wrap"

    $d = New-Object System.Windows.Controls.TextBlock
    $d.Text = $Detail
    $d.FontSize = 10.5
    $d.Foreground = New-Brush "#CBD5E1"
    $d.TextWrapping = "Wrap"
    $d.Margin = New-Object System.Windows.Thickness(0,2,0,0)

    [void]$sp.Children.Add($t)
    [void]$sp.Children.Add($d)
    $b.Child = $sp
    [void]$DiagnosticsPanel.Children.Add($b)
}

function Add-VisualBar {
    param(
        [System.Windows.Controls.StackPanel]$Panel,
        [string]$Label,
        [string]$RightText,
        [double]$Percent,
        [string]$BarColor
    )
    if ($Percent -lt 0) { $Percent = 0 }
    if ($Percent -gt 100) { $Percent = 100 }
    $wrap = New-Object System.Windows.Controls.StackPanel
    $wrap.Margin = New-Object System.Windows.Thickness(0,0,0,7)

    $hdr = New-Object System.Windows.Controls.Grid
    $l = New-Object System.Windows.Controls.TextBlock
    $l.Text = $Label
    $l.FontSize = 10.8
    $l.FontWeight = "SemiBold"
    $l.Foreground = New-Brush "#E2E8F0"
    $l.HorizontalAlignment = "Left"
    $l.TextTrimming = "CharacterEllipsis"

    $r = New-Object System.Windows.Controls.TextBlock
    $r.Text = $RightText
    $r.FontSize = 10.5
    $r.Foreground = New-Brush "#94A3B8"
    $r.HorizontalAlignment = "Right"

    [void]$hdr.Children.Add($l)
    [void]$hdr.Children.Add($r)

    $pb = New-Object System.Windows.Controls.ProgressBar
    $pb.Height = 8
    $pb.Minimum = 0
    $pb.Maximum = 100
    $pb.Value = $Percent
    $pb.Background = New-Brush "#222733"
    $pb.Foreground = New-Brush $BarColor
    $pb.BorderThickness = New-Object System.Windows.Thickness(0)
    $pb.Margin = New-Object System.Windows.Thickness(0,3,0,0)

    [void]$wrap.Children.Add($hdr)
    [void]$wrap.Children.Add($pb)
    [void]$Panel.Children.Add($wrap)
}

function Invoke-LoadSystemSummary {
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($isTR) { "Sistem sağlığı, BIOS ve donanım tanıları taranıyor..." } else { "Scanning system health, BIOS & hardware..." }))

    $DiagnosticsPanel.Children.Clear()
    $DiskBarsPanel.Children.Clear()
    $TopAppsPanel.Children.Clear()

    $score = 100
    $critCount = 0
    $warnCount = 0
    $okCount = 0

    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
        $mobo = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
        $bios = Get-CimInstance Win32_BIOS | Select-Object -First 1
        $memSticks = @(Get-CimInstance Win32_PhysicalMemory)
        $gpus = @(Get-CimInstance Win32_VideoController)
        $procs = Get-Process

        # --- ANAKART & BIOS ---
        $moboMfg = if ($mobo.Manufacturer) { $mobo.Manufacturer.Trim() } else { "Unknown" }
        $moboProd = if ($mobo.Product) { $mobo.Product.Trim() } else { "Unknown" }
        $script:DetectedMoboQuery = "$moboMfg $moboProd BIOS update download"
        $biosVer = if ($bios.SMBIOSBIOSVersion) { $bios.SMBIOSBIOSVersion } else { $bios.Version }
        $biosDateStr = "?"
        $biosDaysOld = -1
        if ($bios.ReleaseDate) {
            try {
                $biosDate = [datetime]$bios.ReleaseDate
                $biosDateStr = $biosDate.ToString("yyyy-MM-dd")
                $biosDaysOld = [math]::Floor(((Get-Date) - $biosDate).TotalDays)
            } catch {}
        }
        $ValMobo.Text = "$moboMfg $moboProd"
        $SubMobo.Text = "BIOS: $biosVer ($biosDateStr)"
        if ($biosDaysOld -ge 730) {
            $TagBiosAge.Text = if ($isTR) { "▲ $([math]::Round($biosDaysOld/365,1)) yıllık BIOS — güncelleme kontrol et" } else { "▲ $([math]::Round($biosDaysOld/365,1)) yr old BIOS — check updates" }
            $TagBiosAge.Foreground = New-Brush "#FBBF24"
            Add-DiagCard "WARN" ($(if ($isTR) { "Anakart BIOS Eski Olabilir ($biosDateStr)" } else { "Motherboard BIOS May Be Outdated ($biosDateStr)" })) `
                ($(if ($isTR) { "$moboMfg $moboProd için BIOS sürümü '$biosVer' yaklaşık $([math]::Round($biosDaysOld/365,1)) yıllık. Kesin son sürüm doğrulaması için üstteki 'Anakart BIOS Sayfası' butonundan üretici sitesini kontrol edin." } else { "BIOS '$biosVer' on $moboMfg $moboProd is ~$([math]::Round($biosDaysOld/365,1)) yrs old. Click 'Motherboard BIOS Page' above to verify the latest official version." }))
            $score -= 7; $warnCount++
        } elseif ($biosDaysOld -ge 0) {
            $TagBiosAge.Text = if ($isTR) { "✓ Güncel aralıkta ($biosDaysOld gün)" } else { "✓ Recent BIOS ($biosDaysOld days old)" }
            $TagBiosAge.Foreground = New-Brush "#4ADE80"
            Add-DiagCard "OK" ($(if ($isTR) { "Anakart BIOS Yaşı Normal ($biosDateStr)" } else { "Motherboard BIOS Age Normal ($biosDateStr)" })) `
                ($(if ($isTR) { "$moboMfg $moboProd • Sürüm: $biosVer ($biosDaysOld günlük). Son sürüm kontrolü için üretici destek sayfasını açabilirsiniz." } else { "$moboMfg $moboProd • Version: $biosVer ($biosDaysOld days old)." }))
            $okCount++
        } else {
            $TagBiosAge.Text = "BIOS: $biosVer"
        }

        # --- CPU & GPU & iGPU ---
        $cpuName = ($cpu.Name -replace "\s+", " ").Trim()
        $ValCPU.Text = $cpuName
        $SubCPU.Text = "$($cpu.NumberOfCores)C / $($cpu.NumberOfLogicalProcessors)T • $($cpu.MaxClockSpeed) MHz"
        $gpuNames = @($gpus | ForEach-Object { $_.Name })
        $TagGpuInfo.Text = ($gpuNames -join " + ")

        $hasIntegrated = ($gpuNames | Where-Object { $_ -match "Intel.*(UHD|Iris|HD Graphics)|AMD Radeon\(TM\) Graphics|Radeon Graphics" }).Count -gt 0
        $hasDedicated = ($gpuNames | Where-Object { $_ -match "NVIDIA|GeForce|RTX|GTX|Quadro|Radeon RX|Arc A\d" }).Count -gt 0
        if ($hasIntegrated -and $hasDedicated) {
            Add-DiagCard "INFO" ($(if ($isTR) { "İşlemci Dahili Grafiği (iGPU) Aktif" } else { "Integrated GPU (iGPU) Is Active" })) `
                ($(if ($isTR) { "Hem harici hem dahili ekran kartı çalışıyor ($($gpuNames -join ' + ')). Video encode (QuickSync) veya yedek çıkış için faydalıdır; kullanmıyorsanız BIOS'tan kapatmak RAM ve güç tasarrufu sağlar." } else { "Both iGPU and dGPU are active ($($gpuNames -join ' + ')). Useful for QuickSync/backup; disabling iGPU in BIOS can save a little RAM/power if unused." }))
        } elseif ($gpus.Count -ge 1) {
            $drvDateStr = "?"
            $drvDaysOld = -1
            if ($gpus[0].DriverDate) {
                try {
                    $dd = [datetime]$gpus[0].DriverDate
                    $drvDateStr = $dd.ToString("yyyy-MM-dd")
                    $drvDaysOld = [math]::Floor(((Get-Date) - $dd).TotalDays)
                } catch {}
            }
            if ($drvDaysOld -ge 180) {
                Add-DiagCard "WARN" ($(if ($isTR) { "Ekran Kartı Sürücüsü Eski Olabilir ($drvDateStr)" } else { "GPU Driver May Be Outdated ($drvDateStr)" })) `
                    (($gpuNames -join " + ") + " | Driver: " + $gpus[0].DriverVersion + " ($drvDaysOld gün) — Üstteki AMD / NVIDIA / Intel butonlarından son sürümü kontrol edin.")
                $score -= 5; $warnCount++
            } else {
                Add-DiagCard "OK" ($(if ($isTR) { "Ekran Kartı & Sürücü Güncel Görünüyor" } else { "GPU & Driver Look Up to Date" })) `
                    (($gpuNames -join " + ") + " | Driver: " + $gpus[0].DriverVersion + $(if($drvDateStr -ne "?"){" ($drvDateStr)"}))
                $okCount++
            }
        }

        # --- WINDOWS GÜNCEL Mİ? (Son HotFix Tarihi) ---
        try {
            $lastFix = Get-HotFix -ErrorAction SilentlyContinue | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1
            if ($lastFix) {
                $fixDays = [math]::Floor(((Get-Date) - $lastFix.InstalledOn).TotalDays)
                $fixDate = $lastFix.InstalledOn.ToString("yyyy-MM-dd")
                if ($fixDays -ge 60) {
                    Add-DiagCard "WARN" ($(if ($isTR) { "Windows Güncellemeleri Eski Olabilir ($fixDate)" } else { "Windows Updates May Be Outdated ($fixDate)" })) `
                        ($(if ($isTR) { "Son kurulan yama: $($lastFix.HotFixID) ($fixDays gün önce). Ayarlar > Windows Update'ten kontrol etmeniz önerilir." } else { "Last patch: $($lastFix.HotFixID) ($fixDays days ago). Check Windows Update." }))
                    $score -= 5; $warnCount++
                } else {
                    Add-DiagCard "OK" ($(if ($isTR) { "Windows Güncel Aralıkta ($fixDate)" } else { "Windows Recently Updated ($fixDate)" })) `
                        ($(if ($isTR) { "Son yama: $($lastFix.HotFixID) ($fixDays gün önce)" } else { "Last patch: $($lastFix.HotFixID) ($fixDays days ago)" }))
                    $okCount++
                }
            }
        } catch {}

        # AMD PBO / Intel & Sanallaştırma (VT-x / SVM)
        $isAmd = ($cpuName -match "AMD|Ryzen")
        $virtOn = $cpu.VirtualizationFirmwareEnabled
        if ($virtOn) {
            Add-DiagCard "OK" ($(if ($isTR) { "Sanallaştırma (VT-x / SVM) Açık" } else { "Virtualization (VT-x / SVM) Enabled" })) `
                ($(if ($isTR) { "WSL2, Docker ve Android emülatörleri için hazır. Not: $(if($isAmd){'AMD PBO ayarı'}else{'Intel Turbo/Power Limit'}) BIOS içinde tutulur, Windows WMI doğrudan okuyamaz." } else { "Ready for WSL2, Docker & emulators. Note: $(if($isAmd){'AMD PBO'}else{'Intel power limits'}) live inside BIOS and cannot be read directly by WMI." }))
            $okCount++
        } else {
            Add-DiagCard "WARN" ($(if ($isTR) { "Sanallaştırma (VT-x / SVM) Kapalı" } else { "Virtualization (VT-x / SVM) Disabled" })) `
                ($(if ($isTR) { "BIOS'ta $(if($isAmd){'SVM Mode'}else{'Intel Virtualization Tech'}) özelliğini açmanız WSL2, Hyper-V ve emülatör performansını artırır." } else { "Enable $(if($isAmd){'SVM Mode'}else{'Intel VT-x'}) in BIOS if you use WSL2, Hyper-V or emulators." }))
            $score -= 4; $warnCount++
        }

        # --- RAM / MHz / XMP / DUAL-CHANNEL ---
        $totalRamGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        $freeRamGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
        $usedRamGB  = [math]::Round($totalRamGB - $freeRamGB, 1)
        $ramPct     = if ($totalRamGB -gt 0) { [math]::Round(($usedRamGB / $totalRamGB) * 100, 0) } else { 0 }

        $cfgSpeeds = @($memSticks | ForEach-Object { [int]$_.ConfiguredClockSpeed } | Where-Object { $_ -gt 0 })
        $ratedSpeeds = @($memSticks | ForEach-Object { [int]$_.Speed } | Where-Object { $_ -gt 0 })
        $cfgSpdStr = if ($cfgSpeeds.Count -gt 0) { ($cfgSpeeds | Select-Object -Unique) -join "/" } else { "?" }
        $ratedSpdStr = if ($ratedSpeeds.Count -gt 0) { ($ratedSpeeds | Select-Object -Unique) -join "/" } else { "?" }

        $ValRAM.Text = "$usedRamGB / $totalRamGB GB (%$ramPct)"
        $BarRamUsage.Value = $ramPct
        $BarRamUsage.Foreground = if ($ramPct -ge 85) { "#EF4444" } elseif ($ramPct -ge 70) { "#F59E0B" } else { "#22C55E" }
        $SubRAM.Text = "$cfgSpdStr MHz • $($memSticks.Count) Modül (Etiket: $ratedSpdStr MHz)"

        # XMP / EXPO / Hız kontrolü
        $minCfg = if ($cfgSpeeds.Count -gt 0) { ($cfgSpeeds | Measure-Object -Minimum).Minimum } else { 0 }
        $maxRated = if ($ratedSpeeds.Count -gt 0) { ($ratedSpeeds | Measure-Object -Maximum).Maximum } else { 0 }
        $slotsList = ($memSticks | ForEach-Object { "$($_.DeviceLocator) ($([math]::Round($_.Capacity/1GB,0))GB@$($_.ConfiguredClockSpeed)MHz)" }) -join ", "
        $isDdr5 = ($maxRated -ge 4800) -or ($memSticks | Where-Object { $_.SMBIOSMemoryType -eq 34 }).Count -gt 0
        $isDdr4 = (-not $isDdr5) -and (($maxRated -ge 2133 -and $maxRated -lt 4800) -or ($memSticks | Where-Object { $_.SMBIOSMemoryType -eq 26 }).Count -gt 0)

        if ($minCfg -gt 0 -and $maxRated -gt 0 -and ($minCfg + 100) -lt $maxRated) {
            Add-DiagCard "CRIT" ($(if ($isTR) { "RAM Düşük Frekansta Çalışıyor — XMP/EXPO Kapalı Olabilir!" } else { "RAM Running Below Rated Speed — XMP/EXPO May Be Off!" })) `
                ($(if ($isTR) { "Çalışan hız: $cfgSpdStr MHz, modül etiketi: $ratedSpdStr MHz. BIOS'ta XMP / EXPO / DOCP profilini açarak tam hıza çıkabilirsiniz. ($slotsList)" } else { "Running at $cfgSpdStr MHz vs rated $ratedSpdStr MHz. Enable XMP/EXPO/DOCP in BIOS. ($slotsList)" }))
            $score -= 15; $critCount++
        } elseif ($isDdr5 -and $minCfg -gt 0 -and $minCfg -le 4800) {
            Add-DiagCard "WARN" ($(if ($isTR) { "DDR5 RAM Varsayılan Hızda ($minCfg MHz)" } else { "DDR5 RAM at Base JEDEC Speed ($minCfg MHz)" })) `
                ($(if ($isTR) { "Modüller 4800 MHz temel hızda çalışıyor. RAM'leriniz daha yüksek destekliyorsa BIOS'ta XMP / EXPO açın. ($slotsList)" } else { "DDR5 is at base 4800 MHz. Enable XMP/EXPO in BIOS if supported. ($slotsList)" }))
            $score -= 8; $warnCount++
        } elseif ($isDdr4 -and $minCfg -gt 0 -and $minCfg -le 2666) {
            Add-DiagCard "WARN" ($(if ($isTR) { "DDR4 RAM Temel Hızda ($minCfg MHz) — XMP Kontrol Edin" } else { "DDR4 RAM at Base Speed ($minCfg MHz) — Check XMP" })) `
                ($(if ($isTR) { "Genellikle 3200/3600 MHz DDR4 kitler XMP kapalıyken 2133/2400/2666 MHz'de çalışır. BIOS'tan kontrol edin. ($slotsList)" } else { "DDR4 kits often default to 2133/2400/2666 MHz when XMP/DOCP is off. ($slotsList)" }))
            $score -= 8; $warnCount++
        } else {
            Add-DiagCard "OK" ($(if ($isTR) { "RAM Frekansı İyi ($cfgSpdStr MHz)" } else { "RAM Clock Speed Looks Good ($cfgSpdStr MHz)" })) `
                $slotsList
            $okCount++
        }

        # Dual-Channel kontrolü
        $caps = @($memSticks | ForEach-Object { [math]::Round($_.Capacity/1GB, 0) } | Select-Object -Unique)
        $locators = ($memSticks | ForEach-Object { $_.DeviceLocator }) -join ","
        if ($memSticks.Count -eq 1) {
            Add-DiagCard "WARN" ($(if ($isTR) { "RAM Tek Kanal (Single-Channel) Çalışıyor!" } else { "RAM Running in Single-Channel Mode!" })) `
                ($(if ($isTR) { "Sadece 1 adet modül takılı ($slotsList). Oyun ve günlük performansta belirgin artış için aynı özellikte 2. RAM takarak Dual-Channel önerilir." } else { "Only 1 RAM stick detected. Adding a matching 2nd stick enables Dual-Channel for better performance." }))
            $score -= 10; $warnCount++
        } elseif ($memSticks.Count -eq 2) {
            if ($caps.Count -gt 1) {
                Add-DiagCard "WARN" ($(if ($isTR) { "Farklı Kapasitede RAM Modülleri (Flex Mode)" } else { "Mismatched RAM Capacities (Flex Mode)" })) `
                    ($(if ($isTR) { "Modüller eşit değil ($slotsList). En stabil performans için eşleştirilmiş kit önerilir." } else { "Sticks have different capacities ($slotsList)." }))
                $score -= 4; $warnCount++
            } elseif ($locators -match "A1" -and $locators -match "A2" -and -not ($locators -match "B")) {
                Add-DiagCard "CRIT" ($(if ($isTR) { "RAM'ler Aynı Kanalda Takılı (Dual-Channel Değil!)" } else { "RAM Sticks in Same Channel (Not Dual-Channel!)" })) `
                    ($(if ($isTR) { "Slotlar: $locators. Çift kanal için genelde A2 + B2 (2. ve 4. slot) kullanılmalıdır." } else { "Slots: $locators. Typically A2 + B2 (slots 2 & 4) are needed for Dual-Channel." }))
                $score -= 15; $critCount++
            } else {
                Add-DiagCard "OK" ($(if ($isTR) { "Dual-Channel RAM Aktif (2 Modül)" } else { "Dual-Channel RAM Active (2 Modules)" })) `
                    ($(if ($isTR) { "Eşit kapasiteli 2 modül takılı ($slotsList)." } else { "Matched pair installed ($slotsList)." }))
                $okCount++
            }
        } else {
            Add-DiagCard "OK" ($(if ($isTR) { "Çoklu Modül RAM ($($memSticks.Count) Slot Dolu)" } else { "Multi-Module RAM ($($memSticks.Count) Slots Populated)" })) $slotsList
            $okCount++
        }

        # --- WINDOWS ETKİNLEŞTİRME & GÜVENLİK (TPM / SECURE BOOT / UEFI) ---
        $uptime = (Get-Date) - $os.LastBootUpTime
        $ValOS.Text = $os.Caption.Replace("Microsoft ", "")
        $SubOS.Text = "Build $($os.BuildNumber) • $($uptime.Days)g $($uptime.Hours)s $($uptime.Minutes)dk"

        $lic = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($lic -and $lic.LicenseStatus -eq 1) {
            $TagWinLicense.Text = if ($isTR) { "✓ Windows Etkinleştirildi" } else { "✓ Windows Activated" }
            $TagWinLicense.Foreground = New-Brush "#4ADE80"
            Add-DiagCard "OK" ($(if ($isTR) { "Windows Lisansı Etkin" } else { "Windows Is Activated" })) "$($lic.Name)"
            $okCount++
        } else {
            $TagWinLicense.Text = if ($isTR) { "✖ Windows Etkin Değil!" } else { "✖ Windows Not Activated!" }
            $TagWinLicense.Foreground = New-Brush "#F87171"
            Add-DiagCard "CRIT" ($(if ($isTR) { "Windows Etkinleştirilmemiş!" } else { "Windows Is Not Activated!" })) `
                ($(if ($isTR) { "Windows lisansı aktif görünmüyor. Kişiselleştirme ve bazı güncellemeler kısıtlanabilir; Ayarlar > Etkinleştirme menüsünden kontrol edin." } else { "Windows does not appear activated. Check Settings > System > Activation." }))
            $score -= 12; $critCount++
        }

        # UEFI / Secure Boot / TPM
        $fwMode = if ($env:firmware_type) { $env:firmware_type } else { "Unknown" }
        $sbState = "Unknown"
        try { $sbState = if (Confirm-SecureBootUEFI -ErrorAction Stop) { "ON" } else { "OFF" } } catch { $sbState = "N/A" }
        $tpmReady = "N/A"
        try {
            $tpm = Get-Tpm -ErrorAction Stop
            if ($tpm.TpmPresent -and $tpm.TpmReady) { $tpmReady = "OK" } elseif ($tpm.TpmPresent) { $tpmReady = "Present/NotReady" } else { $tpmReady = "OFF" }
        } catch {}

        if ($fwMode -eq "Legacy") {
            Add-DiagCard "WARN" ($(if ($isTR) { "BIOS Legacy Modda (UEFI Önerilir)" } else { "BIOS in Legacy Mode (UEFI Recommended)" })) `
                ($(if ($isTR) { "Modern Windows 11, Resizable BAR ve Secure Boot için UEFI modu gerekir." } else { "UEFI is required for Win11, Resizable BAR and Secure Boot." }))
            $score -= 5; $warnCount++
        } elseif ($sbState -eq "OFF") {
            Add-DiagCard "WARN" ($(if ($isTR) { "Secure Boot Kapalı (UEFI Açık)" } else { "Secure Boot Disabled (UEFI On)" })) `
                ($(if ($isTR) { "Bazı oyun anti-cheat sistemleri (ör. Valorant/Vanguard) ve ek güvenlik için BIOS'tan Secure Boot açılması önerilir. (TPM: $tpmReady)" } else { "Some anti-cheats and Windows security features recommend Secure Boot ON. (TPM: $tpmReady)" }))
            $score -= 3; $warnCount++
        } else {
            Add-DiagCard "OK" ($(if ($isTR) { "UEFI / Secure Boot / TPM Durumu" } else { "UEFI / Secure Boot / TPM Status" })) `
                "Firmware: $fwMode • Secure Boot: $sbState • TPM 2.0: $tpmReady"
            $okCount++
        }

        # Pending Reboot kontrolü
        $pendingReboot = (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending") -or
                         (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired")
        if ($pendingReboot) {
            Add-DiagCard "WARN" ($(if ($isTR) { "Bekleyen Yeniden Başlatma Var" } else { "Pending Windows Reboot Detected" })) `
                ($(if ($isTR) { "Yüklü bir güncelleme veya sürücü yeniden başlatma bekliyor. Sistem kararlılığı için bilgisayarı yeniden başlatın." } else { "Updates or drivers are waiting for a restart." }))
            $score -= 4; $warnCount++
        }

        # --- FİZİKSEL DİSK SAĞLIĞI & BARLAR ---
        $physDisks = @()
        try { $physDisks = @(Get-PhysicalDisk -ErrorAction Stop) } catch {}
        foreach ($pd in $physDisks) {
            $relInfo = ""
            if ($script:IsAdmin) {
                try {
                    $rel = Get-StorageReliabilityCounter -PhysicalDisk $pd -ErrorAction Stop
                    if ($rel) {
                        $tStr = if ($rel.Temperature) { "$($rel.Temperature)°C" } else { "-" }
                        $wStr = if ($null -ne $rel.Wear) { if ($isTR) { "Aşınma: %$($rel.Wear)" } else { "Wear: $($rel.Wear)%" } } else { "" }
                        $eStr = if ($rel.ReadErrorsUncorrected) { "Hata: $($rel.ReadErrorsUncorrected)" } else { "" }
                        $relInfo = (@($tStr, $wStr, $eStr) | Where-Object { $_ -ne "" }) -join " • "
                    }
                } catch {}
            }
            $pdSize = [math]::Round($pd.Size / 1GB, 0)
            $diskTitle = "$($pd.FriendlyName) ($pdSize GB $($pd.MediaType))"
            if ($pd.HealthStatus -ne "Healthy") {
                Add-DiagCard "CRIT" ($(if ($isTR) { "Disk Sağlık Sorunu: $diskTitle" } else { "Disk Health Alert: $diskTitle" })) `
                    "Durum: $($pd.HealthStatus) / $($pd.OperationalStatus) $relInfo — Önemli verilerinizi hemen yedekleyin!"
                $score -= 20; $critCount++
            } else {
                Add-DiagCard "OK" ($(if ($isTR) { "Disk Sağlıklı: $diskTitle" } else { "Disk Healthy: $diskTitle" })) `
                    ($(if ($isTR) { "Sağlık: $($pd.HealthStatus) • Bus: $($pd.BusType)$(if($relInfo){' • '+$relInfo})" } else { "Health: $($pd.HealthStatus) • Bus: $($pd.BusType)$(if($relInfo){' • '+$relInfo})" }))
                $okCount++
            }
        }

        # Mantıksal Disk Barları
        Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
            $tot = [math]::Round($_.Size / 1GB, 1)
            $fre = [math]::Round($_.FreeSpace / 1GB, 1)
            $usd = [math]::Round($tot - $fre, 1)
            $pct = if ($tot -gt 0) { [math]::Round(($usd / $tot) * 100, 0) } else { 0 }
            $barClr = if ($pct -ge 90) { "#EF4444" } elseif ($pct -ge 75) { "#F59E0B" } else { "#22C55E" }
            if ($pct -ge 90) {
                Add-DiagCard "CRIT" ($(if ($isTR) { "$($_.DeviceID) Sürücüsü Kritik Derecede Dolu (%$pct)" } else { "Drive $($_.DeviceID) Critically Full ($pct%)" })) `
                    ($(if ($isTR) { "Boş alan: $fre GB. SSD performansı ve Windows güncellemeleri için en az %15 boş alan bırakın. Sağdaki 'Disk Neden Dolu?' butonunu deneyin." } else { "Only $fre GB free. Keep at least 15% free for SSD speed and updates." }))
                $score -= 10; $critCount++
            } elseif ($pct -ge 80) {
                Add-DiagCard "WARN" ($(if ($isTR) { "$($_.DeviceID) Sürücüsü Dolmaya Başlıyor (%$pct)" } else { "Drive $($_.DeviceID) Getting Full ($pct%)" })) `
                    ($(if ($isTR) { "Boş alan: $fre GB / $tot GB." } else { "Free: $fre GB / $tot GB." }))
                $score -= 4; $warnCount++
            }
            $smartTxt = ""
            try {
                if ($_.DeviceID -eq "C:") {
                    $pd = Get-PhysicalDisk -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($pd) {
                        $rel = $pd | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
                        $tStr = if ($rel -and $rel.Temperature -gt 0) { " • $($rel.Temperature)°C" } else { "" }
                        $smartTxt = " • $($pd.HealthStatus)$tStr"
                    }
                }
            } catch {}
            Add-VisualBar -Panel $DiskBarsPanel -Label "$($_.DeviceID) $($_.VolumeName)$smartTxt" -RightText ($(if ($isTR) { "$usd / $tot GB (%$pct • Boş $fre GB)" } else { "$usd / $tot GB ($pct% • Free $fre GB)" })) -Percent $pct -BarColor $barClr
        }

        # --- V14: TÜM AÇIK UYGULAMALAR & GÖREV SONLANDIRMA (MİNİ GÖREV YÖNETİCİSİ) ---
        $script:LastProcs = @($procs | Sort-Object WorkingSet64 -Descending)
        if ($CmbBenchDrive -and $CmbBenchDrive.Items.Count -eq 0) {
            foreach ($dv in ($drives | ForEach-Object { $_.DeviceID })) { [void]$CmbBenchDrive.Items.Add($dv) }
            if ($CmbBenchDrive.Items.Count -gt 0) { $CmbBenchDrive.SelectedIndex = 0 }
        }
        Show-MiniTaskManager "Apps"

        # --- BAŞLANGIÇTA OTOMATİK AÇILANLAR ---
        $startupItems = New-Object System.Collections.Generic.List[string]
        foreach ($rp in @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run","HKLM:\Software\Microsoft\Windows\CurrentVersion\Run","HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")) {
            if (Test-Path $rp) {
                $props = Get-ItemProperty $rp
                foreach ($prop in $props.PSObject.Properties) {
                    if ($prop.Name -notmatch "^PS") { $startupItems.Add($prop.Name) }
                }
            }
        }
        $stFolder = [Environment]::GetFolderPath("Startup")
        if (Test-Path $stFolder) {
            Get-ChildItem $stFolder -ErrorAction SilentlyContinue | ForEach-Object { $startupItems.Add($_.Name) }
        }
        $uStart = @($startupItems | Select-Object -Unique)
        $bootStr = ""
        try {
            $bEv = Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-Diagnostics-Performance/Operational'; Id=100} -MaxEvents 1 -ErrorAction SilentlyContinue
            if ($bEv -and $bEv.Properties.Count -gt 6) {
                $bSec = [math]::Round(($bEv.Properties[6].Value / 1000.0), 1)
                $bootStr = if ($isTR) { " • Son açılış: ${bSec} sn" } else { " • Last boot: ${bSec}s" }
            }
        } catch {}
        try {
            $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($bat) { $BtnBatteryHealth.Visibility = "Visible" }
        } catch {}
        $TxtStartupSummary.Text = if ($isTR) {
            "Başlangıçta otomatik açılan ($($uStart.Count)): " + $(if($uStart.Count -gt 0){($uStart -join ", ")}else{"Yok"}) + "`r`nAktif süreç: $($procs.Count) • Boş RAM: $freeRamGB GB$bootStr"
        } else {
            "Auto-start apps ($($uStart.Count)): " + $(if($uStart.Count -gt 0){($uStart -join ", ")}else{"None"}) + "`r`nRunning processes: $($procs.Count) • Free RAM: $freeRamGB GB"
        }

        # --- SKOR & ROZETLER ---
        if ($score -lt 0) { $score = 0 }
        $ValHealthScore.Text = "$score"
        $BarHealthScore.Value = $score
        $scColor = if ($score -ge 85) { "#22C55E" } elseif ($score -ge 65) { "#F59E0B" } else { "#EF4444" }
        $scBg    = if ($score -ge 85) { "#052E16" } elseif ($score -ge 65) { "#3B2506" } else { "#3B0A14" }
        $ScoreBadge.BorderBrush = New-Brush $scColor
        $ScoreBadge.Background = New-Brush $scBg
        $BarHealthScore.Foreground = New-Brush $scColor
        $BadgeCritCount.Text = if ($isTR) { "● $critCount Kritik" } else { "● $critCount Critical" }
        $BadgeWarnCount.Text = if ($isTR) { "▲ $warnCount Uyarı" } else { "▲ $warnCount Warning" }
        $BadgeOkCount.Text   = if ($isTR) { "✓ $okCount İyi" } else { "✓ $okCount OK" }

        Write-Log ($(if ($isTR) { "Tanı tamamlandı. Sağlık puanı: $score/100 ($critCount kritik, $warnCount uyarı)." } else { "Scan complete. Health score: $score/100 ($critCount crit, $warnCount warn)." })) "OK"
    } catch {
        Write-Log "System scan error: $($_.Exception.Message)" "ERR"
    }
}


# ==============================================================================
# GİZLİLİK (SHUTUP10++) KARTLARI
# ==============================================================================
$script:PrivEntries = @()
foreach ($cat in ($script:PrivacyCatalog | ForEach-Object { $_.Cat } | Select-Object -Unique)) {
    $hdr = New-Object System.Windows.Controls.TextBlock
    $hdr.Text = $cat; $hdr.FontSize = 13; $hdr.FontWeight = "Bold"; $hdr.Foreground = "#F87171"; $hdr.Margin = "2,10,0,4"
    [void]$PrivacyPanel.Children.Add($hdr)

    foreach ($item in ($script:PrivacyCatalog | Where-Object { $_.Cat -eq $cat })) {
        $row = New-Object System.Windows.Controls.Border
        $row.Background = "#111318"; $row.BorderBrush = "#2D323E"; $row.BorderThickness = "1"
        $row.CornerRadius = "4"; $row.Padding = "8,4"; $row.Margin = "0,0,0,3"
        $g = New-Object System.Windows.Controls.Grid
        $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "*"
        $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = "Auto"
        [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Margin = "0"
        $cb.IsChecked = ($item.Rec -eq "Yes")
        [System.Windows.Controls.Grid]::SetColumn($cb, 0)
        [void]$g.Children.Add($cb)

        $badge = New-Object System.Windows.Controls.TextBlock
        $badge.FontSize = 11; $badge.FontWeight = "SemiBold"; $badge.VerticalAlignment = "Center"; $badge.Margin = "10,0,2,0"
        [System.Windows.Controls.Grid]::SetColumn($badge, 1)
        [void]$g.Children.Add($badge)

        $row.Child = $g
        [void]$PrivacyPanel.Children.Add($row)
        $script:PrivEntries += @{ Row = $row; Box = $cb; Badge = $badge; Item = $item; Header = $hdr; Applied = $false }
    }
}

function Refresh-PrivacyLabels {
    $isTR = ($script:Lang -eq "TR")
    foreach ($e in $script:PrivEntries) {
        $stateTxt = if ($e.Applied) { if ($isTR) { " [AKTİF]" } else { " [ON]" } } else { "" }
        $e.Box.Content = ($(if ($isTR) { $e.Item.TR } else { $e.Item.EN })) + $stateTxt
        $e.Box.Foreground = if ($e.Applied) { "#4ADE80" } else { "#F1F5F9" }
        $e.Box.ToolTip = "$($e.Item.Path) -> $($e.Item.Name) = $($e.Item.Val)"
        switch ($e.Item.Rec) {
            "Yes"     { $e.Badge.Text = if ($isTR) { "● evet" } else { "● yes" }; $e.Badge.Foreground = "#4ADE80" }
            "Limited" { $e.Badge.Text = if ($isTR) { "▲ koşullu" } else { "▲ limited" }; $e.Badge.Foreground = "#FBBF24" }
            "No"      { $e.Badge.Text = if ($isTR) { "■ hayır" } else { "■ no" }; $e.Badge.Foreground = "#FCA5A5" }
        }
    }
}

function Invoke-ScanPrivacy {
    foreach ($e in $script:PrivEntries) {
        $it = $e.Item
        $cur = Get-ItemProperty -Path $it.Path -Name $it.Name -ErrorAction SilentlyContinue
        $e.Applied = ($null -ne $cur -and "$($cur.$($it.Name))" -eq "$($it.Val)")
    }
    Refresh-PrivacyLabels
    Write-Log "Privacy status scanned." "OK"
}

$TxtPrivSearch.Add_TextChanged({
    $q = $TxtPrivSearch.Text.Trim().ToLower()
    foreach ($e in $script:PrivEntries) {
        $match = [string]::IsNullOrEmpty($q) -or $e.Item.TR.ToLower().Contains($q) -or $e.Item.EN.ToLower().Contains($q) -or $e.Item.Cat.ToLower().Contains($q)
        $e.Row.Visibility = if ($match) { "Visible" } else { "Collapsed" }
    }
})

$BtnPrivSelectRec.Add_Click({ foreach ($e in $script:PrivEntries) { $e.Box.IsChecked = ($e.Item.Rec -eq "Yes") } })
$BtnPrivClear.Add_Click({ foreach ($e in $script:PrivEntries) { $e.Box.IsChecked = $false } })
$BtnPrivScan.Add_Click({ Invoke-ScanPrivacy })
$BtnPrivApply.Add_Click({
    foreach ($e in ($script:PrivEntries | Where-Object { $_.Box.IsChecked })) {
        $it = $e.Item
        if ($it.Admin -and -not (Need-Admin $it.Name)) { continue }
        Set-Reg -Path $it.Path -Name $it.Name -Value $it.Val -Type $it.Type
    }
    Write-Log "Selected privacy settings applied." "DONE"
})
$BtnPrivUndo.Add_Click({
    foreach ($e in ($script:PrivEntries | Where-Object { $_.Box.IsChecked })) {
        $it = $e.Item
        if ($it.Admin -and -not (Need-Admin $it.Name)) { continue }
        if ($null -eq $it.Def) { Remove-RegValue -Path $it.Path -Name $it.Name }
        else { Set-Reg -Path $it.Path -Name $it.Name -Value $it.Def -Type $it.Type }
    }
    Write-Log "Selected privacy settings reverted." "DONE"
})

# ==============================================================================
# UYGULAMA KARTLARI + CANLI ARAMA
# ==============================================================================
$script:AppCheckBoxes = @(); $script:AppCards = @(); $script:InstalledCount = 0
function Update-SelectedCount { $c = ($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked }).Count; $TxtSelectedCount.Text = if ($script:Lang -eq "TR") { "Seçili: $c" } else { "Selected: $c" } }
function Refresh-AppLabels {
    $isTR = ($script:Lang -eq "TR")
    $instTag = if ($isTR) { "[YÜKLÜ]" } else { "[INSTALLED]" }
    $catMap = @{
        "Browser" = $(if($isTR){"Tarayıcılar"}else{"Browsers"})
        "Google Ecosystem" = $(if($isTR){"Google Ekosistemi"}else{"Google Ecosystem"})
        "Microsoft Ecosystem" = $(if($isTR){"Microsoft Ekosistemi"}else{"Microsoft Ecosystem"})
        "Microsoft" = $(if($isTR){"Microsoft Araçları"}else{"Microsoft Tools"})
        "Communication" = $(if($isTR){"İletişim"}else{"Communication"})
        "Development" = $(if($isTR){"Geliştirme"}else{"Development"})
        "Document" = $(if($isTR){"Doküman"}else{"Document"})
        "Gaming" = $(if($isTR){"Oyun (Gaming)"}else{"Gaming"})
        "Multimedia" = $(if($isTR){"Multimedya"}else{"Multimedia"})
        "Pro Tools" = $(if($isTR){"Pro Araçlar"}else{"Pro Tools"})
        "Utilities" = $(if($isTR){"Yardımcı Araçlar"}else{"Utilities"})
    }
    foreach ($c in $script:AppCards) {
        if ($c.Header -and $catMap.ContainsKey($c.CatKey)) { $c.Header.Text = $catMap[$c.CatKey] }
    }
    foreach ($entry in $script:AppCheckBoxes) {
        if ($entry.Outdated) {
            $outTag = if ($isTR) { "[GÜNCEL DEĞİL]" } else { "[OUTDATED]" }
            $entry.Box.Content = "▲ $($entry.App.Name) $outTag"
            $entry.Box.Foreground = New-Brush "#FBBF24"
            $entry.Box.FontWeight = "SemiBold"
            $entry.Box.IsEnabled = $true
            $entry.Box.ToolTip = if ($isTR) { "$($entry.App.Name) yüklü ama güncel değil! Seçip 'Seçilenleri Kur / Güncelle' veya 'Tümünü Güncelle' butonuna basın." } else { "$($entry.App.Name) is installed but outdated! Check and upgrade." }
        } elseif ($entry.Installed) {
            $entry.Box.Content = "✓ $($entry.App.Name) $instTag"
            $entry.Box.Foreground = New-Brush "#4ADE80"
            $entry.Box.FontWeight = "SemiBold"
            $entry.Box.IsChecked = $false
            $entry.Box.IsEnabled = $false
            $entry.Box.ToolTip = if ($isTR) { "$($entry.App.Name) zaten kurulu ($($entry.App.Id)). Tekrar kurulum kilitlendi." } else { "$($entry.App.Name) is already installed ($($entry.App.Id))." }
        } else {
            $entry.Box.Content = "○ $($entry.App.Name)"
            $entry.Box.Foreground = New-Brush "#E2E8F0"
            $entry.Box.FontWeight = "Normal"
            $entry.Box.IsEnabled = $true
            $entry.Box.ToolTip = if ($isTR) { "Kurulum için seçin • WinGet: $($entry.App.Id)" } else { "Select to install • WinGet: $($entry.App.Id)" }
        }
    }
    Update-SelectedCount
}

$script:CatAccordions = @()
$script:AllCatsOpen = $true
$script:CatIcons = @{
    "Browser" = "🌐"; "Microsoft Ecosystem" = "⊞"; "Microsoft" = "⊞";
    "Communication" = "💬"; "Gaming" = "🎮"; "Multimedia" = "🎬";
    "Pro Tools" = "🛠"; "Development" = "💻"; "Document" = "📄";
    "Utilities" = "⚙"; "Security" = "🛡"; "Core" = "★"
}
$script:IconCacheDir = Join-Path $env:TEMP "ASTR_Icons"
if (-not (Test-Path $script:IconCacheDir)) { New-Item -Path $script:IconCacheDir -ItemType Directory -Force | Out-Null }

$script:AppDomainMap = @{
    "Google.Chrome" = "google.com"; "Brave.Brave" = "brave.com"; "Mozilla.Firefox" = "mozilla.org";
    "TorProject.TorBrowser" = "torproject.org"; "Google.GoogleDrive" = "drive.google.com";
    "Discord.Discord" = "discord.com"; "Vencord.Vesktop" = "github.com"; "Mumble.Mumble.Client" = "mumble.info";
    "TeamSpeakSystems.TeamSpeakClient" = "teamspeak.com"; "Chatterino.Chatterino" = "chatterino.com";
    "Element.Element" = "element.io"; "Telegram.TelegramDesktop" = "telegram.org";
    "WhatsApp.WhatsApp" = "whatsapp.com"; "Signal.Signal" = "signal.org"; "Slack.Slack" = "slack.com";
    "Zoom.Zoom" = "zoom.us"; "Mozilla.Thunderbird" = "thunderbird.net";
    "Valve.Steam" = "store.steampowered.com"; "EpicGames.EpicGamesLauncher" = "epicgames.com";
    "Ubisoft.Connect" = "ubisoft.com"; "ElectronicArts.EADesktop" = "ea.com"; "Blizzard.BattleNet" = "battle.net";
    "GOG.Galaxy" = "gog.com"; "Playnite.Playnite" = "playnite.link"; "Roblox.Roblox" = "roblox.com";
    "Nvidia.GeForceNow" = "nvidia.com"; "ItchIo.Itch" = "itch.io"; "Overwolf.CurseForge" = "curseforge.com";
    "Modrinth.ModrinthApp" = "modrinth.com"; "PrismLauncher.PrismLauncher" = "prismlauncher.org";
    "HeroicGamesLauncher.HeroicGamesLauncher" = "heroicgameslauncher.com";
    "OBSProject.OBSStudio" = "obsproject.com"; "Streamlabs.Streamlabs" = "streamlabs.com";
    "Audacity.Audacity" = "audacityteam.org"; "VideoLAN.VLC" = "videolan.org";
    "Spotify.Spotify" = "spotify.com"; "HandBrake.HandBrake" = "handbrake.fr";
    "Gyan.FFmpeg" = "ffmpeg.org"; "Meltytech.Shotcut" = "shotcut.org"; "KDE.Kdenlive" = "kdenlive.org";
    "Elgato.StreamDeck" = "elgato.com"; "Elgato.CameraHub" = "elgato.com"; "VB-Audio.Voicemeeter" = "vb-audio.com";
    "VB-Audio.Voicemeeter.Banana" = "vb-audio.com"; "BlenderFoundation.Blender" = "blender.org";
    "GIMP.GIMP" = "gimp.org"; "Inkscape.Inkscape" = "inkscape.org"; "KDE.Krita" = "krita.org";
    "ShareX.ShareX" = "getsharex.com"; "Microsoft.VisualStudioCode" = "code.visualstudio.com";
    "Git.Git" = "git-scm.com"; "GitHub.GitHubDesktop" = "github.com"; "OpenJS.NodeJS.LTS" = "nodejs.org";
    "Python.Python.3.12" = "python.org"; "Docker.DockerDesktop" = "docker.com"; "Postman.Postman" = "postman.com";
    "Notepad++.Notepad++" = "notepad-plus-plus.org"; "SublimeHQ.SublimeText.4" = "sublimetext.com";
    "7zip.7zip" = "7-zip.org"; "RARLab.WinRAR" = "win-rar.com"; "voidtools.Everything" = "voidtools.com";
    "qBittorrent.qBittorrent" = "qbittorrent.org"; "Bitwarden.Bitwarden" = "bitwarden.com";
    "KeePassXCTeam.KeePassXC" = "keepassxc.org"; "Microsoft.PowerToys" = "learn.microsoft.com";
    "Microsoft.WindowsTerminal" = "learn.microsoft.com"; "RevoUninstaller.RevoUninstaller" = "revouninstaller.com";
    "REALiX.HWiNFO" = "hwinfo.com"; "CPUID.CPU-Z" = "cpuid.com"; "CPUID.HWMonitor" = "cpuid.com";
    "TechPowerUp.GPU-Z" = "techpowerup.com"; "TechPowerUp.NVCleanstall" = "techpowerup.com";
    "Guru3D.Afterburner" = "msi.com"; "Guru3D.RTSS" = "guru3d.com"; "Rem0o.FanControl" = "getfancontrol.com";
    "Logitech.GHUB" = "logitechg.com"; "Corsair.iCUE.5" = "corsair.com"; "SteelSeries.GG" = "steelseries.com";
    "OpenRGB.OpenRGB" = "openrgb.org"; "WhirlwindFX.SignalRGB" = "signalrgb.com";
    "OCBase.OCCT.Personal" = "ocbase.com"; "FinalWire.AIDA64.Extreme" = "aida64.com";
    "Bitsum.ProcessLasso" = "bitsum.com"; "Wagnardsoft.DisplayDriverUninstaller" = "wagnardsoft.com";
    "seerge.g-helper" = "github.com"; "Rufus.Rufus" = "rufus.ie"; "Proton.ProtonVPN" = "protonvpn.com";
    "MullvadVPN.MullvadVPN" = "mullvad.net"; "WireGuard.WireGuard" = "wireguard.com";
    "WiresharkFoundation.Wireshark" = "wireshark.org"; "LibreOffice.LibreOffice" = "libreoffice.org";
    "Obsidian.Obsidian" = "obsidian.md"; "Notion.Notion" = "notion.so"; "SumatraPDF.SumatraPDF" = "sumatrapdfreader.org";
    "AnyDeskSoftwareGmbH.AnyDesk" = "anydesk.com"; "TeamViewer.TeamViewer" = "teamviewer.com";
    "Dropbox.Dropbox" = "dropbox.com"; "Cloudflare.Warp" = "one.one.one.one";
    "Vivaldi.Vivaldi" = "vivaldi.com"; "VivaldiTechnologies.Vivaldi" = "vivaldi.com";
    "LibreWolf.LibreWolf" = "librewolf.net"; "Zen-Team.Zen-Browser" = "zen-browser.app";
    "Ablaze.Floorp" = "floorp.app"; "Waterfox.Waterfox" = "waterfox.net";
    "LocalSend.LocalSend" = "localsend.org"; "CrystalDewWorld.CrystalDiskMark" = "crystalmark.info";
    "CrystalDewWorld.CrystalDiskInfo" = "crystalmark.info"; "Giorgiotani.Peazip" = "peazip.github.io";
    "WinDirStat.WinDirStat" = "windirstat.net"; "Klocman.BulkCrapUninstaller" = "bcuninstaller.com";
    "CharlesMilette.TranslucentTB" = "github.com"; "Flow-Launcher.Flow-Launcher" = "flowlauncher.com";
    "M2Team.NanaZip" = "github.com"; "SomePythonThings.WingetUIStore" = "marticliment.com";
    "MartiCliment.UniGetUI" = "marticliment.com"; "CodeSector.TeraCopy" = "codesector.com";
    "JAMSoftware.TreeSize.Free" = "jam-software.com"; "Open-Shell.Open-Shell-Menu" = "github.com";
    "Parsec.Parsec" = "parsec.app"; "Opera.Opera" = "opera.com"; "Opera.OperaGX" = "opera.com"
}

function Infer-AppDomain {
    param([string]$AppId)
    if ($script:AppDomainMap.ContainsKey($AppId)) { return $script:AppDomainMap[$AppId] }
    $parts = $AppId.Split('.')
    $pub = $parts[0].ToLowerInvariant() -replace '[^a-z0-9-]', ''
    $override = @{
        "microsoft" = "microsoft.com"; "google" = "google.com"; "mozilla" = "mozilla.org";
        "adobe" = "adobe.com"; "apple" = "apple.com"; "amazon" = "amazon.com";
        "jetbrains" = "jetbrains.com"; "valve" = "steampowered.com"; "epicgames" = "epicgames.com";
        "oracle" = "oracle.com"; "eclipseadoptium" = "adoptium.net"; "python" = "python.org";
        "openjs" = "nodejs.org"; "rustlang" = "rust-lang.org"; "golang" = "go.dev";
        "videolan" = "videolan.org"; "notepad++" = "notepad-plus-plus.org"; "github" = "github.com";
        "brave" = "brave.com"; "discord" = "discord.com"; "spotify" = "spotify.com";
        "steam" = "steampowered.com"; "vivaldi" = "vivaldi.com"; "opera" = "opera.com";
        "kde" = "kde.org"; "gimp" = "gimp.org"; "blender" = "blender.org";
        "7zip" = "7-zip.org"; "rarlab" = "win-rar.com"; "voidtools" = "voidtools.com";
        "audacity" = "audacityteam.org"; "handbrake" = "handbrake.fr"; "obsproject" = "obsproject.com";
        "cpuid" = "cpuid.com"; "techpowerup" = "techpowerup.com"; "realix" = "hwinfo.com";
        "guru3d" = "guru3d.com"; "rem0o" = "getfancontrol.com"; "bitwarden" = "bitwarden.com";
        "keepassxcteam" = "keepassxc.org"; "proton" = "proton.me"; "mullvadvpn" = "mullvad.net";
        "wireguard" = "wireguard.com"; "qbittorrent" = "qbittorrent.org"; "libreoffice" = "libreoffice.org";
        "sumatrapdf" = "sumatrapdfreader.org"; "obsidian" = "obsidian.md"; "notion" = "notion.so";
        "slack" = "slack.com"; "zoom" = "zoom.us"; "telegram" = "telegram.org";
        "signal" = "signal.org"; "whatsapp" = "whatsapp.com"; "element" = "element.io";
        "elgato" = "elgato.com"; "logitech" = "logitechg.com"; "corsair" = "corsair.com";
        "steelseries" = "steelseries.com"; "razerinc" = "razer.com"; "asus" = "asus.com";
        "nvidia" = "nvidia.com"; "amd" = "amd.com"; "intel" = "intel.com";
        "docker" = "docker.com"; "postman" = "postman.com"; "sublimehq" = "sublimetext.com";
        "hashiCorp" = "hashicorp.com"; "git" = "git-scm.com"; "rufus" = "rufus.ie";
        "teamviewer" = "teamviewer.com"; "anydesksoftwaregmbh" = "anydesk.com"; "dropbox" = "dropbox.com";
        "cloudflare" = "cloudflare.com"; "streamlabs" = "streamlabs.com"; "vb-audio" = "vb-audio.com";
        "blizzard" = "battle.net"; "gog" = "gog.com"; "electronicarts" = "ea.com";
        "ubisoft" = "ubisoft.com"; "roblox" = "roblox.com"; "playnite" = "playnite.link"
    }
    if ($override.ContainsKey($pub)) { return $override[$pub] }
    if ($pub.Length -ge 3) { return "$pub.com" }
    return ""
}

function Get-AppIconImage {
    param([string]$AppId, [string]$FallbackChar)
    $safeId = ($AppId -replace '[^A-Za-z0-9_.-]', '_')
    $cachePath = Join-Path $script:IconCacheDir "$safeId.png"
    $domain = Infer-AppDomain $AppId

    if (-not (Test-Path $cachePath) -and $domain) {
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $wc = New-Object System.Net.WebClient
            $wc.Headers.Add("User-Agent","ASTR-WinUtil/17")
            $wc.DownloadFile("https://www.google.com/s2/favicons?sz=128&domain=$domain", $cachePath)
        } catch {}
    }

    if ((Test-Path $cachePath) -and ((Get-Item $cachePath).Length -gt 80)) {
        try {
            $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
            $bmp.BeginInit()
            $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
            $bmp.UriSource = New-Object System.Uri($cachePath)
            $bmp.EndInit()
            $bmp.Freeze()
            $img = New-Object System.Windows.Controls.Image
            $img.Width = 26; $img.Height = 26
            $img.Stretch = [System.Windows.Media.Stretch]::Uniform
            $img.SnapsToDevicePixels = $true
            [System.Windows.Media.RenderOptions]::SetBitmapScalingMode($img, [System.Windows.Media.BitmapScalingMode]::HighQuality)
            $img.Source = $bmp
            return $img
        } catch {}
    }
    return $null
}

$script:AppIconsLoaded = $false
function Populate-RealAppIcons {
    if ($script:AppIconsLoaded) { return }
    $script:AppIconsLoaded = $true
    $isTR = ($script:Lang -eq "TR")
    $total = $script:AppCheckBoxes.Count
    $needFetch = 0
    foreach ($e in $script:AppCheckBoxes) {
        $safeId = ($e.App.Id -replace '[^A-Za-z0-9_.-]', '_')
        if (-not (Test-Path (Join-Path $script:IconCacheDir "$safeId.png"))) { $needFetch++ }
    }
    if ($needFetch -gt 5) {
        Show-BusyOverlay -Title ($(if ($isTR) { "Uygulama simgeleri yükleniyor..." } else { "Loading app icons..." })) -Detail ($(if ($isTR) { "İlk açılışta simgeler önbelleğe alınıyor. Sonraki açılışlar anlık olacak." } else { "Caching icons for first launch. Future opens will be instant." })) -Total $total
    }
    $i = 0
    foreach ($e in $script:AppCheckBoxes) {
        if ($script:CancelInstall) { break }
        $i++
        if ($needFetch -gt 5 -and ($i % 4 -eq 0 -or $i -eq $total)) {
            $pct = [int][math]::Round(($i / $total) * 100, 0)
            $BarBusyProgress.IsIndeterminate = $false
            $BarBusyProgress.Value = $pct
            $TxtBusyPct.Text = "$i / $total (%$pct)"
            Update-UI
        }
        if (-not $e.IconSlot) { continue }
        $realImg = Get-AppIconImage -AppId $e.App.Id -FallbackChar ""
        if ($realImg) {
            $e.IconSlot.Child = $realImg
            $e.IconSlot.Background = "Transparent"
        }
    }
    if ($needFetch -gt 5) { Hide-BusyOverlay }
}

foreach ($cat in ($script:AppCatalog | ForEach-Object { $_.Category } | Select-Object -Unique)) {
    $card = New-Object System.Windows.Controls.Border
    $card.Background = "#10131A"; $card.BorderBrush = "#262B36"; $card.BorderThickness = "1"
    $card.CornerRadius = "10"; $card.Padding = "12,9"; $card.Margin = "0,0,0,10"
    $card.HorizontalAlignment = "Stretch"
    $stack = New-Object System.Windows.Controls.StackPanel
    $ico = if ($script:CatIcons.ContainsKey($cat)) { $script:CatIcons[$cat] } else { "📦" }

    # Accordion clickable header
    $hdrBtn = New-Object System.Windows.Controls.Button
    $hdrBtn.Background = "Transparent"; $hdrBtn.BorderThickness = "0"; $hdrBtn.HorizontalContentAlignment = "Left"
    $hdrBtn.Padding = "0,0,0,6"; $hdrBtn.Cursor = "Hand"
    $t = New-Object System.Windows.Controls.TextBlock
    $catApps = @($script:AppCatalog | Where-Object { $_.Category -eq $cat })
    $t.Text = "▾  $ico  $cat ($($catApps.Count))"; $t.FontSize = 13; $t.FontWeight = "Bold"; $t.Foreground = "#F1F5F9"
    $hdrBtn.Content = $t
    [void]$stack.Children.Add($hdrBtn)

    $tileWrap = New-Object System.Windows.Controls.WrapPanel
    $tileWrap.Orientation = "Horizontal"
    $hdrBtn.Tag = @{ Wrap = $tileWrap; Label = $t; BaseText = "$ico  $cat ($($catApps.Count))"; Open = $true }
    $script:CatAccordions += $hdrBtn.Tag
    $hdrBtn.Add_Click({
        $d = $this.Tag
        $d.Open = -not $d.Open
        $d.Wrap.Visibility = if ($d.Open) { "Visible" } else { "Collapsed" }
        $d.Label.Text = if ($d.Open) { "▾  $($d.BaseText)" } else { "▸  $($d.BaseText)" }
    })

    $ce = @()
    foreach ($app in ($script:AppCatalog | Where-Object { $_.Category -eq $cat })) {
        $tile = New-Object System.Windows.Controls.Border
        $tile.Background = "#161B26"; $tile.BorderBrush = "#262B36"; $tile.BorderThickness = "1"
        $tile.CornerRadius = "8"; $tile.Padding = "7,5"; $tile.Margin = "0,0,6,6"
        $tile.MinWidth = 205
        $row = New-Object System.Windows.Controls.StackPanel
        $row.Orientation = "Horizontal"; $row.VerticalAlignment = "Center"

        $iconSlot = New-Object System.Windows.Controls.Border
        $iconSlot.Width = 28; $iconSlot.Height = 28; $iconSlot.Margin = "0,0,7,0"; $iconSlot.Background = "Transparent"
        $mono = New-Object System.Windows.Controls.TextBlock
        $mono.Text = $ico; $mono.FontSize = 12; $mono.HorizontalAlignment = "Center"; $mono.VerticalAlignment = "Center"
        $iconSlot.Child = $mono

        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.ToolTip = "WinGet ID: $($app.Id)"
        $cb.Margin = "0"; $cb.VerticalAlignment = "Center"
        $cb.Add_Checked({ Update-SelectedCount }); $cb.Add_Unchecked({ Update-SelectedCount })
        [void]$row.Children.Add($iconSlot)
        [void]$row.Children.Add($cb)
        $cm = New-Object System.Windows.Controls.ContextMenu
        $miInst = New-Object System.Windows.Controls.MenuItem
        $miInst.Header = "⬇ Kur / Güncelle ($($app.Name))"
        $miInst.Tag = $app
        $miInst.Add_Click({
            $aObj = $this.Tag
            foreach ($x in $script:AppCheckBoxes) { $x.Box.IsChecked = ($x.App.Id -eq $aObj.Id) }
            Update-SelectedCount
            $BtnInstallApps.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        })
        $miRem = New-Object System.Windows.Controls.MenuItem
        $miRem.Header = "🗑 Kaldır ($($app.Name))"
        $miRem.Tag = $app
        $miRem.Add_Click({
            $aObj = $this.Tag
            foreach ($x in $script:AppCheckBoxes) { $x.Box.IsChecked = ($x.App.Id -eq $aObj.Id) }
            Update-SelectedCount
            $BtnUninstallApps.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        })
        [void]$cm.Items.Add($miInst); [void]$cm.Items.Add($miRem)
        $tile.ContextMenu = $cm
        $tile.Child = $row
        [void]$tileWrap.Children.Add($tile)
        $entry = @{ Box = $cb; Tile = $tile; IconSlot = $iconSlot; App = $app; Installed = $false; Outdated = $false }
        $script:AppCheckBoxes += $entry; $ce += $entry
    }
    [void]$stack.Children.Add($tileWrap)
    $card.Child = $stack; [void]$AppsWrapPanel.Children.Add($card)
    $script:AppCards += @{ Card = $card; Entries = $ce; Header = $t; CatKey = $cat }
}

$TxtAppSearch.Add_TextChanged({
    $q = $TxtAppSearch.Text.Trim().ToLower()
    foreach ($c in $script:AppCards) {
        $any = $false
        foreach ($e in $c.Entries) {
            $m = [string]::IsNullOrEmpty($q) -or $e.App.Name.ToLower().Contains($q) -or $e.App.Id.ToLower().Contains($q)
            $e.Box.Visibility = if ($m) { "Visible" } else { "Collapsed" }; if ($e.Tile) { $e.Tile.Visibility = $e.Box.Visibility }
            if ($m) { $any = $true }
        }
        $c.Card.Visibility = if ($any) { "Visible" } else { "Collapsed" }
    }
})

$script:CurrentAppStatusFilter = "All"
$script:RecentlyUpdatedIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)

function Normalize-AppToken {
    param([string]$s)
    if ([string]::IsNullOrWhiteSpace($s)) { return "" }
    $n = $s.ToLowerInvariant()
    $n = $n -replace '\([^\)]*\)', ''
    $n = $n -replace '\[[^\]]*\]', ''
    $n = $n -replace '\b(x64|x86|64-bit|32-bit|desktop|launcher|browser|media player|home cinema|edition|lts|stable|free|portable)\b', ''
    $n = $n -replace '[^a-z0-9\+\.#]+', ' '
    return $n.Trim()
}

function Get-InstalledAppInventory {
    # 1. Windows Registry Uninstall Keys (HKLM, WOW6432Node, HKCU)
    $regNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $regPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($rp in $regPaths) {
        try {
            $items = Get-ItemProperty -Path $rp -ErrorAction SilentlyContinue
            foreach ($it in $items) {
                if ($it.DisplayName -and $it.DisplayName.Trim().Length -ge 2) {
                    [void]$regNames.Add($it.DisplayName.Trim())
                }
            }
        } catch {}
    }

    # 2. AppX / Store packages (display names & package names)
    $appxNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    try {
        foreach ($px in (Get-AppxPackage -ErrorAction SilentlyContinue)) {
            if ($px.Name) { [void]$appxNames.Add($px.Name) }
        }
    } catch {}

    # 3. WinGet list & upgrade (strip ANSI escape codes & spinner lines)
    $ansiRe = '\x1b\[[0-9;]*[A-Za-z]'
    $wingetListLines = @()
    $wingetUpdLines  = @()
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        try {
            $rawL = & winget list --accept-source-agreements 2>$null
            $afterSep = $false
            foreach ($ln in $rawL) {
                $clean = ($ln -replace $ansiRe, '').Trim()
                if (-not $clean) { continue }
                if ($clean -match '^-{5,}') { $afterSep = $true; continue }
                if ($afterSep) { $wingetListLines += $clean }
            }
        } catch {}
        try {
            $rawU = & winget upgrade --accept-source-agreements 2>$null
            $afterSep = $false
            foreach ($ln in $rawU) {
                $clean = ($ln -replace $ansiRe, '').Trim()
                if (-not $clean) { continue }
                if ($clean -match '^-{5,}') { $afterSep = $true; continue }
                if ($afterSep -and $clean -notmatch 'upgrades? available|yükseltme mevcut|paket bulunamadı|no installed package') {
                    $wingetUpdLines += $clean
                }
            }
        } catch {}
    }

    return @{
        RegNames  = @($regNames)
        RegBlob   = ($regNames -join "`n").ToLowerInvariant()
        AppxBlob  = ($appxNames -join "`n").ToLowerInvariant()
        ListLines = $wingetListLines
        ListBlob  = ($wingetListLines -join "`n").ToLowerInvariant()
        UpdLines  = $wingetUpdLines
        UpdBlob   = ($wingetUpdLines -join "`n").ToLowerInvariant()
    }
}

$script:AppAliases = @{
    "Brave.Brave"                      = @("brave")
    "Google.Chrome"                    = @("google chrome")
    "Mozilla.Firefox"                  = @("mozilla firefox")
    "EpicGames.EpicGamesLauncher"      = @("epic games launcher","epic games")
    "Valve.Steam"                      = @("steam")
    "Discord.Discord"                  = @("discord")
    "7zip.7zip"                        = @("7-zip")
    "RARLab.WinRAR"                    = @("winrar")
    "OBSProject.OBSStudio"             = @("obs studio")
    "VideoLAN.VLC"                     = @("vlc media player")
    "Microsoft.VisualStudioCode"       = @("visual studio code")
    "Microsoft.PowerToys"              = @("powertoys")
    "Microsoft.WindowsTerminal"        = @("windows terminal")
    "Git.Git"                          = @("git version","git")
    "voidtools.Everything"             = @("everything")
    "ShareX.ShareX"                    = @("sharex")
    "Notepad++.Notepad++"              = @("notepad++")
    "qBittorrent.qBittorrent"          = @("qbittorrent")
    "Telegram.TelegramDesktop"         = @("telegram desktop")
    "WhatsApp.WhatsApp"                = @("whatsapp")
    "Spotify.Spotify"                  = @("spotify")
    "Blizzard.BattleNet"               = @("battle.net")
    "GOG.Galaxy"                       = @("gog galaxy")
    "ElectronicArts.EADesktop"         = @("ea app","ea desktop")
    "Ubisoft.Connect"                  = @("ubisoft connect")
    "Playnite.Playnite"                = @("playnite")
    "RevoUninstaller.RevoUninstaller"  = @("revo uninstaller")
    "CPUID.CPU-Z"                      = @("cpu-z")
    "CPUID.HWMonitor"                  = @("hwmonitor")
    "REALiX.HWiNFO"                    = @("hwinfo")
    "TechPowerUp.GPU-Z"                = @("gpu-z")
    "Guru3D.Afterburner"               = @("msi afterburner")
    "Wagnardsoft.DisplayDriverUninstaller" = @("display driver uninstaller")
}

function Invoke-ScanInstalled {
    $isTR = ($script:Lang -eq "TR")
    $TxtScanStatus.Text = if ($isTR) { "Yüklü (WinGet + Kayıt Defteri + Store) & güncel olmayanlar taranıyor..." } else { "Scanning installed (WinGet + Registry + Store) & outdated apps..." }
    Update-UI

    $inv = Get-InstalledAppInventory
    $cnt = 0; $outCnt = 0

    foreach ($e in $script:AppCheckBoxes) {
        $idLower = $e.App.Id.ToLowerInvariant()
        $idEsc   = [regex]::Escape($idLower)
        $cleanName = Normalize-AppToken $e.App.Name
        $isInst = $false

        # Match 1: WinGet list by exact ID (or prefix before truncation ellipsis)
        if ($inv.ListBlob -match $idEsc) {
            $isInst = $true
        }

        # Match 2: Registry DisplayName & aliases
        if (-not $isInst -and $script:AppAliases.ContainsKey($e.App.Id)) {
            foreach ($al in $script:AppAliases[$e.App.Id]) {
                $alEsc = [regex]::Escape($al)
                if (($inv.RegBlob -match "(?m)^.*$alEsc.*$") -or ($inv.ListBlob -match $alEsc) -or ($inv.AppxBlob -match $alEsc)) {
                    # Avoid short generic false positives like "git" matching "digital"
                    if ($al -eq "git") {
                        if ($inv.RegNames | Where-Object { $_ -match '^Git(\s|$|-|\()' }) { $isInst = $true; break }
                    } else {
                        $isInst = $true; break
                    }
                }
            }
        }

        # Match 3: Clean display name exact word-boundary check in Registry or WinGet
        if (-not $isInst -and $cleanName.Length -ge 4) {
            $cnEsc = [regex]::Escape($cleanName)
            if (($inv.RegNames | Where-Object { (Normalize-AppToken $_) -eq $cleanName -or $_ -match "(?i)^$cnEsc(\s|$|-|\()" }) -or
                ($inv.ListBlob -match "(?i)\b$cnEsc\b")) {
                $isInst = $true
            }
        }

        # Outdated check: strict match ONLY against actual upgrade rows
        $isOut = $false
        if ($isInst -and $inv.UpdLines.Count -gt 0 -and -not $script:RecentlyUpdatedIds.Contains($e.App.Id)) {
            foreach ($ul in $inv.UpdLines) {
                $ulLow = $ul.ToLowerInvariant()
                if ($ulLow -match $idEsc) { $isOut = $true; break }
                if ($cleanName.Length -ge 5 -and $ulLow.StartsWith($cleanName + " ")) { $isOut = $true; break }
                if ($idLower.Length -ge 14) {
                    $idPrefix = $idLower.Substring(0, 12)
                    if ($ulLow -match [regex]::Escape($idPrefix)) { $isOut = $true; break }
                }
            }
        }

        $e.Installed = $isInst
        $e.Outdated  = $isOut
        if ($isInst) {
            $cnt++
            if (-not $isOut) { $e.Box.IsChecked = $false }
        }
        if ($isOut) { $outCnt++ }
    }

    $script:InstalledCount = $cnt
    Refresh-AppLabels
    if ($script:CurrentAppStatusFilter -and $script:CurrentAppStatusFilter -ne "All") {
        Filter-AppsByStatus $script:CurrentAppStatusFilter
    } else {
        $TxtScanStatus.Text = if ($isTR) {
            "Yüklü: $cnt / $($script:AppCheckBoxes.Count) • Güncel değil: $outCnt • Yüklü değil: $($script:AppCheckBoxes.Count - $cnt)"
        } else {
            "Installed: $cnt / $($script:AppCheckBoxes.Count) • Outdated: $outCnt • Not installed: $($script:AppCheckBoxes.Count - $cnt)"
        }
    }
}

# ==============================================================================
# DİL DEĞİŞTİRİCİ (TR / EN)
# ==============================================================================
function Set-Language {
    param([string]$Lang)
    $script:Lang = $Lang; $isTR = ($Lang -eq "TR")
    if ($isTR) { $BtnLangTR.Background="#C8102E"; $BtnLangTR.BorderBrush="#FFFFFF"; $BtnLangEN.Background="#1E222B"; $BtnLangEN.BorderBrush="#3F4654" }
    else       { $BtnLangEN.Background="#C8102E"; $BtnLangEN.BorderBrush="#FFFFFF"; $BtnLangTR.Background="#1E222B"; $BtnLangTR.BorderBrush="#3F4654" }

    $AdminBadge.Background = if ($script:IsAdmin) { "#065F46" } else { "#92400E" }
    $AdminBadgeText.Text = if ($script:IsAdmin) { if ($isTR) {"Yönetici: AÇIK"} else {"Admin: ON"} } else { if ($isTR) {"Standart Kullanıcı"} else {"Standard User"} }
    $TxtAppSubtitle.Text = if ($isTR) { "Donanım özeti, Gizlilik (ShutUp10), Uygulama Kur, Debloat, Undo ve DNS aracı" } else { "Hardware summary, Privacy (ShutUp10), Installer, Debloat, Undo & DNS manager" }

    $TabSystem.Header  = if ($isTR) { "Sağlık & Donanım" } else { "Health & Hardware" }
    $TabPrivacy.Header = if ($isTR) { "Gizlilik (ShutUp10)" } else { "Privacy (ShutUp10)" }
    $TabInstall.Header = if ($isTR) { "Uygulama Kur" } else { "Install" }
    $TabTweaks.Header  = if ($isTR) { "Ayarlar & Debloat" } else { "Tweaks" }
    $TabConfig.Header  = if ($isTR) { "Yapılandırma & DNS" } else { "Config & DNS" }
    $TabUpdates.Header = if ($isTR) { "Güncelleme & Yedek" } else { "Updates & Backup" }
    $NavSystem.Content  = if ($isTR) { "♥  Sağlık & Donanım" } else { "♥  Health & Hardware" }
    $NavPrivacy.Content = if ($isTR) { "🛡  Gizlilik (ShutUp10)" } else { "🛡  Privacy (ShutUp10)" }
    $NavInstall.Content = if ($isTR) { "📦  Uygulama Kur" } else { "📦  App Installer" }
    $NavTweaks.Content  = if ($isTR) { "⚡  Ayarlar & Servisler" } else { "⚡  Tweaks & Services" }
    $NavConfig.Content  = if ($isTR) { "🌐  DNS & Onarım" } else { "🌐  DNS & Repair" }
    $NavUpdates.Content = if ($isTR) { "🔄  Güncelleme & Yedek" } else { "🔄  Updates & Backup" }

    $LblSysHeader.Text = if ($isTR) { "Sistem Sağlığı, BIOS ve Donanım Tanılama" } else { "System Health, BIOS & Hardware Diagnostics" }
    $BtnOpenHWiNFO.Content = if ($isTR) { "Fan RPM / Sıcaklık" } else { "Fan RPM / Temp" }
    $BtnOpenTaskMgr.Content = if ($isTR) { "Görev Yöneticisi" } else { "Task Manager" }
    $BtnRefreshSys.Content = if ($isTR) { "Yeniden Tara" } else { "Rescan" }
    $LblCardMobo.Text = if ($isTR) { "ANAKART & BIOS" } else { "MOTHERBOARD & BIOS" }
    $LblCardCPU.Text = if ($isTR) { "İŞLEMCİ & EKRAN KARTI" } else { "CPU & GRAPHICS" }
    $LblCardRAM.Text = if ($isTR) { "BELLEK (RAM / XMP / MHz)" } else { "MEMORY (RAM / XMP / MHz)" }
    $LblCardOS.Text = if ($isTR) { "WINDOWS & LİSANS" } else { "WINDOWS & LICENSE" }
    $LblDiagTitle.Text = if ($isTR) { "Otomatik Tanı & Önerilen BIOS / Donanım Kontrolleri" } else { "Auto Diagnostics & Recommended BIOS / Hardware Checks" }
    $LblDiskBarsTitle.Text = if ($isTR) { "Disk Doluluk ve Sağlık Durumu" } else { "Disk Usage & Health" }
    $LblProcStartTitle.Text = if ($isTR) { "Açık Uygulamalar & Görev Yöneticisi" } else { "Running Apps & Task Manager" }
    $BtnMiniTmApps.Content = if ($isTR) { "Açık Uygulamalar" } else { "Running Apps" }
    $BtnMiniTmStart.Content = if ($isTR) { "Otomatik Başlatma" } else { "Auto-Start" }
    $BtnSelectAllTweaks.Content = if ($isTR) { "Tümünü Seç" } else { "Select All" }
    $BtnClearAllTweaks.Content = if ($isTR) { "Seçimleri Temizle" } else { "Clear Selection" }

    $PrivLegYes.Content = if ($isTR) { "● evet (Önerilen)" } else { "● yes (Recommended)" }
    $PrivLegLim.Content = if ($isTR) { "▲ koşullu (Dikkat)" } else { "▲ limited (Caution)" }
    $PrivLegNo.Content  = if ($isTR) { "■ hayır (Riskli)" } else { "■ no (Risky)" }
    $LblPrivSearch.Text = if ($isTR) { "Ara:" } else { "Search:" }
    $BtnPrivSelectRec.Content = if ($isTR) { "Önerilenleri Seç (evet)" } else { "Select Recommended" }
    $BtnPrivClear.Content = if ($isTR) { "Temizle" } else { "Clear" }
    $BtnPrivScan.Content = if ($isTR) { "Mevcut Durumu Tara" } else { "Scan Status" }
    $BtnPrivUndo.Content = if ($isTR) { "Seçilenleri Geri Al" } else { "Revert Selected" }
    $BtnPrivApply.Content = if ($isTR) { "Seçilen Gizlilik Ayarlarını Uygula" } else { "Apply Selected Privacy" }
    $BtnRunShutUp10.Content = if ($isTR) { "Tam O&O ShutUp10++ Aç/Kur" } else { "Launch / Install OOSU10++" }

    $LegInstalled.Content = if ($isTR) { "● Yüklü (Yeşil)" } else { "● Installed (Green)" }

    $LegNotInstalled.Content = if ($isTR) { "○ Yüklü Değil" } else { "○ Not Installed" }
    $LblSearch.Text = if ($isTR) { "Ara:" } else { "Search:" }
    $BtnScanInstalled.Content = if ($isTR) { "Yüklü Durumu Tara" } else { "Scan Installed" }

    $BtnSelectAllApps.Content = if ($isTR) { "Tümünü Seç" } else { "Select All" }
    $BtnClearApps.Content = if ($isTR) { "Temizle" } else { "Clear" }
    $BtnUpgradeAllApps.Content = if ($isTR) { "Tümünü Güncelle" } else { "Upgrade All" }
    $BtnInstallApps.Content = if ($isTR) { "Seçilenleri Kur / Güncelle" } else { "Install / Upgrade Selected" }

    $BtnSaveProfile.Content = if ($isTR) { "Profil Kaydet (.json)" } else { "Save Profile (.json)" }
    $BtnLoadProfile.Content = if ($isTR) { "Profil Yükle" } else { "Load Profile" }
    $BtnCleanWingetCache.Content = if ($isTR) { "WinGet & Temp Önbellek Temizle" } else { "Clean WinGet & Temp Cache" }
    $BtnRunTweaks.Content = if ($isTR) { "Seçilenleri Uygula" } else { "Run Selected Tweaks" }
    $BtnUndoSelected.Content = if ($isTR) { "Seçilenleri Geri Al (Undo)" } else { "Undo Selected" }
    $BtnResetAll.Content = if ($isTR) { "Windows'u İlk Haline Döndür" } else { "Restore Fresh Windows Defaults" }
    $BtnUndoLastTw.Content = if ($isTR) { "↩ Son İşlemi Geri Al" } else { "↩ Undo Last" }
    $BtnBoostInternet.Content = if ($isTR) { "⚡ İnterneti Hızlandır" } else { "⚡ Boost Internet" }
    $BtnInstallOokla.Content = if ($isTR) { "Ookla CLI Kur" } else { "Install Ookla CLI" }
    $BtnBusyCancel.Content = if ($isTR) { "İptal Et" } else { "Cancel" }
    $BtnBatteryHealth.Content = if ($isTR) { "🔋 Pil" } else { "🔋 Battery" }
    $BtnCustomWinget.Content = if ($isTR) { "+ Özel ID" } else { "+ Custom ID" }
    $BtnRetryFailed.Content = if ($isTR) { "Başarısızları Tekrar Dene" } else { "Retry Failed" }
    $BtnCloseProgress.Content = if ($isTR) { "✓ Kapat" } else { "✓ Close" }
    $BtnWifiPasswords.Content = if ($isTR) { "📶 Kayıtlı Wi-Fi Şifreleri" } else { "📶 Saved Wi-Fi Passwords" }
    $BtnFixIconsTime.Content = if ($isTR) { "İkon Önbelleği & Saat Eşitle" } else { "Rebuild Icon Cache & Sync Time" }
    Update-UndoCountLabel
    $BtnToggleAllCats.Content = if ($script:AllCatsOpen) { if ($isTR) { "▾ Tümünü Daralt" } else { "▾ Collapse All" } } else { if ($isTR) { "▸ Tümünü Genişlet" } else { "▸ Expand All" } }
    $BtnRestartExplorer2.Content = if ($isTR) { "Masaüstü Arayüzünü Yenile (explorer.exe)" } else { "Refresh Desktop UI (explorer.exe)" }
    $LblLogTitle.Text = if ($isTR) { "Canlı İşlem Günlüğü" } else { "Live Activity Log" }
    $BtnClearLog.Content = if ($isTR) { "Temizle" } else { "Clear" }
    $BtnToggleLog.Content = if ($script:LogCollapsed) { if ($isTR) { "Genişlet ▲" } else { "Expand ▲" } } else { if ($isTR) { "Daralt ▼" } else { "Collapse ▼" } }
    $BtnExportReport.Content = if ($isTR) { "📄 Rapor Kaydet" } else { "📄 Save Report" }
    $BtnUninstallApps.Content = if ($isTR) { "Seçilenleri Kaldır" } else { "Uninstall Selected" }
    $BtnGamePing.Content = if ($isTR) { "🎮 Oyun Ping" } else { "🎮 Game Ping" }

    foreach ($k in $script:TweakMeta.Keys) {
        $cb = Get-Variable -Name $k -ValueOnly -ErrorAction SilentlyContinue
        if ($cb) { $cb.ToolTip = if ($isTR) { $script:TweakMeta[$k].TR } else { $script:TweakMeta[$k].EN } }
    }
    # --- EKOSİSTEMLER & UYGULAMA KUR ---
    $LblEcoTitle.Text = if ($isTR) { "Hızlı Ekosistemler:" } else { "Quick Ecosystems:" }
    $BtnEcoAll.Content = if ($isTR) { "Tümü" } else { "All" }
    $BtnEcoGaming.Content = if ($isTR) { "Oyun & Yayıncı" } else { "Gaming & Streaming" }
    $BtnEcoGitHub.Content = if ($isTR) { "GitHub Yıldızları" } else { "GitHub Stars" }
    $BtnFixStore.Content = if ($isTR) { "MS Store Kur/Onar" } else { "MS Store Fix" }
    $BtnDrvAmd.Content = if ($isTR) { "AMD Sürücü" } else { "AMD Drivers" }
    $BtnDrvNvidia.Content = if ($isTR) { "NVIDIA Sürücü" } else { "NVIDIA Drivers" }
    $BtnDrvIntel.Content = if ($isTR) { "Intel Sürücü" } else { "Intel Drivers" }
    $BtnRunShutUp10.Content = if ($isTR) { "O&O ShutUp10++ İndir ve Başlat" } else { "Download & Launch O&O ShutUp10++" }
    $BtnOpenShutUpSite.Content = if ($isTR) { "Resmi Web Sitesini Aç" } else { "Open Official Website" }
    $LblPrivHubBadge.Text = if ($isTR) { "Resmi Taşınabilir Sürüm (346 Ayar)" } else { "Official Portable Edition (346 Settings)" }
    $LblPrivHubTitle.Text = if ($isTR) { "Windows Gizlilik ve Telemetri Yönetimi" } else { "Windows Privacy & Telemetry Manager" }
    $BtnEcoGpu.Content = if ($isTR) { "GPU Kurtarma (DDU)" } else { "GPU Recovery (DDU)" }

    # --- AYARLAR & TERCİHLER (TAM TR / EN) ---
    $LblEssential.Text = if ($isTR) { "Bakım & İnce Ayarlar" } else { "Maintenance & Essential Tweaks" }
    $TwRestorePoint.Content = if ($isTR) { "● Önce Sistem Geri Yükleme Noktası Al" } else { "● Create System Restore Point First" }
    $TwTempFiles.Content = if ($isTR) { "● Geçici Dosyaları Temizle (>1 gün)" } else { "● Clean Temporary Files (>1 day)" }
    $TwDiskCleanup.Content = if ($isTR) { "● Disk Temizleme Aç (cleanmgr)" } else { "● Open Disk Cleanup (cleanmgr)" }
    $TwEndTaskRightClick.Content = if ($isTR) { "● Görev Çubuğu Sağ Tık 'Görevi Sonlandır'" } else { "● Taskbar Right-Click 'End Task'" }
    $TwFolderDiscovery.Content = if ($isTR) { "● Otomatik Klasör Tipi Keşfini Kapat" } else { "● Disable Auto Folder Discovery" }
    $DbExplorerHome.Content = if ($isTR) { "● Gezgin 'Bu Bilgisayar' ile Açılsın" } else { "● Open Explorer to 'This PC'" }
    $TwClassicRightClick.Content = if ($isTR) { "● Klasik Sağ Tık Menüsü (Win10)" } else { "● Classic Right-Click Menu (Win10)" }
    $TwSearchIndexing.Content = if ($isTR) { "■ Windows Arama Dizinlemeyi Kapat (WSearch)" } else { "■ Disable Windows Search Indexing (WSearch)" }

    $LblPrefs.Text = if ($isTR) { "Sistem Tercihleri" } else { "Customize Preferences" }
    $PrefDarkTheme.Content = if ($isTR) { "Windows Koyu Tema" } else { "Dark Theme for Windows" }
    $PrefFileExt.Content = if ($isTR) { "Dosya Uzantılarını Göster" } else { "Show File Extensions" }
    $PrefHiddenFiles.Content = if ($isTR) { "Gizli Dosyaları Göster" } else { "Show Hidden Files" }
    $PrefGameMode.Content = if ($isTR) { "Oyun Modu" } else { "Game Mode" }
    $PrefLockScreenDisable.Content = if ($isTR) { "Kilit Ekranını Kapat" } else { "Disable Lock Screen" }
    $PrefMouseAccel.Content = if ($isTR) { "Fare İvmesi (Kapalı önerilir)" } else { "Mouse Acceleration (OFF recommended)" }
    $PrefNumLock.Content = if ($isTR) { "Açılışta Num Lock Açık" } else { "Num Lock on Startup" }
    $PrefScrollbarsVisible.Content = if ($isTR) { "Kaydırma Çubukları Hep Görünür" } else { "Scrollbars Always Visible" }
    $PrefTaskbarCentered.Content = if ($isTR) { "Görev Çubuğu Simgeleri Ortada" } else { "Taskbar Centered Icons" }
    $PrefTaskbarSearchIcon.Content = if ($isTR) { "Görev Çubuğunda Arama Simgesi" } else { "Taskbar Search Icon" }
    $PrefTaskbarTaskView.Content = if ($isTR) { "Görev Görünümü Düğmesi" } else { "Taskbar Task View Button" }
    $PrefWindowSnapping.Content = if ($isTR) { "Pencere Yapıştırma (Snap)" } else { "Window Snapping" }
    $LblPower.Text = if ($isTR) { "Güç / Performans Planları" } else { "Power / Performance Plans" }
    $BtnUltimateEnable.Content = if ($isTR) { "Nihai Performans Planını Aç" } else { "Enable Ultimate Performance" }
    $BtnUltimateDisable.Content = if ($isTR) { "Dengeli Plana Geri Dön" } else { "Restore Balanced Plan" }

    # --- YAPILANDIRMA, ONARIM & KLASİK PANELLER (TAM TR / EN) ---
    $LblBenchTitle.Text = if ($isTR) { "PC Performans Testi & Puanı" } else { "PC Performance Benchmark & Score" }
    $BtnRunBenchmark.Content = if ($isTR) { "⚡ Testi Başlat" } else { "⚡ Run Benchmark" }
    if ($TxtBenchScore.Text -eq "— / 1000") {
        $TxtBenchDetail.Text = if ($isTR) { "CPU, RAM ve Disk hızını test ederek bilgisayarınıza genel performans puanı verir (3-5 sn)." } else { "Tests CPU, RAM, and Disk throughput to give your PC an overall performance score (3-5 s)." }
    }
    $LblSpeedTitle.Text = if ($isTR) { "İnternet Hız Testi (Speedtest)" } else { "Internet Speed Test (Speedtest)" }
    $TxtSpeedSub.Text = if ($isTR) { "Cloudflare sunucusu üzerinden anlık indirme hızı ve gecikme ölçümü yapar." } else { "Measures live download speed and latency using Cloudflare servers." }
    $BtnRunSpeedTest.Content = if ($isTR) { "⚡ Hızlı Test Yap" } else { "⚡ Run Quick Test" }
    $BtnOpenSpeedTestNet.Content = if ($isTR) { "🌐 Speedtest.net Aç" } else { "🌐 Open Speedtest.net" }
    $LblDnsTitle.Text = if ($isTR) { "Tek Tık DNS Değiştirici" } else { "One-Click DNS Switcher" }
    $BtnDnsDefault.Content = if ($isTR) { "Uygula" } else { "Apply" }
    $BtnDnsAdGuard.Content = if ($isTR) { "Uygula" } else { "Apply" }
    $LblFeatures.Text = if ($isTR) { "Windows Özellikleri" } else { "Windows Features" }
    $FeatDotNet3.Content = if ($isTR) { ".NET Framework (2, 3, 4) Etkinleştir" } else { "Enable .NET Framework (2, 3, 4)" }
    $FeatHyperV.Content = if ($isTR) { "Hyper-V Sanallaştırmayı Etkinleştir" } else { "Enable Hyper-V" }
    $FeatSandbox.Content = if ($isTR) { "Windows Korumalı Alan (Sandbox) Etkinleştir" } else { "Enable Windows Sandbox" }
    $FeatWsl.Content = if ($isTR) { "Linux İçin Windows Alt Sistemi (WSL) Etkinleştir" } else { "Enable WSL (Linux Subsystem)" }
    $BtnInstallFeatures.Content = if ($isTR) { "Seçili Özellikleri Kur" } else { "Install Selected Features" }
    $LblFixes.Text = if ($isTR) { "Sistem Onarımları" } else { "System Fixes" }
    $BtnFixNetwork.Content = if ($isTR) { "Ağ Sıfırlama (DNS ve Winsock)" } else { "Network Reset (DNS & Winsock)" }
    $BtnFixSfcDism.Content = if ($isTR) { "Sistem Dosya Onarımı (DISM + SFC)" } else { "System Repair Scan (DISM + SFC)" }
    $BtnFixReTrim.Content = if ($isTR) { "NVMe / SSD Optimizasyonu (ReTrim C:)" } else { "NVMe / SSD ReTrim (C:)" }
    $BtnFixWinget.Content = if ($isTR) { "WinGet Kaynaklarını Güncelle" } else { "Update WinGet Sources" }

    $LblPanels.Text = if ($isTR) { "Klasik Windows Panelleri" } else { "Classic Windows Panels" }
    $PanCompMgmt.Content = if ($isTR) { "Bilgisayar Yönetimi" } else { "Computer Management" }
    $PanControl.Content = if ($isTR) { "Denetim Masası" } else { "Control Panel" }
    $PanMouse.Content = if ($isTR) { "Fare Özellikleri" } else { "Mouse Properties" }
    $PanNet.Content = if ($isTR) { "Ağ Bağlantıları" } else { "Network Connections" }
    $PanPower.Content = if ($isTR) { "Güç Seçenekleri" } else { "Power Options" }
    $PanPrinter.Content = if ($isTR) { "Yazıcılar ve Tarayıcılar" } else { "Printers & Scanners" }
    $PanPrograms.Content = if ($isTR) { "Programlar ve Özellikler" } else { "Programs and Features" }
    $PanRegion.Content = if ($isTR) { "Bölge ve Dil" } else { "Region" }
    $PanSound.Content = if ($isTR) { "Ses Ayarları" } else { "Sound Settings" }
    $PanSysProp.Content = if ($isTR) { "Sistem Özellikleri" } else { "System Properties" }
    $PanTime.Content = if ($isTR) { "Tarih ve Saat" } else { "Time and Date" }
    $PanFirewall.Content = if ($isTR) { "Windows Defender Güvenlik Duvarı" } else { "Windows Defender Firewall" }
    $PanRestore.Content = if ($isTR) { "Sistem Geri Yükleme" } else { "System Restore" }

    # --- GÜNCELLEME & YEDEK (TAM TR / EN) ---
    $LblUpdTitle.Text = if ($isTR) { "Windows Güncelleme Profilleri" } else { "Windows Update Profiles" }
    $LblUpdRecTitle.Text = if ($isTR) { "Önerilen" } else { "Recommended" }
    $LblUpdRecDesc.Text = if ($isTR) { "365 gün özellik / 4 gün kalite erteleme, sürücüler hariç" } else { "Defers feature updates 365d / quality 4d, excludes drivers" }
    $BtnUpdRecommended.Content = if ($isTR) { "Önerileni Uygula" } else { "Apply Recommended" }
    $LblUpdDefTitle.Text = if ($isTR) { "Windows Varsayılanı" } else { "Windows Default" }
    $LblUpdDefDesc.Text = if ($isTR) { "Politikaları kaldırır, varsayılan ayarlara döner" } else { "Removes policies and restores Windows defaults" }
    $BtnUpdDefault.Content = if ($isTR) { "Varsayılana Dön" } else { "Restore Defaults" }
    $LblUpdDisTitle.Text = if ($isTR) { "Güncellemeleri Kapat" } else { "Disable Updates" }
    $LblUpdDisDesc.Text = if ($isTR) { "Güvenlik güncellemeleri kurulmaz (İleri seviye)" } else { "Security updates will not install (Advanced)" }
    $BtnUpdDisable.Content = if ($isTR) { "Güncellemeleri Kapat" } else { "Disable Updates" }
    $LblBackupDir.Text = if ($isTR) { "Hızlı Profil Yedekleme" } else { "Quick Profile Backup" }
    $BtnBrowseBackup.Content = if ($isTR) { "Klasör Seç" } else { "Browse Folder" }
    $ChkBkWinget.Content = if ($isTR) { "WinGet Paket Listesi (.json)" } else { "WinGet Package Export (.json)" }
    $BtnRunBackup.Content = if ($isTR) { "Seçilenleri Yedekle" } else { "Backup Selected" }

    $FreeBadgeText.Text = if ($isTR) { "100% Ücretsiz" } else { "100% Free" }
    $BtnOemKey.Content = if ($isTR) { "🔑 Anahtar" } else { "🔑 Key" }
    $BtnGameModeHags.Content = if ($isTR) { "🎮 HAGS/Oyun" } else { "🎮 HAGS/Game" }
    $BtnSaveFavs.Content = if ($isTR) { "⭐ Kaydet" } else { "⭐ Save" }
    $BtnLoadFavs.Content = if ($isTR) { "⭐ Seç" } else { "⭐ Load" }
    $BtnCancelInstall.Content = if ($isTR) { "İptal Et" } else { "Cancel" }
    $BtnAppxCleaner.Content = if ($isTR) { "🧹 AppX Temizle" } else { "🧹 AppX Cleaner" }
    $BtnFixIpRenew.Content = if ($isTR) { "Hızlı IP Yenile (release/renew)" } else { "Quick IP Renew (release/renew)" }
    $BtnBackupDrivers.Content = if ($isTR) { "💾 Sürücüleri Yedekle (DISM)" } else { "💾 Backup Drivers (DISM)" }
    $BtnRestoreDrivers.Content = if ($isTR) { "📥 Sürücüleri Geri Yükle" } else { "📥 Restore Drivers" }

    $LblProfilesBar.Text = if ($isTR) { "Araçlar:" } else { "Tools:" }
    $LblServicesTitle.Text = if ($isTR) { "Gereksiz Windows Servisleri (Kapat)" } else { "Unnecessary Windows Services (Disable)" }
    $BtnCheckDns.Content = if ($isTR) { "DNS'i Kontrol Et" } else { "Check DNS" }
    $BtnTestDns.Content = if ($isTR) { "DNS Hız Testi (Ping)" } else { "DNS Ping Test" }
    $DnsDefTitle.Text = if ($isTR) { "Otomatik (DHCP)" } else { "Default (DHCP)" }
    $DnsDefSub.Text = if ($isTR) { "ISS varsayılan DNS" } else { "ISP default DNS" }
    $DnsCfSub.Text = if ($isTR) { "1.1.1.1 • En Hızlı" } else { "1.1.1.1 • Fastest" }
    $DnsGgSub.Text = if ($isTR) { "8.8.8.8 • Kararlı" } else { "8.8.8.8 • Reliable" }
    $DnsQ9Sub.Text = if ($isTR) { "9.9.9.9 • Zararlı Engel" } else { "9.9.9.9 • Threat Block" }
    $DnsAgSub.Text = if ($isTR) { "94.140.14.14 • Reklamsız" } else { "94.140.14.14 • Ad-Block" }
    $BtnFixWinSxS.Content = if ($isTR) { "WinSxS Temizliği (SSD Yer Aç)" } else { "WinSxS Cleanup (Free SSD Space)" }
    $BtnToolMdSched.Content = if ($isTR) { "RAM Bellek Tanılama (mdsched)" } else { "RAM Memory Diagnostic (mdsched)" }
    $BtnToolMrt.Content = if ($isTR) { "Zararlı Yazılım Tarama (mrt)" } else { "Malware Removal Tool (mrt)" }
    $BtnToolPerfMon.Content = if ($isTR) { "60sn Sistem Raporu (perfmon)" } else { "60s System Health Report (perfmon)" }
    $LblTweakHint.Text = if ($isTR) { "● Önerilen (Güvenli)   ▲ Orta Riskli / Dikkat (Kullanımına bağlı)   ■ Riskli (İleri kullanıcı) — Her ayarın üzerine fareyle gelince açıklaması görünür." } else { "● Recommended (Safe)   ▲ Caution (Depends on use)   ■ Risky (Advanced) — Hover any option to see what it does." }
    $BtnThemeCycle.Content = Get-ThemeButtonLabel

    Apply-V5Tooltips

    # --- V10: TAM %100 TR / EN (EKSİK KALAN TÜM ALANLAR) ---
    $LegOutdated.Content = if ($isTR) { "▲ Güncel Değil" } else { "▲ Outdated" }
    $LblPrivHubDesc.Text = if ($isTR) {
        "O&O ShutUp10++ kendi içinde 346 gizlilik ayarını 'Önerilen', 'Minimal', 'Varsayılanları Geri Al' ve yapay zeka (AI/Copilot) kategorileriyle güvenle yönetir. Aşağıdaki butona bastığınızda resmi OOSU10.exe doğrudan oo-software.com üzerinden indirilir ve hemen açılır."
    } else {
        "O&O ShutUp10++ safely manages 346 privacy toggles with 'Recommended', 'Minimal', 'Undo All' and AI/Copilot categories. Clicking below downloads and launches official portable OOSU10.exe directly from oo-software.com."
    }
    $LblPrivCard1T.Text = if ($isTR) { "● Önerilen (Sadece Güvenli)" } else { "● Recommended (Safe Only)" }
    $LblPrivCard1D.Text = if ($isTR) { "ShutUp10++ içindeki Eylemler menüsünden 'Yalnızca önerilen ayarları uygula' seçeneği çoğu kullanıcı için en dengeli ayardır." } else { "Inside ShutUp10++, Actions > 'Apply only recommended settings' is the safest choice for most users." }
    $LblPrivCard2T.Text = if ($isTR) { "▲ Orta / Koşullu Ayarlar" } else { "▲ Medium / Conditional" }
    $LblPrivCard2D.Text = if ($isTR) { "Kamera, mikrofon veya bildirimleri kapatabileceğinden uygulama bazlı ihtiyacınıza göre seçin." } else { "May disable camera, microphone, or notifications — select only what matches your workflow." }
    $LblPrivCard3T.Text = if ($isTR) { "↺ Geri Alma (Yedekli)" } else { "↺ Easy Undo (Backup)" }
    $LblPrivCard3D.Text = if ($isTR) { "Değişikliklerden önce sistem geri yükleme noktası oluşturun; ShutUp10++ 'Tüm ayarları geri al' ile her şeyi sıfırlar." } else { "Create a restore point first; ShutUp10++ 'Undo all changes' resets everything cleanly." }

    # Tweaks (Excel additions) full TR/EN
    $TwPowerThrottling.Content = if ($isTR) { "● Güç Kısıtlamasını Kapat (PowerThrottling)" } else { "● Disable Power Throttling" }
    $TwUsbPciePower.Content    = if ($isTR) { "● PCIe & USB Güç Tasarrufunu Kapat" } else { "● Disable PCIe & USB Power Saving" }
    $TwPrioritySep.Content     = if ($isTR) { "● Öndeki Pencere CPU Önceliği (Oyun)" } else { "● Foreground Window CPU Priority (Gaming)" }
    $TwGameDvrOff.Content      = if ($isTR) { "● Game DVR Gizli Video Kaydını Kapat" } else { "● Disable Background Game DVR Capture" }
    $TwMenuDelay.Content       = if ($isTR) { "● Menü Gecikmesi & Yapışkan Tuş Kapat" } else { "● Zero Menu Delay & Disable Sticky Keys" }
    $TwNagleOff.Content        = if ($isTR) { "● Nagle Algoritmasını Kapat (TCPNoDelay)" } else { "● Disable Nagle Algorithm (TCPNoDelay)" }
    $TwHiberOff.Content        = if ($isTR) { "▲ Hazırda Bekletmeyi Kapat (15-20GB yer açar)" } else { "▲ Disable Hibernation (Frees 15-20 GB)" }

    # Services full TR/EN
    $SvcDiagTrack.Content      = if ($isTR) { "● DiagTrack (Telemetri)" } else { "● DiagTrack (Telemetry)" }
    $SvcWapPush.Content        = if ($isTR) { "● dmwappushservice (WAP Push)" } else { "● dmwappushservice (WAP Push Routing)" }
    $SvcSysMain.Content        = if ($isTR) { "● SysMain (Superfetch — NVMe için)" } else { "● SysMain (Superfetch — for NVMe SSDs)" }
    $SvcWerSvc.Content         = if ($isTR) { "● WerSvc (Hata Raporlama)" } else { "● WerSvc (Windows Error Reporting)" }
    $SvcMapsBroker.Content     = if ($isTR) { "● MapsBroker (Harita Yöneticisi)" } else { "● MapsBroker (Downloaded Maps Manager)" }
    $SvcRetailDemo.Content     = if ($isTR) { "● RetailDemo (Mağaza Demosu)" } else { "● RetailDemo (Retail Demo Service)" }
    $SvcRemoteRegistry.Content = if ($isTR) { "● RemoteRegistry (Uzak Kayıt)" } else { "● RemoteRegistry (Remote Registry Access)" }
    $SvcLfsvc.Content          = if ($isTR) { "● lfsvc (Coğrafi Konum)" } else { "● lfsvc (Geolocation Tracking)" }
    $SvcSpooler.Content        = if ($isTR) { "▲ Spooler (Yazıcı kullanmıyorsan)" } else { "▲ Spooler (Print Spooler — if no printer)" }
    $SvcWbioSrvc.Content       = if ($isTR) { "▲ WbioSrvc (Biyometrik yoksa)" } else { "▲ WbioSrvc (Biometrics — if unused)" }

    Refresh-PrivacyLabels
    Refresh-AppLabels
}

# ==============================================================================
# OLAY BAĞLANTILARI
# ==============================================================================
# ==============================================================================
# V7: TEMA DEĞİŞTİRİCİ (KOYU / AÇIK / OTO) + YAKINLAŞTIRMA (A-/A+ & CTRL+WHEEL)
# ==============================================================================
$script:ThemeMode = "Turkey" # "Turkey" | "Dark" | "Light" | "Auto"
$script:ZoomLevel = 1.0

function Get-ThemeButtonLabel {
    $isTR = ($script:Lang -eq "TR")
    switch ($script:ThemeMode) {
        "Turkey" { return $(if ($isTR) { "Tema: Türkiye ☾★" } else { "Theme: Turkey ☾★" }) }
        "Dark"   { return $(if ($isTR) { "Tema: Koyu" } else { "Theme: Dark" }) }
        "Light"  { return $(if ($isTR) { "Tema: Açık" } else { "Theme: Light" }) }
        default  { return $(if ($isTR) { "Tema: Oto" } else { "Theme: Auto" }) }
    }
}

function Apply-AppTheme {
    param([string]$Mode)
    $script:ThemeMode = $Mode
    $resolved = $Mode
    if ($Mode -eq "Auto") {
        try {
            $val = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -ErrorAction Stop).AppsUseLightTheme
            $resolved = if ($val -eq 0) { "Dark" } else { "Light" }
        } catch { $resolved = "Dark" }
    }

    switch ($resolved) {
        "Turkey" {
            $window.Background         = New-Brush "#180A0D"
            $MainTabControl.Background = New-Brush "#180A0D"
            $HeaderBorder.Background   = New-Brush "#8C0A1B"
            $HeaderBorder.BorderBrush  = New-Brush "#FFFFFF"
            $TxtLog.Background         = New-Brush "#100608"
            $TxtLog.Foreground         = New-Brush "#F8FAFC"
            $LblLogTitle.Foreground    = New-Brush "#FECACA"
            $TxtAppSubtitle.Foreground = New-Brush "#FEE2E2"
        }
        "Light" {
            $window.Background         = New-Brush "#E2E8F0"
            $MainTabControl.Background = New-Brush "#E2E8F0"
            $HeaderBorder.Background   = New-Brush "#1E293B"
            $HeaderBorder.BorderBrush  = New-Brush "#C8102E"
            $TxtLog.Background         = New-Brush "#FFFFFF"
            $TxtLog.Foreground         = New-Brush "#0F172A"
            $LblLogTitle.Foreground    = New-Brush "#1E293B"
            $TxtAppSubtitle.Foreground = New-Brush "#E2E8F0"
        }
        default {
            $window.Background         = New-Brush "#111318"
            $MainTabControl.Background = New-Brush "#111318"
            $HeaderBorder.Background   = New-Brush "#0C0F14"
            $HeaderBorder.BorderBrush  = New-Brush "#C8102E"
            $TxtLog.Background         = New-Brush "#0A0C10"
            $TxtLog.Foreground         = New-Brush "#F1F5F9"
            $LblLogTitle.Foreground    = New-Brush "#CBD5E1"
            $TxtAppSubtitle.Foreground = New-Brush "#94A3B8"
        }
    }
    $BtnThemeCycle.Content = Get-ThemeButtonLabel
    Write-Log ($(if ($script:Lang -eq "TR") { "Tema değiştirildi: $($BtnThemeCycle.Content)" } else { "Theme changed: $($BtnThemeCycle.Content)" })) "INFO"
}

function Set-UiZoom {
    param([double]$NewScale)
    if ($NewScale -lt 0.75) { $NewScale = 0.75 }
    if ($NewScale -gt 1.50) { $NewScale = 1.50 }
    $script:ZoomLevel = [math]::Round($NewScale, 2)
    $UiScale.ScaleX = $script:ZoomLevel
    $UiScale.ScaleY = $script:ZoomLevel
    $BtnZoomReset.Content = "$([int]([math]::Round($script:ZoomLevel * 100)))%"
}

$BtnThemeCycle.Add_Click({
    $next = switch ($script:ThemeMode) {
        "Turkey" { "Dark" }
        "Dark"   { "Light" }
        "Light"  { "Auto" }
        default  { "Turkey" }
    }
    Apply-AppTheme $next
})

$BtnZoomOut.Add_Click({ Set-UiZoom ($script:ZoomLevel - 0.10) })
$BtnZoomIn.Add_Click({ Set-UiZoom ($script:ZoomLevel + 0.10) })
$BtnZoomReset.Add_Click({ Set-UiZoom 1.0 })

$window.Add_PreviewMouseWheel({
    param($sender, $e)
    if ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control) {
        if ($e.Delta -gt 0) { Set-UiZoom ($script:ZoomLevel + 0.05) }
        elseif ($e.Delta -lt 0) { Set-UiZoom ($script:ZoomLevel - 0.05) }
        $e.Handled = $true
    }
})


function Start-OfficialShutUp10 {
    $isTR = ($script:Lang -eq "TR")
    $candidates = @(
        "$env:TEMP\OOSU10.exe",
        "$env:LOCALAPPDATA\Microsoft\WinGet\Packages",
        "$env:USERPROFILE\Downloads",
        "$env:ProgramFiles",
        "${env:ProgramFiles(x86)}"
    )
    $exe = $null
    if (Test-Path "$env:TEMP\OOSU10.exe") { $exe = Get-Item "$env:TEMP\OOSU10.exe" }
    if (-not $exe) {
        $exe = Get-ChildItem $candidates[1..4] -Filter "OOSU10.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    }
    if ($exe) {
        Start-Process $exe.FullName -Verb RunAs
        Write-Log ($(if ($isTR) { "O&O ShutUp10++ açılıyor: $($exe.FullName)" } else { "Launching O&O ShutUp10++: $($exe.FullName)" })) "OK"
        return
    }
    $msg = if ($isTR) {
        "O&O ShutUp10++ (OOSU10.exe) resmi sitesinden (oo-software.com) geçici klasöre indirilip doğrudan açılsın mı?"
    } else {
        "Download official portable O&O ShutUp10++ (OOSU10.exe) from oo-software.com and launch now?"
    }
    if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil — O&O ShutUp10++", "YesNo", "Question") -eq "Yes") {
        Write-Log ($(if ($isTR) { "O&O ShutUp10++ indiriliyor, lütfen bekleyin..." } else { "Downloading O&O ShutUp10++, please wait..." })) "INFO"
        Update-UI
        try {
            $outPath = "$env:TEMP\OOSU10.exe"
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -Uri "https://dl5.oo-software.com/files/ooshutup10/OOSU10.exe" -OutFile $outPath -UseBasicParsing -ErrorAction Stop
            Unblock-File $outPath -ErrorAction SilentlyContinue
            Start-Process $outPath -Verb RunAs
            Write-Log ($(if ($isTR) { "O&O ShutUp10++ indirildi ve açıldı." } else { "O&O ShutUp10++ downloaded & launched." })) "OK"
        } catch {
            Write-Log ($(if ($isTR) { "İndirme hatası: $($_.Exception.Message). Resmi site açılıyor..." } else { "Download failed: $($_.Exception.Message). Opening official site..." })) "WARN"
            Start-Process "https://www.oo-software.com/en/shutup10"
        }
    }
}

# ==============================================================================
# V8: SOL DİKEY NAVİGASYON KONTROLÜ
# ==============================================================================
function Select-NavPage {
    param([int]$Index)
    $MainTabControl.SelectedIndex = $Index
    $navBtns = @($NavSystem, $NavPrivacy, $NavInstall, $NavTweaks, $NavConfig, $NavUpdates)
    for ($i = 0; $i -lt $navBtns.Count; $i++) {
        $b = $navBtns[$i]
        if ($i -eq $Index) {
            $b.Background = New-Brush "#C8102E"
            $b.Foreground = New-Brush "#FFFFFF"
            $b.BorderBrush = New-Brush "#FFFFFF"
            $b.BorderThickness = New-Object System.Windows.Thickness(3,0,0,0)
        } else {
            $b.Background = New-Brush "#141821"
            $b.Foreground = New-Brush "#CBD5E1"
            $b.BorderBrush = New-Brush "#242936"
            $b.BorderThickness = New-Object System.Windows.Thickness(1)
        }
    }
}
$NavSystem.Add_Click({  Select-NavPage 0 })
$NavPrivacy.Add_Click({ Select-NavPage 1 })
$NavInstall.Add_Click({ Select-NavPage 2 })
$NavTweaks.Add_Click({  Select-NavPage 3 })
$NavConfig.Add_Click({  Select-NavPage 4 })
$NavUpdates.Add_Click({ Select-NavPage 5 })

$BtnLangTR.Add_Click({ Set-Language "TR"; Invoke-LoadSystemSummary })
$BtnLangEN.Add_Click({ Set-Language "EN"; Invoke-LoadSystemSummary })
$BtnRefreshSys.Add_Click({ Invoke-LoadSystemSummary })

$BtnDrvAmd.Add_Click({    Start-Process "https://www.amd.com/en/support/download/drivers.html"; Write-Log "Opened AMD Drivers page." "INFO" })
$BtnDrvNvidia.Add_Click({ Start-Process "https://www.nvidia.com/en-us/drivers/"; Write-Log "Opened NVIDIA Drivers page." "INFO" })
$BtnDrvIntel.Add_Click({  Start-Process "https://www.intel.com/content/www/us/en/download-center/home.html"; Write-Log "Opened Intel Drivers page." "INFO" })
$BtnOpenShutUpSite.Add_Click({ Start-Process "https://www.oo-software.com/en/shutup10"; Write-Log "Opened oo-software.com/en/shutup10" "INFO" })
$BtnFixStore.Add_Click({
    if (Need-Admin "MS Store") {
        Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'Microsoft Store onariliyor / kuruluyor (wsreset -i)...' -ForegroundColor Cyan; wsreset -i`""
        Write-Log "Launched Microsoft Store install/repair (wsreset -i)." "INFO"
    }
})

$BtnOpenTaskMgr.Add_Click({ Start-Process taskmgr.exe })
$BtnOpenHWiNFO.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $origText = $BtnOpenHWiNFO.Content
    $BtnOpenHWiNFO.Content = if ($isTR) { "Lütfen bekleyin, HWiNFO açılıyor..." } else { "Please wait, opening HWiNFO..." }
    $BtnOpenHWiNFO.IsEnabled = $false
    Update-UI
    try {
        $exe = Get-ChildItem "$env:ProgramFiles","$env:ProgramFiles(x86)","$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Filter "HWiNFO64.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($exe) {
            Write-Log ($(if ($isTR) { "HWiNFO64 bulundu, sensör ekranı açılıyor..." } else { "HWiNFO64 found, launching sensors..." })) "OK"
            Start-Process $exe.FullName -Verb RunAs
        } else {
            $msg = if ($isTR) {
                "Fan hızı (RPM) ve işlemci sıcaklıklarını güvenilir şekilde görebilmek için ücretsiz ve resmi araç olan HWiNFO64 kullanılacaktır.`r`n`r`nBilgisayarınızda kurulu olmadığı için WinGet üzerinden kurulup açılacak. Devam edilsin mi?"
            } else {
                "To safely display Fan RPM and CPU temperatures, the free official tool HWiNFO64 will be used.`r`n`r`nIt is not installed yet — install via WinGet and launch now?"
            }
            $ans = [System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20 — HWiNFO64", "YesNo", "Information")
            if ($ans -eq "Yes") {
                Write-Log ($(if ($isTR) { "Lütfen bekleyin, HWiNFO64 kuruluyor..." } else { "Please wait, installing HWiNFO64..." })) "INFO"
                Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil: HWiNFO64 resmi kaynaktan kuruluyor, lutfen bekleyin...' -ForegroundColor Cyan; winget install -e --id REALiX.HWiNFO --accept-package-agreements --accept-source-agreements`""
            } else {
                Write-Log ($(if ($isTR) { "HWiNFO64 kurulumu iptal edildi." } else { "HWiNFO64 install cancelled." })) "WARN"
            }
        }
    } finally {
        $BtnOpenHWiNFO.Content = $origText
        $BtnOpenHWiNFO.IsEnabled = $true
    }
})
$BtnRunShutUp10.Add_Click({ Start-OfficialShutUp10 })

$BtnScanInstalled.Add_Click({ $script:RecentlyUpdatedIds.Clear(); Invoke-ScanInstalled })

function Filter-AppsByStatus {
    param([string]$Mode)
    $script:CurrentAppStatusFilter = $Mode
    $cnt = 0
    foreach ($c in $script:AppCards) {
        $anyVisible = $false
        foreach ($e in $c.Entries) {
            $match = switch ($Mode) {
                "Installed"    { [bool]$e.Installed }
                "Outdated"     { [bool]$e.Outdated }
                "NotInstalled" { -not [bool]$e.Installed }
                default        { $true }
            }
            $e.Box.Visibility = if ($match) { "Visible" } else { "Collapsed" }; if ($e.Tile) { $e.Tile.Visibility = $e.Box.Visibility }
            if ($match) { $anyVisible = $true; $cnt++ }
        }
        $c.Card.Visibility = if ($anyVisible) { "Visible" } else { "Collapsed" }
    }
    $isTR = ($script:Lang -eq "TR")
    $TxtScanStatus.Text = switch ($Mode) {
        "Installed"    { if ($isTR) { "Filtre: Sadece Yüklü ($cnt)" } else { "Filter: Installed Only ($cnt)" } }
        "Outdated"     { if ($isTR) { "Filtre: Güncel Değil ($cnt)" } else { "Filter: Outdated Only ($cnt)" } }
        "NotInstalled" { if ($isTR) { "Filtre: Yüklü Değil ($cnt)" } else { "Filter: Not Installed ($cnt)" } }
        default        { if ($isTR) { "Tüm uygulamalar ($cnt)" } else { "All apps ($cnt)" } }
    }
    Write-Log $TxtScanStatus.Text "INFO"
}
$LegInstalled.Add_Click({    Filter-AppsByStatus "Installed" })
$LegOutdated.Add_Click({     Filter-AppsByStatus "Outdated" })
$LegNotInstalled.Add_Click({ Filter-AppsByStatus "NotInstalled" })


function Reset-EcoButtons {
    foreach ($b in @($BtnEcoAll, $BtnEcoGaming, $BtnEcoGitHub)) {
        $b.Background = New-Brush "#1E222B"
        $b.BorderBrush = New-Brush "#3F4654"
    }
}

function Select-Ecosystem {
    param([string]$EcoName, $ActiveBtn)
    $script:CurrentAppStatusFilter = "All"
$script:RecentlyUpdatedIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    Reset-EcoButtons
    if ($ActiveBtn) {
        $ActiveBtn.Background = New-Brush "#C8102E"
        $ActiveBtn.BorderBrush = New-Brush "#FFFFFF"
    }
    $cntNew = 0
    $cntInst = 0
    foreach ($c in $script:AppCards) {
        $anyVisible = $false
        foreach ($e in $c.Entries) {
            $match = if ($EcoName -eq "All") { $true }
                     elseif ($EcoName -eq "GitHub") { [bool]$e.App.GH }
                     else { $e.App.Eco -eq $EcoName }
            $e.Box.Visibility = if ($match) { "Visible" } else { "Collapsed" }; if ($e.Tile) { $e.Tile.Visibility = $e.Box.Visibility }
            if ($match) { $anyVisible = $true }
            if ($EcoName -ne "All") {
                if ($match) {
                    if ($e.Installed) { $e.Box.IsChecked = $false; $cntInst++ }
                    else { $e.Box.IsChecked = $true; $cntNew++ }
                } else {
                    $e.Box.IsChecked = $false
                }
            }
        }
        $c.Card.Visibility = if ($anyVisible) { "Visible" } else { "Collapsed" }
    }
    Update-SelectedCount
    $isTR = ($script:Lang -eq "TR")
    if ($EcoName -eq "All") {
        $TxtScanStatus.Text = if ($isTR) { "Tüm uygulamalar gösteriliyor ($($script:AppCheckBoxes.Count))" } else { "Showing all apps ($($script:AppCheckBoxes.Count))" }
    } else {
        $TxtScanStatus.Text = if ($isTR) { "${EcoName}: $cntNew seçildi, $cntInst zaten yüklü" } else { "${EcoName}: $cntNew selected, $cntInst installed" }
        Write-Log ($(if ($isTR) { "$EcoName filtresi açıldı: $cntNew yeni seçildi ($cntInst zaten yüklü)." } else { "$EcoName filter active: $cntNew selected ($cntInst installed)." })) "OK"
    }
}

$BtnEcoAll.Add_Click({       Select-Ecosystem "All" $BtnEcoAll })
$BtnEcoGaming.Add_Click({    Select-Ecosystem "Gaming" $BtnEcoGaming })
$BtnEcoGitHub.Add_Click({    Select-Ecosystem "GitHub" $BtnEcoGitHub })
$BtnEcoGpu.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $msg = if ($isTR) {
        "Ekran kartı sürücü sorunları için Display Driver Uninstaller (DDU):`r`n`r`n[EVET] -> WinGet ile bilgisayara hemen kur`r`n[HAYIR] -> Resmi indirme sitesini (wagnardsoft.com) aç`r`n[İPTAL] -> Vazgeç"
    } else {
        "Display Driver Uninstaller (DDU) for GPU issues:`r`n`r`n[YES] -> Install now via WinGet`r`n[NO] -> Open official website (wagnardsoft.com)`r`n[CANCEL] -> Abort"
    }
    $res = [System.Windows.MessageBox]::Show($msg, "ASTR WinUtil — GPU Kurtarma (DDU)", "YesNoCancel", "Question")
    if ($res -eq "Yes") {
        Write-Log ($(if ($isTR) { "DDU kuruluyor (WinGet)..." } else { "Installing DDU via WinGet..." })) "INFO"
        Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil: DDU kuruluyor...' -ForegroundColor Cyan; winget install -e --id Wagnardsoft.DisplayDriverUninstaller --accept-package-agreements --accept-source-agreements`""
    } elseif ($res -eq "No") {
        Start-Process "https://www.wagnardsoft.com/display-driver-uninstaller-ddu"
        Write-Log "Opened official DDU website." "INFO"
    }
})

$BtnSelectAllApps.Add_Click({ foreach ($e in $script:AppCheckBoxes) { if ($e.Box.Visibility -eq "Visible") { $e.Box.IsChecked = $true } }; Update-SelectedCount })
$BtnClearApps.Add_Click({ foreach ($e in $script:AppCheckBoxes) { $e.Box.IsChecked = $false }; Update-SelectedCount })
$BtnClearLog.Add_Click({ $TxtLog.Clear() })
$BtnRestartExplorer2.Add_Click({ Restart-ExplorerNow })

$script:FailedInstallIds = @()
$BtnInstallApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $sel = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked })
    if ($sel.Count -eq 0) { Write-Log ($(if($isTR){"En az bir uygulama seçin."}else{"Select at least one app."})) "WARN"; return }

    $script:CancelInstall = $false
    $script:BusyOperation = $true
    $script:FailedInstallIds = @()
    $installedThisRun = @()
    $swRun = [System.Diagnostics.Stopwatch]::StartNew()

    $InstallProgressBorder.Visibility = "Visible"
    $InstallProgressBorder.BorderBrush = New-Brush "#C8102E"
    $BarInstallProgress.Foreground = New-Brush "#C8102E"
    $BarInstallProgress.Value = 0
    $BtnCancelInstall.Visibility = "Visible"
    $BtnRetryFailed.Visibility   = "Collapsed"
    $BtnCloseProgress.Visibility = "Collapsed"
    $BtnInstallApps.IsEnabled = $false
    $total = $sel.Count
    $idx = 0; $okCnt = 0

    try {
        foreach ($entry in $sel) {
            if ($script:CancelInstall) { break }
            $idx++
            $app = $entry.App
            $wasInst = [bool]$entry.Installed
            $pct = [math]::Round((($idx - 1) / $total) * 100, 0)
            $elSec = [int]$swRun.Elapsed.TotalSeconds
            $TxtInstallProgress.Text = if ($isTR) { "Kuruluyor / Güncelleniyor ($idx/$total • ${elSec}sn): $($app.Name)..." } else { "Installing / Upgrading ($idx/$total • ${elSec}s): $($app.Name)..." }
            $TxtInstallPct.Text = "$pct%"
            $BarInstallProgress.Value = $pct
            Update-UI

            Write-Log "$($app.Name) [$($app.Id)]..."
            $wgVerb = if ($entry.Installed) { "upgrade" } else { "install" }
            $a = @($wgVerb,"-e","--id",$app.Id,"--silent","--accept-package-agreements","--accept-source-agreements")
            if ($app.Source) { $a += @("--source",$app.Source) }
            $wgOut = (& winget @a 2>&1 | Out-String)
            if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189 -or $wgOut -match "No applicable update found|No available upgrade found|Successfully installed|Successfully updated") {
                $okCnt++
                $entry.Installed = $true
                $entry.Outdated  = $false
                [void]$script:RecentlyUpdatedIds.Add($app.Id)
                $entry.Box.IsChecked = $false
                if (-not $wasInst) { $installedThisRun += $app }
                Write-Log "$($app.Name) -> OK ($wgVerb)" "OK"
            } else {
                $script:FailedInstallIds += $app.Id
                Write-Log "$($app.Name) -> Code $LASTEXITCODE ($wgVerb)" "WARN"
            }

            $pctDone = [math]::Round(($idx / $total) * 100, 0)
            $BarInstallProgress.Value = $pctDone
            $TxtInstallPct.Text = "$pctDone%"
            Update-UI
        }
        $swRun.Stop()
        $totSec = [int]$swRun.Elapsed.TotalSeconds
        $BtnCancelInstall.Visibility = "Collapsed"
        $BtnCloseProgress.Visibility = "Visible"

        if ($script:CancelInstall) {
            $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
            $BarInstallProgress.Foreground = New-Brush "#F59E0B"
            $TxtInstallProgress.Text = if ($isTR) { "✕ İptal edildi ($okCnt/$total tamamlandı • ${totSec}sn)" } else { "✕ Canceled ($okCnt/$total done • ${totSec}s)" }
            if ($installedThisRun.Count -gt 0) {
                $rbMsg = if ($isTR) { "İptal edildi. Bu turda yeni kurulan $($installedThisRun.Count) uygulama geri alınsın (kaldırılsın) mı?" } else { "Canceled. Roll back (uninstall) $($installedThisRun.Count) app(s) installed in this batch?" }
                if ([System.Windows.MessageBox]::Show($rbMsg, "ASTR WinUtil v20", "YesNo", "Question") -eq "Yes") {
                    foreach ($ra in $installedThisRun) {
                        & winget uninstall -e --id $ra.Id --silent --accept-source-agreements 2>&1 | Out-Null
                        Write-Log "Rollback uninstalled: $($ra.Name)" "INFO"
                    }
                }
            }
        } elseif ($script:FailedInstallIds.Count -gt 0) {
            $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
            $BarInstallProgress.Foreground = New-Brush "#F59E0B"
            $BtnRetryFailed.Visibility = "Visible"
            $TxtInstallProgress.Text = if ($isTR) { "⚠ Tamamlandı: $okCnt kuruldu, $($script:FailedInstallIds.Count) başarısız (${totSec}sn)" } else { "⚠ Done: $okCnt succeeded, $($script:FailedInstallIds.Count) failed (${totSec}s)" }
            $TxtInstallPct.Text = "100%"; $BarInstallProgress.Value = 100
        } else {
            $InstallProgressBorder.BorderBrush = New-Brush "#22C55E"
            $BarInstallProgress.Foreground = New-Brush "#22C55E"
            $TxtInstallProgress.Text = if ($isTR) { "✓ Kuruldu / Tamamlandı: $okCnt / $total uygulama (${totSec}sn)" } else { "✓ Installed / Completed: $okCnt / $total apps (${totSec}s)" }
            $TxtInstallPct.Text = "100%"; $BarInstallProgress.Value = 100
        }
        Invoke-ScanInstalled
    } finally {
        $script:BusyOperation = $false
        $BtnInstallApps.IsEnabled = $true
    }
})
$BtnUpgradeAllApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($isTR) { "Tüm uygulamalar güncelleniyor (winget upgrade --all)..." } else { "Upgrading all apps (winget upgrade --all)..." })) "INFO"
    $p = Start-Process powershell.exe -ArgumentList "-Command `"winget upgrade --all --accept-package-agreements --accept-source-agreements`"" -Wait -PassThru
    Invoke-ScanInstalled
    Write-Log ($(if ($isTR) { "Toplu güncelleme tamamlandı ve liste yenilendi." } else { "Bulk upgrade finished and app list rescanned." })) "OK"
})

$BtnSaveProfile.Add_Click({
    $dlg = New-Object System.Windows.Forms.SaveFileDialog; $dlg.Filter = "JSON (*.json)|*.json"; $dlg.FileName = "ASTR WinUtil_profil.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        @{ Tool="ASTR WinUtil v20"; Author="Ahmet Seval"; Apps=@($script:AppCheckBoxes|Where-Object{$_.Box.IsChecked}|ForEach-Object{$_.App.Id}); Privacy=@($script:PrivEntries|Where-Object{$_.Box.IsChecked}|ForEach-Object{$_.Item.Name}) } | ConvertTo-Json -Depth 4 | Set-Content $dlg.FileName -Encoding UTF8
        Write-Log "Profile saved: $($dlg.FileName)" "OK"
    }
})
$BtnLoadProfile.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog; $dlg.Filter = "JSON (*.json)|*.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $d = Get-Content $dlg.FileName -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($d.Apps) { foreach ($e in $script:AppCheckBoxes) { $e.Box.IsChecked = ($d.Apps -contains $e.App.Id) }; Update-SelectedCount }
        Write-Log "Profile loaded." "OK"
    }
})
$BtnCleanWingetCache.Add_Click({
    $cutoff = (Get-Date).AddDays(-1)
    Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer -and $_.LastWriteTime -lt $cutoff } | ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue }
    if (Test-Path "$env:TEMP\WinGet") { Remove-Item "$env:TEMP\WinGet\*" -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Log "Temp & WinGet cache cleaned." "OK"
})


# ==============================================================================
# V5: PROFİLLER, EXCEL SERVİSLERİ, DNS DURUM, DESTEK & TAM TOOLTIP SÖZLÜĞÜ
# ==============================================================================
$script:V5Tooltips = @{
    "TwRestorePoint"    = @{ TR="Değişikliklerden önce Windows Geri Yükleme Noktası oluşturur (Güvenli)."; EN="Creates a System Restore Point before changes (Safe)." }
    "TwTempFiles"       = @{ TR="1 günden eski geçici dosyaları temizleyerek SSD'de yer açar."; EN="Removes temp files older than 1 day to free SSD space." }
    "TwDiskCleanup"     = @{ TR="Windows yerleşik Disk Temizleme aracını açar."; EN="Opens built-in Windows Disk Cleanup." }
    "TwEndTaskRightClick" = @{ TR="Görev çubuğunda uygulamaya sağ tıklayıp 'Görevi Sonlandır' ekler."; EN="Adds 'End Task' to taskbar right-click menu." }
    "TwFolderDiscovery" = @{ TR="Klasörlerin otomatik görünüm değiştirmesini engeller, Gezgini hızlandırır."; EN="Stops auto folder type switching to speed up Explorer." }
    "DbExplorerHome"    = @{ TR="Dosya Gezgini Giriş yerine doğrudan Bu Bilgisayar ile açılır."; EN="Opens File Explorer directly to This PC." }
    "TwClassicRightClick" = @{ TR="Windows 11'de klasik Windows 10 tam sağ tık menüsünü açar."; EN="Restores full classic Windows 10 context menu." }
    "TwPowerThrottling" = @{ TR="Windows'un işlemci çekirdek hızını arka planda kısmasını engeller."; EN="Disables Windows CPU power throttling." }
    "TwUsbPciePower"    = @{ TR="Ekran kartı (PCIe) ve USB ekipmanların güç kesinti/uyku sorunlarını önler."; EN="Prevents PCIe & USB power-saving sleep hiccups." }
    "TwPrioritySep"     = @{ TR="Aktif oyun/uygulama penceresine daha yüksek CPU zamanlama önceliği verir (38)."; EN="Gives foreground game/window higher CPU scheduling priority." }
    "TwGameDvrOff"      = @{ TR="Arka planda gizli oyun video kaydı/tamponlamayı kapatır (FPS/gecikme iyileşir)."; EN="Disables hidden background Game DVR capture." }
    "TwMenuDelay"       = @{ TR="Menü açılış beklemesini (0ms) ve 5x Shift Yapışkan Tuş uyarısını kaldırır."; EN="Sets menu show delay to 0 and turns off Sticky Keys popup." }
    "TwNagleOff"        = @{ TR="Çevrimiçi oyunlarda TCP paket biriktirme gecikmesini (Nagle) azaltır."; EN="Disables Nagle algorithm (TCPNoDelay) for lower ping." }
    "TwHiberOff"        = @{ TR="Hazırda bekletmeyi kapatıp hiberfil.sys dosyasını siler (~15-20 GB yer açar)."; EN="Disables hibernation & removes hiberfil.sys (~15-20 GB freed)." }
    "TwSearchIndexing"  = @{ TR="NVMe SSD'lerde gereksiz sürekli disk indekslemeyi durdurur (WSearch)."; EN="Stops constant background search indexing on NVMe SSDs." }
    "SvcDiagTrack"      = @{ TR="Bağlı Kullanıcı Deneyimleri ve Telemetri veri toplama servisini kapatır."; EN="Disables Connected User Experiences & Telemetry." }
    "SvcWapPush"        = @{ TR="Telemetriyle bağlantılı WAP Push yönlendirme servisini kapatır."; EN="Disables WAP Push telemetry routing service." }
    "SvcSysMain"        = @{ TR="Hızlı NVMe SSD'lerde gereksiz RAM/disk önyükleme servisini (Superfetch) kapatır."; EN="Disables Superfetch/SysMain (recommended on fast NVMe SSDs)." }
    "SvcWerSvc"         = @{ TR="Çökmelerde Microsoft'a hata raporu gönderen servisi kapatır."; EN="Disables Windows Error Reporting service." }
    "SvcMapsBroker"     = @{ TR="Masaüstü PC'de kullanılmayan çevrimdışı harita servisini kapatır."; EN="Disables unused offline Maps Manager." }
    "SvcRetailDemo"     = @{ TR="Mağaza teşhir cihazları için olan demo servisini kapatır."; EN="Disables store Retail Demo service." }
    "SvcRemoteRegistry" = @{ TR="Ağ üzerinden kayıt defterine uzaktan erişim servisini kapatır (Güvenlik)."; EN="Disables remote registry access over network." }
    "SvcLfsvc"          = @{ TR="Coğrafi konum takibi servisini durdurur."; EN="Disables Geolocation tracking service." }
    "SvcSpooler"        = @{ TR="DİKKAT: Fiziksel yazıcınız varsa kapatmayın! Yazdırma kuyruğunu durdurur."; EN="CAUTION: Keep ON if you use a physical printer." }
    "SvcWbioSrvc"       = @{ TR="DİKKAT: Parmak izi/Windows Hello kullanıyorsanız kapatmayın!"; EN="CAUTION: Keep ON if you use fingerprint/Windows Hello." }
    "BtnFixWinSxS"      = @{ TR="Eski Windows güncelleme kalıntılarını siler, SSD'de yer açar (Geri alınamaz)."; EN="Cleans superseded Windows update components on SSD." }
    "BtnToolMdSched"    = @{ TR="Yeniden başlatma sonrası RAM donanım hatası taraması başlatır."; EN="Runs Windows Memory Diagnostic on next restart." }
    "BtnToolMrt"        = @{ TR="Microsoft'un dahili zararlı yazılım temizleme aracını açar."; EN="Opens Microsoft Malicious Software Removal Tool." }
    "BtnToolPerfMon"    = @{ TR="60 saniyelik sistem, donanım ve sürücü sağlık raporu oluşturur."; EN="Generates a 60-second system health report." }
}

function Apply-V5Tooltips {
    $isTR = ($script:Lang -eq "TR")
    foreach ($k in $script:V5Tooltips.Keys) {
        $el = Get-Variable -Name $k -ValueOnly -ErrorAction SilentlyContinue
        if ($el) { $el.ToolTip = if ($isTR) { $script:V5Tooltips[$k].TR } else { $script:V5Tooltips[$k].EN } }
    }
}

function Update-ActiveDnsLabel {
    try {
        $nic = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
        if ($nic) {
            $d = (Get-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses -join ", "
            if (-not $d) { $d = "DHCP" }
            $TxtActiveDns.Text = if ($script:Lang -eq "TR") { "Aktif DNS: $d" } else { "Active DNS: $d" }
        }
    } catch {}
}

$BtnCheckDns.Add_Click({ Update-ActiveDnsLabel })
$BtnFixWinSxS.Add_Click({ if (Need-Admin "WinSxS") { Start-Process cmd.exe -ArgumentList "/k dism /Online /Cleanup-Image /StartComponentCleanup" -Verb RunAs } })
$BtnToolMdSched.Add_Click({ Start-Process mdsched.exe })
$BtnToolMrt.Add_Click({ Start-Process mrt.exe })
$BtnToolPerfMon.Add_Click({ Start-Process cmd.exe -ArgumentList "/c perfmon /report" })

# --- 1-TIK HAZIR KULLANICI PROFİLLERİ (ÖNCE TEMİZLE, SONRA SEÇ!) ---
function Clear-AllTweakControls {
    $allBoxes = @(
        $TwRestorePoint, $TwTempFiles, $TwDiskCleanup, $TwEndTaskRightClick, $TwFolderDiscovery,
        $DbExplorerHome, $TwClassicRightClick, $TwPowerThrottling, $TwUsbPciePower, $TwPrioritySep,
        $TwGameDvrOff, $TwMenuDelay, $TwNagleOff, $TwHiberOff,
        $SvcDiagTrack, $SvcWapPush, $SvcSysMain, $TwSearchIndexing, $SvcWerSvc, $SvcMapsBroker,
        $SvcRetailDemo, $SvcRemoteRegistry, $SvcLfsvc, $SvcSpooler, $SvcWbioSrvc
    )
    foreach ($cb in $allBoxes) { if ($cb) { $cb.IsChecked = $false } }
}





# --- GİZLİLİK (SHUTUP10) RENKLİ ROZET TIKLAMA SEÇİCİLERİ ---
$PrivLegYes.Add_Click({
    $cnt = 0
    foreach ($e in $script:PrivEntries) {
        $sel = ($e.Item.Rec -eq "Yes")
        $e.Box.IsChecked = $sel
        if ($sel) { $cnt++ }
    }
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($isTR) { "Gizlilik: Sadece 'evet' (yeşil önerilen) $cnt ayar seçildi." } else { "Privacy: Selected $cnt 'yes' (green) settings." })) "OK"
})

$PrivLegLim.Add_Click({
    $cnt = 0
    foreach ($e in $script:PrivEntries) {
        $sel = ($e.Item.Rec -eq "Yes" -or $e.Item.Rec -eq "Limited")
        $e.Box.IsChecked = $sel
        if ($sel) { $cnt++ }
    }
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($isTR) { "Gizlilik: Yeşil 'evet' + Sarı 'koşullu' toplam $cnt ayar seçildi." } else { "Privacy: Selected $cnt 'yes' + 'limited' settings." })) "OK"
})

$PrivLegNo.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $msg = if ($isTR) {
        "Riskli ('hayır') gizlilik ayarları da dahil TÜM ayarları seçmek üzeresiniz. Bazı Windows özellikleri (SmartScreen vb.) etkilenebilir.`r`n`r`nDevam edilsin mi?"
    } else {
        "You are about to select ALL privacy items including Risky ('no') ones. Some Windows features (like SmartScreen) may be affected.`r`n`r`nContinue?"
    }
    if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil — Gizlilik Uyarısı", "YesNo", "Warning") -eq "Yes") {
        $cnt = 0
        foreach ($e in $script:PrivEntries) { $e.Box.IsChecked = $true; $cnt++ }
        Write-Log ($(if ($isTR) { "Gizlilik: Riskli olanlar dahil toplam $cnt ayar seçildi." } else { "Privacy: Selected all $cnt settings (including risky)." })) "WARN"
    }
})

# --- CANLI DNS HIZ / PING TESTİ ---
$BtnTestDns.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($isTR) { "DNS bağlantı ve gecikme (ping) testi başlatılıyor..." } else { "Running DNS latency (ping) test..." })) "INFO"
    $servers = @(
        @{ Name="Cloudflare"; IP="1.1.1.1" },
        @{ Name="Google DNS"; IP="8.8.8.8" },
        @{ Name="Quad9";      IP="9.9.9.9" },
        @{ Name="AdGuard";    IP="94.140.14.14" }
    )
    $ping = New-Object System.Net.NetworkInformation.Ping
    $bestName = ""; $bestMs = 9999
    foreach ($s in $servers) {
        try {
            $rep = $ping.Send($s.IP, 1200)
            if ($rep.Status -eq "Success") {
                $ms = $rep.RoundtripTime
                Write-Log "  $($s.Name) ($($s.IP)) -> $ms ms [OK]" "OK"
                if ($ms -lt $bestMs) { $bestMs = $ms; $bestName = "$($s.Name) ($ms ms)" }
            } else {
                Write-Log "  $($s.Name) ($($s.IP)) -> $($rep.Status)" "WARN"
            }
        } catch {
            Write-Log "  $($s.Name) ($($s.IP)) -> Erişilemedi / Failed" "ERR"
        }
        Update-UI
    }
    if ($bestName) {
        $msg = if ($isTR) { "En hızlı DNS: $bestName" } else { "Fastest DNS: $bestName" }
        $TxtActiveDns.Text = $msg
        Write-Log $msg "DONE"
    }
})

$BtnRunTweaks.Add_Click({
    if ($TwRestorePoint.IsChecked -and (Need-Admin "Restore Point")) { try { Checkpoint-Computer -Description "ASTR WinUtil" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; Write-Log "Restore point created." "OK" } catch { Write-Log "Restore point skipped." "WARN" } }
    if ($TwTempFiles.IsChecked) { Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) } | ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue }; Write-Log "Temp cleaned." "OK" }
    if ($TwEndTaskRightClick.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 1 }
    if ($TwFolderDiscovery.IsChecked) { Set-Reg "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType" "NotSpecified" "String" }
    if ($DbExplorerHome.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" "LaunchTo" 1 }
    if ($TwClassicRightClick.IsChecked) { Set-Reg "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" "(Default)" "" "String" }
    if ($TwSearchIndexing.IsChecked -and (Need-Admin "WSearch")) { Stop-Service WSearch -Force -ErrorAction SilentlyContinue; Set-Service WSearch -StartupType Disabled -ErrorAction SilentlyContinue }
    if ($TwDiskCleanup.IsChecked) { Start-Process cleanmgr.exe }
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" ($(if ($PrefDarkTheme.IsChecked){0}else{1}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" ($(if ($PrefDarkTheme.IsChecked){0}else{1}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" ($(if ($PrefFileExt.IsChecked){0}else{1}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" ($(if ($PrefHiddenFiles.IsChecked){1}else{2}))
    Set-Reg "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled" ($(if ($PrefGameMode.IsChecked){1}else{0}))
    Set-Reg "HKCU:\Control Panel\Mouse" "MouseSpeed" ($(if ($PrefMouseAccel.IsChecked){"1"}else{"0"})) "String"
    Set-Reg "HKCU:\Control Panel\Keyboard" "InitialKeyboardIndicators" ($(if ($PrefNumLock.IsChecked){"2"}else{"0"})) "String"
    Set-Reg "HKCU:\Control Panel\Accessibility" "DynamicScrollbars" ($(if ($PrefScrollbarsVisible.IsChecked){0}else{1}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" ($(if ($PrefTaskbarCentered.IsChecked){1}else{0}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" ($(if ($PrefTaskbarSearchIcon.IsChecked){1}else{0}))
    Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" ($(if ($PrefTaskbarTaskView.IsChecked){1}else{0}))
    Set-Reg "HKCU:\Control Panel\Desktop" "WindowArrangementActive" ($(if ($PrefWindowSnapping.IsChecked){"1"}else{"0"})) "String"
    if ($PrefLockScreenDisable.IsChecked -and $script:IsAdmin) { Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization" "NoLockScreen" 1 }
    if ($TwPowerThrottling.IsChecked -and (Need-Admin "PowerThrottling")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 1 }
    if ($TwUsbPciePower.IsChecked -and (Need-Admin "PCIe/USB")) { powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>&1|Out-Null; powercfg /setactive SCHEME_CURRENT 2>&1|Out-Null }
    if ($TwPrioritySep.IsChecked -and (Need-Admin "Win32PrioritySeparation")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 38 }
    if ($TwGameDvrOff.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\GameBar" "AllowAutoGameMode" 1; Set-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0 }
    if ($TwMenuDelay.IsChecked) { Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "0" "String"; Set-Reg "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "506" "String" }
    if ($TwNagleOff.IsChecked -and (Need-Admin "Nagle")) { Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue | ForEach-Object { Set-ItemProperty $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -ErrorAction SilentlyContinue; Set-ItemProperty $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -ErrorAction SilentlyContinue } }
    if ($TwHiberOff.IsChecked -and (Need-Admin "Hibernation")) { powercfg -h off 2>&1|Out-Null }
    foreach ($svcMap in @(@{B=$SvcDiagTrack;S="DiagTrack"},@{B=$SvcWapPush;S="dmwappushservice"},@{B=$SvcSysMain;S="SysMain"},@{B=$SvcWerSvc;S="WerSvc"},@{B=$SvcMapsBroker;S="MapsBroker"},@{B=$SvcRetailDemo;S="RetailDemo"},@{B=$SvcRemoteRegistry;S="RemoteRegistry"},@{B=$SvcLfsvc;S="lfsvc"},@{B=$SvcSpooler;S="Spooler"},@{B=$SvcWbioSrvc;S="WbioSrvc"})) {
        if ($svcMap.B.IsChecked -and (Need-Admin $svcMap.S)) { Stop-Service $svcMap.S -Force -ErrorAction SilentlyContinue; Set-Service $svcMap.S -StartupType Disabled -ErrorAction SilentlyContinue; Write-Log "$($svcMap.S) disabled." "OK" }
    }
    Write-Log "Tweaks applied." "DONE"
})

$BtnUndoSelected.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $isWin11 = ([System.Environment]::OSVersion.Version.Build -ge 22000)
    $defAlign = if ($isWin11) { 1 } else { 0 }  # Win11 centered (1), Win10 left (0)
    $cnt = 0
    # Bakım & İnce Ayarlar
    if ($TwEndTaskRightClick.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 0; $cnt++ }
    if ($TwFolderDiscovery.IsChecked) { Remove-RegValue "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType"; $cnt++ }
    if ($DbExplorerHome.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" "LaunchTo" 2; $cnt++ }
    if ($TwClassicRightClick.IsChecked -and (Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}")) { Remove-Item "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue; $cnt++ }
    if ($TwSearchIndexing.IsChecked -and (Need-Admin "WSearch")) { Set-Service WSearch -StartupType Automatic -ErrorAction SilentlyContinue; Start-Service WSearch -ErrorAction SilentlyContinue; $cnt++ }
    if ($TwPowerThrottling.IsChecked -and (Need-Admin "PowerThrottling")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 0; $cnt++ }
    if ($TwPrioritySep.IsChecked -and (Need-Admin "Win32PrioritySeparation")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 2; $cnt++ }
    if ($TwGameDvrOff.IsChecked) { Set-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 1; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 1; $cnt++ }
    if ($TwMenuDelay.IsChecked) { Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "400" "String"; Set-Reg "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "510" "String"; $cnt++ }
    if ($TwHiberOff.IsChecked -and (Need-Admin "Hibernation")) { try { powercfg -h on 2>&1 | Out-Null } catch {}; $cnt++ }
    # Sistem Tercihleri (sadece işaretli olanlar Windows varsayılanına döner!)
    if ($PrefDarkTheme.IsChecked)   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 1; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 1; $cnt++ }
    if ($PrefFileExt.IsChecked)     { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 1; $cnt++ }
    if ($PrefHiddenFiles.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 2; $cnt++ }
    if ($PrefTaskbarCentered.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" $defAlign; $cnt++ }
    if ($PrefTaskbarSearchIcon.IsChecked)  { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" 2; $cnt++ }
    if ($PrefTaskbarTaskView.IsChecked)    { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 1; $cnt++ }
    if ($PrefWindowSnapping.IsChecked)        { Set-Reg "HKCU:\Control Panel\Desktop" "WindowArrangementActive" "1" "String"; $cnt++ }
    if ($PrefMouseAccel.IsChecked)        { Set-Reg "HKCU:\Control Panel\Mouse" "MouseSpeed" "1" "String"; $cnt++ }
    if ($PrefGameMode.IsChecked)          { Set-Reg "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled" 1; $cnt++ }
    if ($PrefLockScreenDisable.IsChecked) { Remove-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization" "NoLockScreen"; $cnt++ }
    if ($PrefNumLock.IsChecked)           { Set-Reg "HKCU:\Control Panel\Keyboard" "InitialKeyboardIndicators" "0" "String"; $cnt++ }
    if ($PrefScrollbarsVisible.IsChecked) { Set-Reg "HKCU:\Control Panel\Accessibility" "DynamicScrollbars" 1; $cnt++ }
    # Servisler
    foreach ($svcMap in @(@{B=$SvcDiagTrack;S="DiagTrack"},@{B=$SvcWapPush;S="dmwappushservice"},@{B=$SvcSysMain;S="SysMain"},@{B=$SvcWerSvc;S="WerSvc"},@{B=$SvcMapsBroker;S="MapsBroker"},@{B=$SvcRetailDemo;S="RetailDemo"},@{B=$SvcRemoteRegistry;S="RemoteRegistry"},@{B=$SvcLfsvc;S="lfsvc"},@{B=$SvcSpooler;S="Spooler"},@{B=$SvcWbioSrvc;S="WbioSrvc"})) {
        if ($svcMap.B.IsChecked -and (Need-Admin $svcMap.S)) { Set-Service $svcMap.S -StartupType Manual -ErrorAction SilentlyContinue; $cnt++ }
    }
    Write-Log ($(if ($isTR) { "Yalnızca seçili $cnt ayar Windows varsayılanına geri alındı." } else { "Restored $cnt selected setting(s) to Windows defaults." })) "DONE"
    Update-UndoCountLabel
})
$BtnResetAll.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $isWin11 = ([System.Environment]::OSVersion.Version.Build -ge 22000)
    $osLabel = if ($isWin11) { "Windows 11" } else { "Windows 10" }
    $defAlign = if ($isWin11) { 1 } else { 0 }
    $msg = if ($isTR) {
        "$osLabel format sonrası ilk haline döndürülecek:`r`n• Görev çubuğu hizalaması: $(if($isWin11){'Orta'}else{'Sol'})`r`n• Arama ve Görev Görünümü simgeleri: AÇIK`r`n• Klasik sağ tık menüsü: KAPALI (Win11 varsayılanı)`r`n• Güç planı: Dengeli`r`n• Tüm servisler ve ince ayarlar: Standart Windows varsayılanı`r`n`r`nDevam edilsin mi?"
    } else {
        "Restore fresh post-format $osLabel defaults?`r`n• Taskbar alignment: $(if($isWin11){'Center'}else{'Left'})`r`n• Search & Task View icons: ON`r`n• Classic right-click menu: OFF`r`n• Power plan: Balanced`r`n• Services & tweaks: Standard Windows defaults`r`n`r`nContinue?"
    }
    if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20", "YesNo", "Warning") -ne "Yes") { return }

    Show-BusyOverlay -Title ($(if ($isTR) { "$osLabel ilk haline döndürülüyor..." } else { "Restoring fresh $osLabel defaults..." })) -Detail ($(if ($isTR) { "Lütfen bekleyin, korumalı anahtarlar güvenle atlanır." } else { "Please wait, protected keys are safely skipped." }))
    try {
        # Taskbar & Explorer fresh defaults
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" $defAlign
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 1
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" 2
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 0
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 1
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 2
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" "LaunchTo" 1
        Remove-RegValue "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType"
        if (Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}") {
            Remove-Item "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue
        }
        Set-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 1
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 1
        Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "400" "String"
        Set-Reg "HKCU:\Control Panel\Desktop" "WindowArrangementActive" "1" "String"
        Set-Reg "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "510" "String"
        Set-Reg "HKCU:\Control Panel\Mouse" "MouseSpeed" "1" "String"

        if ($script:IsAdmin) {
            Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 0
            Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 2
            try { powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>&1 | Out-Null } catch {}
            try { powercfg -h on 2>&1 | Out-Null } catch {}
            foreach ($svcName in @("DiagTrack","dmwappushservice","SysMain","WSearch","WerSvc","MapsBroker","RetailDemo","RemoteRegistry","lfsvc","Spooler","WbioSrvc")) {
                try { Set-Service -Name $svcName -StartupType Manual -ErrorAction SilentlyContinue } catch {}
            }
        }
        Write-Log ($(if ($isTR) { "$osLabel format sonrası ilk haline döndürüldü!" } else { "Restored fresh $osLabel defaults!" })) "DONE"
    } finally {
        Hide-BusyOverlay
        Update-UndoCountLabel
    }
    $askExp = if ($isTR) { "Görsel değişikliklerin (görev çubuğu hizalaması vb.) hemen uygulanması için Masaüstü Arayüzü (explorer.exe) 1-2 saniyeliğine yenilensin mi?" } else { "Refresh Desktop UI (explorer.exe) now so visual changes apply immediately?" }
    if ([System.Windows.MessageBox]::Show($askExp, "ASTR WinUtil v20", "YesNo", "Question") -eq "Yes") {
        Restart-ExplorerNow
    }
})

$BtnUltimateEnable.Add_Click({ if (Need-Admin "Ultimate Power") { powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1|Out-Null; $g=(powercfg /list|Select-String "Ultimate|Nihai").Line; if($g -match "([0-9a-fA-F-]{36})"){powercfg /setactive $matches[1]; Write-Log "Ultimate Performance ON." "OK"} } })
$BtnUltimateDisable.Add_Click({ powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>&1|Out-Null; Write-Log "Balanced plan ON." "OK" })

function Set-QuickDns { param([string]$L,[string[]]$S); if(-not(Need-Admin "DNS")){return}; Get-NetAdapter -Physical|Where-Object{$_.Status -eq "Up"}|ForEach-Object{ if($S.Count -eq 0){Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses}else{Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses $S}; Write-Log "$($_.Name) -> $L" "OK" }; Clear-DnsClientCache -ErrorAction SilentlyContinue; Update-ActiveDnsLabel }
$BtnDnsDefault.Add_Click({Set-QuickDns "DHCP" @()})
$BtnDnsCloudflare.Add_Click({Set-QuickDns "Cloudflare (1.1.1.1)" @("1.1.1.1","1.0.0.1")})
$BtnDnsGoogle.Add_Click({Set-QuickDns "Google (8.8.8.8)" @("8.8.8.8","8.8.4.4")})
$BtnDnsQuad9.Add_Click({Set-QuickDns "Quad9 (9.9.9.9)" @("9.9.9.9","149.112.112.112")})
$BtnDnsAdGuard.Add_Click({Set-QuickDns "AdGuard" @("94.140.14.14","94.140.15.15")})

$BtnInstallFeatures.Add_Click({ if(-not(Need-Admin "Features")){return}; if($FeatDotNet3.IsChecked){Enable-WindowsOptionalFeature -Online -FeatureName NetFx3 -All -NoRestart|Out-Null}; if($FeatHyperV.IsChecked){Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All -NoRestart|Out-Null}; if($FeatSandbox.IsChecked){Enable-WindowsOptionalFeature -Online -FeatureName Containers-DisposableClientVM -All -NoRestart|Out-Null}; if($FeatWsl.IsChecked){Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -All -NoRestart|Out-Null}; Write-Log "Features done." "OK" })
$BtnFixNetwork.Add_Click({ Clear-DnsClientCache -ErrorAction SilentlyContinue; if($script:IsAdmin){netsh winsock reset|Out-Null}; Write-Log "Network reset OK." "OK" })
$BtnFixSfcDism.Add_Click({ if(Need-Admin "DISM+SFC"){Start-Process cmd.exe -ArgumentList "/k DISM /Online /Cleanup-Image /RestoreHealth && sfc /scannow" -Verb RunAs} })
$BtnFixReTrim.Add_Click({ if(Need-Admin "ReTrim"){Optimize-Volume -DriveLetter C -ReTrim -ErrorAction SilentlyContinue; Write-Log "ReTrim OK." "OK"} })
$BtnFixWinget.Add_Click({ Start-Process powershell.exe -ArgumentList "-NoExit -Command `"winget source update`"" })

$PanCompMgmt.Add_Click({Start-Process compmgmt.msc}); $PanControl.Add_Click({Start-Process control.exe}); $PanMouse.Add_Click({Start-Process control.exe -ArgumentList "main.cpl"}); $PanNet.Add_Click({Start-Process control.exe -ArgumentList "ncpa.cpl"}); $PanPower.Add_Click({Start-Process control.exe -ArgumentList "powercfg.cpl"}); $PanPrinter.Add_Click({Start-Process control.exe -ArgumentList "printers"}); $PanPrograms.Add_Click({Start-Process control.exe -ArgumentList "appwiz.cpl"}); $PanRegion.Add_Click({Start-Process control.exe -ArgumentList "intl.cpl"}); $PanSound.Add_Click({Start-Process control.exe -ArgumentList "mmsys.cpl"}); $PanSysProp.Add_Click({Start-Process sysdm.cpl}); $PanTime.Add_Click({Start-Process control.exe -ArgumentList "timedate.cpl"}); $PanFirewall.Add_Click({Start-Process wf.msc}); $PanRestore.Add_Click({Start-Process rstrui.exe})

$BtnUpdRecommended.Add_Click({ if(Need-Admin "WU"){ Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate" 0; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "AUOptions" 2; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdates" 1; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferFeatureUpdatesPeriodInDays" 365; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdates" 1; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "DeferQualityUpdatesPeriodInDays" 4; Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "ExcludeWUDriversInQualityUpdate" 1; Write-Log "WU Recommended applied." "OK" } })
$BtnUpdDefault.Add_Click({ if(Need-Admin "WU"){ Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Recurse -Force -ErrorAction SilentlyContinue; Set-Service wuauserv -StartupType Manual -ErrorAction SilentlyContinue; Write-Log "WU Default restored." "OK" } })
$BtnUpdDisable.Add_Click({ if(Need-Admin "WU"){ Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" "NoAutoUpdate" 1; Stop-Service wuauserv -Force -ErrorAction SilentlyContinue; Set-Service wuauserv -StartupType Disabled -ErrorAction SilentlyContinue; Write-Log "WU Disabled." "WARN" } })

$BtnBrowseBackup.Add_Click({ $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.SelectedPath = $TxtBackupPath.Text; if($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){$TxtBackupPath.Text=$d.SelectedPath} })
$BtnRunBackup.Add_Click({
    $dest = Join-Path $TxtBackupPath.Text.Trim() (Get-Date -Format "yyyy-MM-dd_HHmm"); New-Item -ItemType Directory -Path $dest -Force | Out-Null
    if($ChkBkThunderbird.IsChecked -and (Test-Path "$env:APPDATA\Thunderbird\Profiles")){ robocopy "$env:APPDATA\Thunderbird\Profiles" (Join-Path $dest "Thunderbird_Profiles") /E /R:1 /W:1 /XD cache2 startupCache thumbnails OfflineCache /NFL /NDL /NP /NJH /NJS | Out-Null; Write-Log "Thunderbird OK." "OK" }
    if($ChkBkBrave.IsChecked -and (Test-Path "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default")){ $bd=Join-Path $dest "Brave_Default"; New-Item -ItemType Directory -Path $bd -Force|Out-Null; foreach($f in @("Bookmarks","Bookmarks.bak","Preferences","Secure Preferences")){$s="$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data\Default\$f"; if(Test-Path $s){Copy-Item $s (Join-Path $bd $f) -Force}}; Write-Log "Brave OK." "OK" }
    if($ChkBkShareX.IsChecked -and (Test-Path "$env:USERPROFILE\Documents\ShareX")){ robocopy "$env:USERPROFILE\Documents\ShareX" (Join-Path $dest "ShareX_Config") /E /R:1 /W:1 /XD Screenshots Logs Backup /NFL /NDL /NP /NJH /NJS | Out-Null; Write-Log "ShareX OK." "OK" }
    if($ChkBkWinget.IsChecked -and (Get-Command winget -ErrorAction SilentlyContinue)){ winget export -o (Join-Path $dest "winget_paketler.json") --accept-source-agreements 2>$null | Out-Null; Write-Log "winget_paketler.json OK." "OK" }
    Write-Log "Backup complete: $dest" "DONE"
})


# ==============================================================================
# V12: PC PERFORMANS TESTİ (BENCHMARK & PUAN)
# ==============================================================================
$BtnRunBenchmark.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $doCPU  = [bool]$ChkBenchCPU.IsChecked
    $doRAM  = [bool]$ChkBenchRAM.IsChecked
    $doDisk = [bool]$ChkBenchDisk.IsChecked
    if (-not ($doCPU -or $doRAM -or $doDisk)) {
        $TxtBenchScore.Text = if ($isTR) { "Seçim yok" } else { "No selection" }
        return
    }
    $selDrive = if ($CmbBenchDrive.SelectedItem) { "$($CmbBenchDrive.SelectedItem)" } else { "C:" }
    $script:CancelInstall = $false
    Show-BusyOverlay -Title ($(if ($isTR) { "PC Performans Testi Çalışıyor..." } else { "Running PC Benchmark..." })) -Detail ($(if ($isTR) { "Seçili bileşenler ($selDrive) uzun ve tutarlı ölçümle test ediliyor..." } else { "Testing selected components ($selDrive) with steady median passes..." })) -Total 100
    $BtnRunBenchmark.IsEnabled = $false

    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $wSum = 0.0; $sSum = 0.0; $parts = @()

        if ($doCPU -and -not $script:CancelInstall) {
            $TxtBusyDetail.Text = if ($isTR) { "CPU ölçülüyor (3 tekrar ortancası)..." } else { "Benchmarking CPU (median of 3)..." }; Update-UI
            $acc = 0.0; for ($i = 1; $i -le 120000; $i++) { $acc += [math]::Sqrt($i) * [math]::Sin($i * 0.001) }
            $runs = @()
            for ($r = 1; $r -le 3; $r++) {
                $sw.Restart(); $acc = 0.0
                for ($i = 1; $i -le 900000; $i++) { $acc += [math]::Sqrt($i) * [math]::Sin($i * 0.001) }
                $sw.Stop()
                $runs += [math]::Max(1, $sw.ElapsedMilliseconds)
            }
            $cpuMs = ($runs | Sort-Object)[1]
            # Modern reference: 150ms = ~7500 pts, 300ms = ~3750 pts (never hits artificial 1000 cap!)
            $cpuScore = [int][math]::Min(10000, [math]::Max(200, [math]::Round((1125.0 / $cpuMs) * 1000)))
            $wSum += 0.40; $sSum += ($cpuScore * 0.40)
            $parts += "CPU: $cpuScore (${cpuMs}ms)"
        }
        if ($doRAM -and -not $script:CancelInstall) {
            $TxtBusyDetail.Text = if ($isTR) { "RAM bant genişliği ölçülüyor (64 MB x 5)..." } else { "Benchmarking RAM throughput (64 MB x 5)..." }; Update-UI
            $size = 64 * 1024 * 1024
            $buf1 = New-Object byte[] $size; $buf2 = New-Object byte[] $size
            [System.Buffer]::BlockCopy($buf1, 0, $buf2, 0, $size)
            $runs = @()
            for ($r = 1; $r -le 5; $r++) {
                $sw.Restart()
                [System.Buffer]::BlockCopy($buf1, 0, $buf2, 0, $size)
                $sw.Stop()
                $runs += [math]::Round((64.0 / [math]::Max(0.001, $sw.Elapsed.TotalSeconds)), 0)
            }
            $buf1 = $null; $buf2 = $null
            $ramMBs = ($runs | Sort-Object)[2]
            $ramScore = [int][math]::Min(10000, [math]::Max(200, [math]::Round(($ramMBs / 2800.0) * 6000)))
            $wSum += 0.25; $sSum += ($ramScore * 0.25)
            $parts += "RAM: $ramScore (${ramMBs} MB/s)"
        }
        if ($doDisk -and -not $script:CancelInstall) {
            $TxtBusyDetail.Text = if ($isTR) { "Disk ($selDrive) gerçek hız ölçülüyor (128 MB WriteThrough)..." } else { "Benchmarking Disk ($selDrive, 128 MB WriteThrough)..." }; Update-UI
            $tmpFile = Join-Path "$selDrive\" "astr_winutil_bench_tmp.bin"
            try {
                $diskChunk = New-Object byte[] (16 * 1024 * 1024)
                $sw.Restart()
                $fs = New-Object System.IO.FileStream($tmpFile, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None, 4096, [System.IO.FileOptions]::WriteThrough)
                for ($k = 0; $k -lt 8; $k++) { $fs.Write($diskChunk, 0, $diskChunk.Length) }
                $fs.Flush($true); $fs.Close(); $sw.Stop()
                $diskWriteMBs = [math]::Round((128.0 / [math]::Max(0.001, $sw.Elapsed.TotalSeconds)), 0)

                $sw.Restart()
                $fr = [System.IO.File]::OpenRead($tmpFile)
                while ($fr.Read($diskChunk, 0, $diskChunk.Length) -gt 0) {}
                $fr.Close(); $sw.Stop()
                $diskReadMBs = [math]::Round((128.0 / [math]::Max(0.001, $sw.Elapsed.TotalSeconds)), 0)
                if (Test-Path $tmpFile) { Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue }
                $diskEff = [math]::Round(($diskWriteMBs * 0.75) + ($diskReadMBs * 0.25), 0)
                $diskScore = [int][math]::Min(10000, [math]::Max(200, [math]::Round(($diskEff / 3000.0) * 7500)))
                $wSum += 0.35; $sSum += ($diskScore * 0.35)
                $parts += if ($isTR) { "Disk ($selDrive): $diskScore (Y:${diskWriteMBs}/O:${diskReadMBs} MB/sn)" } else { "Disk ($selDrive): $diskScore (W:${diskWriteMBs}/R:${diskReadMBs} MB/s)" }
            } catch {
                $parts += if ($isTR) { "Disk ($selDrive erişim reddedildi)" } else { "Disk ($selDrive access denied)" }
            }
        }

        $totalScore = if ($wSum -gt 0) { [int][math]::Round($sSum / $wSum) } else { 0 }
        $tier = if ($totalScore -ge 7500) { if ($isTR) {"Üst Düzey"} else {"High-End"} }
                elseif ($totalScore -ge 5000) { if ($isTR) {"Güçlü"} else {"Strong"} }
                elseif ($totalScore -ge 2500) { if ($isTR) {"Orta Seviye"} else {"Mid-Range"} }
                else { if ($isTR) {"Giriş Seviyesi"} else {"Entry-Level"} }

        $badgeColor = if ($totalScore -ge 7500) { "#166534" } elseif ($totalScore -ge 5000) { "#1D4ED8" } elseif ($totalScore -ge 2500) { "#92400E" } else { "#991B1B" }
        $BenchScoreBadge.Background = New-Brush $badgeColor
        $TxtBenchScore.Foreground = New-Brush "#FFFFFF"
        $TxtBenchScore.Text = "$totalScore / 10.000 • $tier"
        $TxtBenchDetail.Text = ($parts -join "  |  ") + "`r`n" + $(if ($isTR) { "Referans skala: Giriş <2500 • Orta 2500–4999 • Güçlü 5000–7499 • Üst Düzey 7500+" } else { "Scale: Entry <2500 • Mid 2500–4999 • Strong 5000–7499 • High-End 7500+" })
        Write-Log "Benchmark (/10.000): $totalScore ($tier) | $($parts -join ' | ')" "OK"
    } catch {
        Write-Log "Benchmark error: $($_.Exception.Message)" "WARN"
    } finally {
        Hide-BusyOverlay
        $BtnRunBenchmark.IsEnabled = $true
    }
})

# ==============================================================================
# V12: İNTERNET HIZ TESTİ (SPEEDTEST)
# ==============================================================================
$BtnRunSpeedTest.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $BtnRunSpeedTest.IsEnabled = $false
    Show-BusyOverlay -Title ($(if ($isTR) { "İnternet Hız Testi Çalışıyor..." } else { "Running Internet Speed Test..." })) -Detail ($(if ($isTR) { "Ölçüm tamamlanana kadar lütfen bekleyin." } else { "Please wait until the speed test finishes." })) -Total 100
    try {
        $ookla = Get-Command speedtest -ErrorAction SilentlyContinue
        if ($ookla) {
            $TxtBusyDetail.Text = if ($isTR) { "Kaynak: Resmi Ookla Speedtest CLI (İndirme + Yükleme + Ping + Jitter)..." } else { "Source: Official Ookla Speedtest CLI..." }; Update-UI
            $raw = & speedtest -f json --accept-license --accept-gdpr 2>$null | Out-String
            if ($raw -and $raw.Trim().StartsWith([char]123)) {
                $j = $raw | ConvertFrom-Json
                $dl = [math]::Round(($j.download.bandwidth * 8) / 1000000.0, 1)
                $ul = [math]::Round(($j.upload.bandwidth * 8) / 1000000.0, 1)
                $pg = [math]::Round($j.ping.latency, 1)
                $jt = [math]::Round($j.ping.jitter, 1)
                $srv = $j.server.name
                $TxtSpeedResult.Text = "↓ $dl Mbps • ↑ $ul Mbps • Ping: ${pg}ms (Jitter: ${jt}ms)"
                $TxtSpeedSub.Text = if ($isTR) { "Kaynak: Ookla Speedtest • Sunucu: $srv • ISS: $($j.isp)" } else { "Source: Ookla Speedtest • Server: $srv • ISP: $($j.isp)" }
                $TxtSpeedResult.Foreground = New-Brush "#22C55E"
                Write-Log "Ookla Speedtest -> DL:$dl Mbps UL:$ul Mbps Ping:${pg}ms ($srv)" "OK"
                return
            }
        }

        # Fallback: Steady-state Cloudflare 50 MB download (ignores initial TCP slow-start!)
        $TxtBusyDetail.Text = if ($isTR) { "Kaynak: Cloudflare (50 MB kararlı ölçüm) — Ookla CLI kurulu değil." } else { "Source: Cloudflare (50 MB steady measurement) — Ookla CLI not installed." }; Update-UI
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $pingMs = 0
        try {
            $pObj = New-Object System.Net.NetworkInformation.Ping
            $rep = $pObj.Send("1.1.1.1", 2000)
            if ($rep.Status -eq "Success") { $pingMs = $rep.RoundtripTime }
        } catch {}

        $req = [System.Net.HttpWebRequest]::Create("https://speed.cloudflare.com/__down?bytes=50000000")
        $req.UserAgent = "ASTR-WinUtil/17"
        $req.Timeout = 15000
        $resp = $req.GetResponse()
        $stream = $resp.GetResponseStream()
        $buf = New-Object byte[] 65536
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $totalBytes = 0; $steadyBytes = 0; $steadyStart = $null
        while (($read = $stream.Read($buf, 0, $buf.Length)) -gt 0) {
            $totalBytes += $read
            if ($null -eq $steadyStart -and $sw.Elapsed.TotalSeconds -ge 0.45) {
                $steadyStart = $sw.Elapsed.TotalSeconds
            } elseif ($null -ne $steadyStart) {
                $steadyBytes += $read
            }
        }
        $sw.Stop(); $stream.Close(); $resp.Close()
        if ($null -ne $steadyStart -and ($sw.Elapsed.TotalSeconds - $steadyStart) -gt 0.2) {
            $mbps = [math]::Round((($steadyBytes * 8) / 1000000.0) / ($sw.Elapsed.TotalSeconds - $steadyStart), 1)
        } else {
            $mbps = [math]::Round((($totalBytes * 8) / 1000000.0) / [math]::Max(0.1, $sw.Elapsed.TotalSeconds), 1)
        }
        $TxtSpeedResult.Text = if ($isTR) { "Ping: ${pingMs} ms • İndirme: ${mbps} Mbps" } else { "Ping: ${pingMs} ms • Download: ${mbps} Mbps" }
        $TxtSpeedSub.Text = if ($isTR) { "Kaynak: Cloudflare (50 MB kararlı ölçüm) • Daha kesin sonuç için 'Ookla CLI Kur' kullanabilirsiniz." } else { "Source: Cloudflare (50 MB steady-state) • Install 'Ookla CLI' for full DL/UL/Jitter." }
        $TxtSpeedResult.Foreground = New-Brush "#22C55E"
        Write-Log "Speedtest (Cloudflare 50MB) -> Ping: ${pingMs} ms, Download: ${mbps} Mbps" "OK"
    } catch {
        $TxtSpeedResult.Text = if ($isTR) { "Ölçüm başarısız — Speedtest.net ile deneyin" } else { "Test failed — try Speedtest.net" }
        $TxtSpeedResult.Foreground = New-Brush "#F87171"
        Write-Log "Speedtest error: $($_.Exception.Message)" "WARN"
    } finally {
        Hide-BusyOverlay
        $BtnRunSpeedTest.IsEnabled = $true
    }
})

$BtnOpenSpeedTestNet.Add_Click({
    Start-Process "https://www.speedtest.net"
    Write-Log "Opened speedtest.net" "INFO"
})


# ==============================================================================
# V13: LOG DARALT / GENİŞLET
# ==============================================================================
$script:LogCollapsed = $false
$BtnToggleLog.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $script:LogCollapsed = -not $script:LogCollapsed
    if ($script:LogCollapsed) {
        $TxtLog.Visibility = "Collapsed"
        $BtnToggleLog.Content = if ($isTR) { "Genişlet ▲" } else { "Expand ▲" }
    } else {
        $TxtLog.Visibility = "Visible"
        $BtnToggleLog.Content = if ($isTR) { "Daralt ▼" } else { "Collapse ▼" }
    }
})

# ==============================================================================
# V13: SEÇİLENLERİ KALDIR (WINGET UNINSTALL)
# ==============================================================================
$BtnUninstallApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $sel = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked })
    if ($sel.Count -eq 0) {
        Write-Log ($(if ($isTR) { "Kaldırmak için en az bir uygulama seçin." } else { "Select at least one app to uninstall." })) "WARN"
        return
    }
    $namesStr = ($sel | ForEach-Object { "• " + $_.App.Name }) -join "`r`n"
    $msg = if ($isTR) {
        "Seçilen $($sel.Count) uygulama bilgisayardan kaldırılsın mı?`r`n`r`n$namesStr"
    } else {
        "Uninstall $($sel.Count) selected app(s) from this PC?`r`n`r`n$namesStr"
    }
    $res = [System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20", "YesNo", "Warning")
    if ($res -ne "Yes") { return }

    $InstallProgressBorder.Visibility = "Visible"
    $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
    $BarInstallProgress.Foreground = New-Brush "#F59E0B"
    $BtnUninstallApps.IsEnabled = $false
    $total = $sel.Count; $idx = 0; $okCnt = 0
    try {
        foreach ($entry in $sel) {
            if ($script:CancelInstall) { Write-Log ($(if ($isTR) { "Kurulum kullanıcı tarafından iptal edildi." } else { "Installation canceled by user." })) "WARN"; break }
            $idx++
            $app = $entry.App
            $pct = [math]::Round((($idx - 1) / $total) * 100, 0)
            $TxtInstallProgress.Text = if ($isTR) { "Kaldırılıyor ($idx/$total): $($app.Name)..." } else { "Uninstalling ($idx/$total): $($app.Name)..." }
            $TxtInstallPct.Text = "$pct%"
            $BarInstallProgress.Value = $pct
            Update-UI

            & winget uninstall -e --id $app.Id --silent --accept-source-agreements 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                $okCnt++
                $entry.Installed = $false
                $entry.Outdated  = $false
                $entry.Box.IsChecked = $false
                Write-Log "$($app.Name) -> UNINSTALLED" "OK"
            } else {
                Write-Log "$($app.Name) -> Uninstall code $LASTEXITCODE" "WARN"
            }
            $pctDone = [math]::Round(($idx / $total) * 100, 0)
            $BarInstallProgress.Value = $pctDone
            $TxtInstallPct.Text = "$pctDone%"
            Update-UI
        }
        $InstallProgressBorder.BorderBrush = New-Brush "#22C55E"
        $BarInstallProgress.Foreground = New-Brush "#22C55E"
        $TxtInstallProgress.Text = if ($isTR) { "✓ Kaldırma tamamlandı: $okCnt / $total" } else { "✓ Uninstall complete: $okCnt / $total" }
        Invoke-ScanInstalled
    } finally {
        $BtnUninstallApps.IsEnabled = $true
    }
})

# ==============================================================================
# V13: OYUN PİNG & PAKET KAYBI TESTİ
# ==============================================================================
$BtnGamePing.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $BtnGamePing.IsEnabled = $false
    $TxtSpeedResult.Text = if ($isTR) { "Oyun sunucu gecikmeleri ölçülüyor..." } else { "Measuring game route pings..." }
    Update-UI
    try {
        $targets = @(
            @{ Name = "Cloudflare"; Host = "1.1.1.1" },
            @{ Name = "Google";     Host = "8.8.8.8" },
            @{ Name = "Quad9";      Host = "9.9.9.9" },
            @{ Name = "EU-Frankf."; Host = "dynamodb.eu-central-1.amazonaws.com" }
        )
        $pObj = New-Object System.Net.NetworkInformation.Ping
        $parts = @()
        foreach ($t in $targets) {
            $ok = 0; $sum = 0; $tries = 3
            for ($i = 0; $i -lt $tries; $i++) {
                try {
                    $rep = $pObj.Send($t.Host, 1500)
                    if ($rep.Status -eq "Success") { $ok++; $sum += $rep.RoundtripTime }
                } catch {}
            }
            $loss = [int][math]::Round((($tries - $ok) / $tries) * 100, 0)
            $avg  = if ($ok -gt 0) { [int][math]::Round($sum / $ok, 0) } else { -1 }
            $txt  = if ($avg -ge 0) { "$($t.Name): ${avg}ms (%$loss)" } else { "$($t.Name): Timeout" }
            $parts += $txt
        }
        $summary = $parts -join " | "
        $TxtSpeedResult.Text = $summary
        $TxtSpeedResult.Foreground = New-Brush "#38BDF8"
        Write-Log "Game Ping -> $summary" "OK"
    } catch {
        Write-Log "Game Ping error: $($_.Exception.Message)" "WARN"
    } finally {
        $BtnGamePing.IsEnabled = $true
    }
})

# ==============================================================================
# V13: SİSTEM & BENCHMARK RAPORU DIŞA AKTARMA (.TXT)
# ==============================================================================
$BtnExportReport.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Text Report (*.txt)|*.txt"
    $dlg.FileName = "ASTR_WinUtil_Rapor_$(Get-Date -Format 'yyyyMMdd_HHmm').txt"
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    try {
        $lines = @(
            "==========================================================",
            "  ASTR WinUtil v20 — Sistem & Performans Raporu",
            "  Tarih / Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
            "  Bilgisayar  : $env:COMPUTERNAME",
            "==========================================================",
            "",
            "[ANAKART & BIOS]",
            "  $($ValMobo.Text)",
            "  $($SubMobo.Text)",
            "",
            "[İŞLEMCİ & EKRAN KARTI]",
            "  $($ValCPU.Text)",
            "  $($SubCPU.Text)",
            "",
            "[BELLEK & İŞLETİM SİSTEMİ]",
            "  $($ValRAM.Text) ($($SubRAM.Text))",
            "  $($ValOS.Text) ($($SubOS.Text))",
            "",
            "[PERFORMANS PUANI / BENCHMARK]",
            "  Puan: $($TxtBenchScore.Text)",
            "  Detay: $($TxtBenchDetail.Text)",
            "",
            "[AĞ & SPEEDTEST]",
            "  DNS: $($TxtActiveDns.Text)",
            "  Sonuç: $($TxtSpeedResult.Text)",
            ""
        )
        Set-Content -Path $dlg.FileName -Value ($lines -join "`r`n") -Encoding UTF8
        Write-Log ($(if ($isTR) { "Rapor kaydedildi: $($dlg.FileName)" } else { "Report saved: $($dlg.FileName)" })) "OK"
    } catch {
        Write-Log "Report export error: $($_.Exception.Message)" "WARN"
    }
})

# ==============================================================================
# V13: BAŞLANGIÇ PROGRAMLARI YÖNETİCİSİ (GÜVENLİ DEVRE DIŞI / ETKİNLEŞTİR)
# ==============================================================================

# ==============================================================================
# V13: FORMAT SONRASI TEK TIK BAŞLANGIÇ SİHİRBAZI
# ==============================================================================


# ==============================================================================
# V14: AYARLAR & SERVİSLER TÜMÜNÜ SEÇ / SEÇİMLERİ TEMİZLE
# ==============================================================================
function Get-LogicalCheckBoxes {
    param($Parent)
    $list = New-Object System.Collections.Generic.List[object]
    if ($null -eq $Parent) { return $list }
    if ($Parent -is [System.Windows.Controls.CheckBox]) {
        $list.Add($Parent)
        return $list
    }
    foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($Parent)) {
        if ($child -is [System.Windows.DependencyObject]) {
            foreach ($sub in (Get-LogicalCheckBoxes $child)) {
                $list.Add($sub)
            }
        }
    }
    return $list
}

function Set-AllTweakChecks {
    param([bool]$Checked)
    $allBoxes = Get-LogicalCheckBoxes $TabTweaks
    $cnt = 0
    foreach ($cb in $allBoxes) {
        $cb.IsChecked = $Checked
        $cnt++
    }
    $isTR = ($script:Lang -eq "TR")
    Write-Log ($(if ($Checked) { if ($isTR) { "Tüm ayar ve servis kutucukları seçildi ($cnt)." } else { "All tweak and service checkboxes selected ($cnt)." } } else { if ($isTR) { "Tüm ayar ve servis seçimleri temizlendi ($cnt)." } else { "All tweak and service selections cleared ($cnt)." } })) "INFO"
}
$BtnSelectAllTweaks.Add_Click({ Set-AllTweakChecks $true })
$BtnClearAllTweaks.Add_Click({  Set-AllTweakChecks $false })

# ==============================================================================
# V14: PREMİUM MİNİ GÖREV YÖNETİCİSİ & OTOMATİK BAŞLATMA GÖRÜNÜMÜ
# ==============================================================================
$script:MiniTmProtected = @("csrss","wininit","lsass","services","smss","system","idle","winlogon","dwm","audiodg","svchost")
function Show-MiniTaskManager {
    param([string]$Mode = "Apps")
    $isTR = ($script:Lang -eq "TR")
    $TopAppsPanel.Children.Clear()

    if ($Mode -eq "Apps") {
        $BtnMiniTmApps.Background  = New-Brush "#C8102E"
        $BtnMiniTmStart.Background = New-Brush "#1E222B"
        $procs = if ($script:LastProcs) { $script:LastProcs } else { @(Get-Process | Sort-Object WorkingSet64 -Descending) }
        $maxMem = if ($procs.Count -gt 0) { [math]::Max(1, [math]::Round($procs[0].WorkingSet64 / 1MB, 1)) } else { 1 }
        foreach ($p in $procs) {
            $mb = [math]::Round($p.WorkingSet64 / 1MB, 0)
            if ($mb -lt 10) { continue }
            $row = New-Object System.Windows.Controls.Border
            $row.Background = "#161B26"; $row.BorderBrush = "#262B36"; $row.BorderThickness = "1"
            $row.CornerRadius = "7"; $row.Padding = "8,5"; $row.Margin = "0,0,0,4"
            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = "*"
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "Auto"
            $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = "Auto"
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

            $lbl = New-Object System.Windows.Controls.TextBlock
            $lbl.Text = "$($p.Name)"; $lbl.Foreground = "#F1F5F9"; $lbl.FontSize = 11.5; $lbl.VerticalAlignment = "Center"
            [System.Windows.Controls.Grid]::SetColumn($lbl, 0)
            [void]$g.Children.Add($lbl)

            $mbTxt = New-Object System.Windows.Controls.TextBlock
            $mbTxt.Text = "$mb MB"; $mbTxt.Foreground = if ($mb -ge 500) { "#F59E0B" } else { "#38BDF8" }
            $mbTxt.FontSize = 11; $mbTxt.FontWeight = "SemiBold"; $mbTxt.Margin = "8,0,8,0"; $mbTxt.VerticalAlignment = "Center"
            [System.Windows.Controls.Grid]::SetColumn($mbTxt, 1)
            [void]$g.Children.Add($mbTxt)

            $isProt = $script:MiniTmProtected -contains $p.Name.ToLowerInvariant()
            if (-not $isProt) {
                $killBtn = New-Object System.Windows.Controls.Button
                $killBtn.Content = "✕"
                $killBtn.Tag = @{ Id = $p.Id; Name = $p.Name }
                $killBtn.ToolTip = if ($isTR) { "Görevi Sonlandır ($($p.Name))" } else { "End Task ($($p.Name))" }
                $killBtn.Padding = "6,1"; $killBtn.FontSize = 10.5; $killBtn.Background = "#7F1D1D"; $killBtn.Foreground = "#FFFFFF"
                $killBtn.Add_Click({
                    $info = $this.Tag
                    try {
                        Stop-Process -Id $info.Id -Force -ErrorAction Stop
                        Write-Log ($(if ($script:Lang -eq "TR") { "Kapatıldı: $($info.Name) (PID $($info.Id))" } else { "Ended task: $($info.Name) (PID $($info.Id))" })) "OK"
                        $script:LastProcs = @(Get-Process | Sort-Object WorkingSet64 -Descending)
                        Show-MiniTaskManager "Apps"
                    } catch {
                        Write-Log "End Task error ($($info.Name)): $($_.Exception.Message)" "WARN"
                    }
                })
                [System.Windows.Controls.Grid]::SetColumn($killBtn, 2)
                [void]$g.Children.Add($killBtn)
            }
            $row.Child = $g
            [void]$TopAppsPanel.Children.Add($row)
        }
    } else {
        $BtnMiniTmStart.Background = New-Brush "#C8102E"
        $BtnMiniTmApps.Background  = New-Brush "#1E222B"
        $pairs = @(
            @{ Active = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"; Disabled = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run_ASTR_Disabled"; Label = "HKCU" },
            @{ Active = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"; Disabled = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run_ASTR_Disabled"; Label = "HKLM" }
        )
        $any = $false
        foreach ($pr in $pairs) {
            foreach ($isOn in @($true, $false)) {
                $path = if ($isOn) { $pr.Active } else { $pr.Disabled }
                if (Test-Path $path) {
                    $props = (Get-ItemProperty -Path $path -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' }
                    foreach ($prop in $props) {
                        $any = $true
                        $row = New-Object System.Windows.Controls.Border
                        $row.Background = "#161B26"; $row.BorderBrush = "#262B36"; $row.BorderThickness = "1"
                        $row.CornerRadius = "7"; $row.Padding = "8,5"; $row.Margin = "0,0,0,4"
                        $g = New-Object System.Windows.Controls.Grid
                        $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = "*"
                        $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "Auto"
                        [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1)

                        $lbl = New-Object System.Windows.Controls.TextBlock
                        $lbl.Text = if ($isOn) { "● $($prop.Name)" } else { "○ $($prop.Name)" }
                        $lbl.ToolTip = "[$($pr.Label)] $($prop.Value)"
                        $lbl.Foreground = if ($isOn) { "#22C55E" } else { "#F59E0B" }
                        $lbl.FontSize = 11.5; $lbl.VerticalAlignment = "Center"
                        [System.Windows.Controls.Grid]::SetColumn($lbl, 0)
                        [void]$g.Children.Add($lbl)

                        $tog = New-Object System.Windows.Controls.Button
                        $tog.Content = if ($isOn) { if ($isTR) {"Kapat"} else {"Disable"} } else { if ($isTR) {"Aç"} else {"Enable"} }
                        $tog.Background = if ($isOn) { "#7F1D1D" } else { "#166534" }
                        $tog.Foreground = "#FFFFFF"; $tog.Padding = "8,2"; $tog.FontSize = 10.5
                        $tog.Tag = @{ Name = $prop.Name; Value = $prop.Value; IsOn = $isOn; Active = $pr.Active; Disabled = $pr.Disabled }
                        $tog.Add_Click({
                            $st = $this.Tag
                            try {
                                if ($st.IsOn) {
                                    if (-not (Test-Path $st.Disabled)) { New-Item -Path $st.Disabled -Force | Out-Null }
                                    Set-ItemProperty -Path $st.Disabled -Name $st.Name -Value $st.Value -Force
                                    Remove-ItemProperty -Path $st.Active -Name $st.Name -ErrorAction SilentlyContinue
                                    Write-Log ($(if ($script:Lang -eq "TR") { "Başlangıçtan kapatıldı: $($st.Name)" } else { "Disabled startup: $($st.Name)" })) "OK"
                                } else {
                                    Set-ItemProperty -Path $st.Active -Name $st.Name -Value $st.Value -Force
                                    Remove-ItemProperty -Path $st.Disabled -Name $st.Name -ErrorAction SilentlyContinue
                                    Write-Log ($(if ($script:Lang -eq "TR") { "Başlangıçta açıldı: $($st.Name)" } else { "Enabled startup: $($st.Name)" })) "OK"
                                }
                                Show-MiniTaskManager "Startup"
                            } catch {
                                Write-Log "Startup toggle error ($($st.Name)): $($_.Exception.Message)" "WARN"
                            }
                        })
                        [System.Windows.Controls.Grid]::SetColumn($tog, 1)
                        [void]$g.Children.Add($tog)

                        $row.Child = $g
                        [void]$TopAppsPanel.Children.Add($row)
                    }
                }
            }
        }
        if (-not $any) {
            $eLbl = New-Object System.Windows.Controls.TextBlock
            $eLbl.Text = if ($isTR) { "Kayıt defterinde başlangıç öğesi yok." } else { "No registry startup items found." }
            $eLbl.Foreground = "#94A3B8"; $eLbl.FontSize = 11
            [void]$TopAppsPanel.Children.Add($eLbl)
        }
    }
}
$BtnMiniTmApps.Add_Click({  $script:LastProcs = @(Get-Process | Sort-Object WorkingSet64 -Descending); Show-MiniTaskManager "Apps" })
$BtnMiniTmStart.Add_Click({ Show-MiniTaskManager "Startup" })


# ==============================================================================
# V16: YENİ ÖZELLİKLER (İKONLAR, İPTAL, FAVORİLER, OEM KEY, HAGS, IP, DRIVERS, APPX, KISAYOLLAR)
# ==============================================================================
$script:CancelInstall = $false
$script:BusyOperation = $false
$script:FavFile = Join-Path $env:APPDATA "ASTR_WinUtil\favorites.json"

$BtnCancelInstall.Add_Click({
    $script:CancelInstall = $true
    $TxtInstallProgress.Text = if ($script:Lang -eq "TR") { "İptal ediliyor..." } else { "Canceling..." }
})

$BtnClearSearch.Add_Click({
    $TxtAppSearch.Text = ""
    $TxtAppSearch.Focus()
})

$BtnSaveFavs.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $ids = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked } | ForEach-Object { $_.App.Id })
    if ($ids.Count -eq 0) {
        Write-Log ($(if ($isTR) { "Favorilere kaydetmek için en az 1 uygulama seçin." } else { "Select at least 1 app to save to favorites." })) "WARN"
        return
    }
    $dir = Split-Path $script:FavFile -Parent
    if (-not (Test-Path $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
    $ids | ConvertTo-Json | Set-Content -Path $script:FavFile -Encoding UTF8
    Write-Log ($(if ($isTR) { "$($ids.Count) uygulama favorilere kaydedildi." } else { "Saved $($ids.Count) app(s) to favorites." })) "OK"
})

$BtnLoadFavs.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if (-not (Test-Path $script:FavFile)) {
        Write-Log ($(if ($isTR) { "Henüz kayıtlı favori liste yok." } else { "No saved favorites yet." })) "WARN"
        return
    }
    $ids = @(Get-Content -Path $script:FavFile -Raw -Encoding UTF8 | ConvertFrom-Json)
    $cnt = 0
    foreach ($e in $script:AppCheckBoxes) {
        $match = ($ids -contains $e.App.Id)
        $e.Box.IsChecked = $match
        if ($match) { $cnt++ }
    }
    Update-SelectedCount
    Write-Log ($(if ($isTR) { "Favoriler yüklendi: $cnt uygulama seçildi." } else { "Favorites loaded: $cnt app(s) selected." })) "OK"
})

$BtnMiniTmRefresh.Add_Click({
    $script:LastProcs = @(Get-Process | Sort-Object WorkingSet64 -Descending)
    Show-MiniTaskManager "Apps"
    Write-Log ($(if ($script:Lang -eq "TR") { "Açık uygulamalar listesi yenilendi." } else { "Running apps refreshed." })) "INFO"
})

$BtnVersionNotes.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $notes = if ($isTR) {
        "ASTR WinUtil v20 — Yenilikler:`r`n• Gerçek resmi uygulama simgeleri (önbellekli)`r`n• Kategori Daralt / Genişlet (Accordion)`r`n• Kurulum İptal Et & Favoriler (⭐)`r`n• Mini Görev Yöneticisi hızlı yenileme (↻)`r`n• OEM Windows Anahtarı & HAGS / Oyun Modu kontrolü`r`n• Sürücü Yedekleme & Geri Yükleme (DISM / pnputil)`r`n• Hızlı IP Yenileme & AppX Temizleyici`r`n• Kısayollar: Ctrl+F (Ara), F5 (Yenile), Esc (Temizle)"
    } else {
        "ASTR WinUtil v20 — What's New:`r`n• Real cached official app icons`r`n• Collapsible Accordion categories`r`n• Install Cancel & Favorites (⭐)`r`n• Mini Task Manager quick refresh (↻)`r`n• OEM Windows Key & HAGS / Game Mode toggle`r`n• Driver Backup & Restore (DISM / pnputil)`r`n• Quick IP Renew & AppX Cleaner`r`n• Shortcuts: Ctrl+F (Search), F5 (Refresh), Esc (Clear)"
    }
    [void][System.Windows.MessageBox]::Show($notes, "ASTR WinUtil v20", "OK", "Information")
})

$BtnOemKey.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $key = (Get-CimInstance -ClassName SoftwareLicensingService -ErrorAction Stop).OA3xOriginalProductKey
        if (-not $key) { $key = if ($isTR) { "BIOS'ta gömülü OEM anahtar bulunamadı." } else { "No OEM product key embedded in BIOS." } }
        else { [System.Windows.Clipboard]::SetText($key) }
        $msg = if ($isTR) { "OEM Ürün Anahtarı:`r`n$key`r`n`r`n(Anahtar varsa panoya kopyalandı.)" } else { "OEM Product Key:`r`n$key`r`n`r`n(Copied to clipboard if found.)" }
        [void][System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20", "OK", "Information")
    } catch {
        Write-Log "OEM key read error: $($_.Exception.Message)" "WARN"
    }
})

$BtnGameModeHags.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $hagsPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
        $gmPath   = "HKCU:\Software\Microsoft\GameBar"
        $hagsVal = (Get-ItemProperty -Path $hagsPath -Name "HwSchMode" -ErrorAction SilentlyContinue).HwSchMode
        $gmVal   = (Get-ItemProperty -Path $gmPath -Name "AutoGameModeEnabled" -ErrorAction SilentlyContinue).AutoGameModeEnabled
        $hTxt = if ($hagsVal -eq 2) { if($isTR){"AÇIK"}else{"ON"} } else { if($isTR){"KAPALI"}else{"OFF"} }
        $gTxt = if ($gmVal -eq 1)   { if($isTR){"AÇIK"}else{"ON"} } else { if($isTR){"KAPALI"}else{"OFF"} }
        $msg = if ($isTR) {
            "Oyun Altyapı Durumu:`r`n• HAGS (GPU Zamanlaması): $hTxt`r`n• Windows Oyun Modu: $gTxt`r`n`r`nİkisini de şimdi AÇIK yapmak ister misiniz? (HAGS yeniden başlatma gerektirir.)"
        } else {
            "Gaming Stack Status:`r`n• HAGS (GPU Scheduling): $hTxt`r`n• Windows Game Mode: $gTxt`r`n`r`nEnable both now? (HAGS requires restart.)"
        }
        if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20", "YesNo", "Question") -eq "Yes") {
            Set-ItemProperty -Path $hagsPath -Name "HwSchMode" -Value 2 -Type DWord -Force
            if (-not (Test-Path $gmPath)) { New-Item -Path $gmPath -Force | Out-Null }
            Set-ItemProperty -Path $gmPath -Name "AutoGameModeEnabled" -Value 1 -Type DWord -Force
            Write-Log "HAGS & Game Mode enabled." "OK"
        }
    } catch {
        Write-Log "HAGS/GameMode error: $($_.Exception.Message)" "WARN"
    }
})

$BtnFixIpRenew.Add_Click({
    Start-Process cmd.exe -ArgumentList "/c ipconfig /release && ipconfig /renew && ipconfig /flushdns && echo. && pause"
    Write-Log "Executed ipconfig /release, /renew & /flushdns." "OK"
})

$BtnBackupDrivers.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = if ($isTR) { "Sürücülerin yedekleneceği klasörü seçin" } else { "Choose folder to export drivers" }
    if ($fbd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $dest = Join-Path $fbd.SelectedPath "ASTR_Drivers_$(Get-Date -Format 'yyyyMMdd')"
    if (-not (Test-Path $dest)) { New-Item -Path $dest -ItemType Directory -Force | Out-Null }
    Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'Sürücüler yedekleniyor...' -ForegroundColor Cyan; dism /online /export-driver /destination:'$dest'`""
    Write-Log "Driver backup started -> $dest" "OK"
})

$BtnRestoreDrivers.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = if ($isTR) { "Yedeklenen sürücü klasörünü seçin" } else { "Choose backed-up drivers folder" }
    if ($fbd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $srcDir = $fbd.SelectedPath
    Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'Sürücüler geri yükleniyor...' -ForegroundColor Cyan; pnputil /add-driver '$srcDir\*.inf' /subdirs /install`""
    Write-Log "Driver restore started <- $srcDir" "OK"
})

$BtnAppxCleaner.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $bloat = @(
        @{ Name = "Clipchamp Video Editor"; Pkg = "Clipchamp.Clipchamp" },
        @{ Name = "Bing News";              Pkg = "Microsoft.BingNews" },
        @{ Name = "Bing Weather";           Pkg = "Microsoft.BingWeather" },
        @{ Name = "Solitaire Collection";   Pkg = "Microsoft.MicrosoftSolitaireCollection" },
        @{ Name = "Microsoft Copilot";      Pkg = "Microsoft.Copilot" },
        @{ Name = "Feedback Hub";           Pkg = "Microsoft.WindowsFeedbackHub" },
        @{ Name = "Get Help";               Pkg = "Microsoft.GetHelp" },
        @{ Name = "Maps";                   Pkg = "Microsoft.WindowsMaps" }
    )
    $w = New-Object System.Windows.Window
    $w.Title = if ($isTR) { "ASTR WinUtil — AppX Uygulama Temizleyici" } else { "ASTR WinUtil — AppX Bloatware Cleaner" }
    $w.Width = 420; $w.Height = 360; $w.WindowStartupLocation = "CenterOwner"; $w.Owner = $window; $w.Background = "#0F1117"
    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = "14"
    $hdr = New-Object System.Windows.Controls.TextBlock
    $hdr.Text = if ($isTR) { "Kaldırmak istediğin yerleşik Windows uygulamalarını seç:" } else { "Select built-in Windows apps to remove:" }
    $hdr.Foreground = "#F1F5F9"; $hdr.Margin = "0,0,0,10"; [void]$sp.Children.Add($hdr)
    $cbs = @()
    foreach ($b in $bloat) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $b.Name; $cb.Tag = $b.Pkg; $cb.Foreground = "#CBD5E1"; $cb.Margin = "0,3,0,3"
        [void]$sp.Children.Add($cb); $cbs += $cb
    }
    $btnGo = New-Object System.Windows.Controls.Button
    $btnGo.Content = if ($isTR) { "Seçilenleri Kaldır" } else { "Remove Selected" }
    $btnGo.Background = "#C8102E"; $btnGo.Foreground = "#FFFFFF"; $btnGo.Padding = "12,6"; $btnGo.Margin = "0,14,0,0"
    $btnGo.Add_Click({
        $rem = 0
        foreach ($cb in $cbs) {
            if ($cb.IsChecked) {
                try { Get-AppxPackage -Name $cb.Tag -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue; $rem++ } catch {}
            }
        }
        Write-Log "AppX removed: $rem package(s)." "OK"
        $w.Close()
    })
    [void]$sp.Children.Add($btnGo)
    $w.Content = $sp
    [void]$w.ShowDialog()
})

# Keyboard Shortcuts (Ctrl+F -> Search, F5 -> Refresh, Esc -> Clear Search)
$window.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::F -and [System.Windows.Input.Keyboard]::Modifiers -eq [System.Windows.Input.ModifierKeys]::Control) {
        Select-NavPage 2; Populate-RealAppIcons; $TxtAppSearch.Focus()
    } elseif ($e.Key -eq [System.Windows.Input.Key]::F5) {
        Invoke-LoadSystemSummary
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape -and $TxtAppSearch.Text) {
        $TxtAppSearch.Text = ""
    }
})

# Close confirmation guard during active install/uninstall
$window.Add_Closing({
    param($s, $e)
    if ($script:BusyOperation) {
        $isTR = ($script:Lang -eq "TR")
        $msg = if ($isTR) { "Kurulum/kaldırma işlemi devam ediyor. Yine de kapatmak istiyor musunuz?" } else { "An install/uninstall operation is running. Close anyway?" }
        if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v20", "YesNo", "Warning") -ne "Yes") {
            $e.Cancel = $true
        }
    }
})

# Load real official app icons whenever user enters App Installer
$NavInstall.Add_Click({ Populate-RealAppIcons })


# ==============================================================================
# V17: GLOBAL BUSY OVERLAY, İPTAL & SON İŞLEMİ GERİ AL (UNDO STACK)
# ==============================================================================
function Show-BusyOverlay {
    param([string]$Title = "Lütfen bekleyin...", [string]$Detail = "", [int]$Total = 0)
    $TxtBusyTitle.Text = $Title
    $TxtBusyDetail.Text = $Detail
    $TxtBusyPct.Text = ""
    $BarBusyProgress.IsIndeterminate = ($Total -le 0)
    $BarBusyProgress.Value = 0
    $BusyOverlay.Visibility = "Visible"
    $script:BusyOperation = $true
    Update-UI
}

function Hide-BusyOverlay {
    $BusyOverlay.Visibility = "Collapsed"
    $script:BusyOperation = $false
    Update-UI
}

$BtnBusyCancel.Add_Click({
    $script:CancelInstall = $true
    $TxtBusyDetail.Text = if ($script:Lang -eq "TR") { "İptal ediliyor, lütfen bekleyin..." } else { "Canceling, please wait..." }
})

$BtnUndoLastAction.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if ($script:ActionHistory.Count -eq 0) {
        Write-Log ($(if ($isTR) { "Geri alınacak kayıtlı bir işlem yok." } else { "No recorded action to undo." })) "INFO"
        return
    }
    $act = $script:ActionHistory.Pop()
    try {
        if ($act.Kind -eq "Reg") {
            if ($act.HadPrev) {
                Set-ItemProperty -Path $act.Path -Name $act.Name -Value $act.PrevVal -Type $act.Type -ErrorAction Stop
            } else {
                Remove-ItemProperty -Path $act.Path -Name $act.Name -ErrorAction SilentlyContinue
            }
            Write-Log ($(if ($isTR) { "Son işlem geri alındı: $($act.Name)" } else { "Undid last action: $($act.Name)" })) "OK"
            Update-UndoCountLabel
        }
    } catch {
        Write-Log "Undo error: $($_.Exception.Message)" "WARN"
    }
})

$BtnInstallOokla.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'Ookla Speedtest CLI kuruluyor...' -ForegroundColor Cyan; winget install -e --id Ookla.Speedtest.CLI --accept-package-agreements --accept-source-agreements`""
    Write-Log ($(if ($isTR) { "Ookla Speedtest CLI kurulumu başlatıldı." } else { "Started Ookla Speedtest CLI install." })) "INFO"
})


# ==============================================================================
# V18: UNDO SAYACI & TEK TIK İNTERNETİ HIZLANDIR (EN HIZLI DNS)
# ==============================================================================
function Update-UndoCountLabel {
    $isTR = ($script:Lang -eq "TR")
    $c = $script:ActionHistory.Count
    $BtnUndoLastAction.Content = if ($c -gt 0) {
        if ($isTR) { "↩ Geri Al ($c)" } else { "↩ Undo ($c)" }
    } else {
        if ($isTR) { "↩ Son İşlemi Geri Al" } else { "↩ Undo Last" }
    }
}

$BtnBoostInternet.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if (-not (Need-Admin "Internet Boost")) { return }
    Show-BusyOverlay -Title ($(if ($isTR) { "İnternet Hızlandırılıyor..." } else { "Boosting Internet..." })) -Detail ($(if ($isTR) { "En düşük pingli DNS sunucusu ölçülüyor..." } else { "Testing lowest-latency DNS server..." }))
    try {
        $candidates = @(
            @{ Name = "Cloudflare"; Servers = @("1.1.1.1","1.0.0.1"); Test = "1.1.1.1" },
            @{ Name = "Google";     Servers = @("8.8.8.8","8.8.4.4"); Test = "8.8.8.8" },
            @{ Name = "Quad9";      Servers = @("9.9.9.9","149.112.112.112"); Test = "9.9.9.9" }
        )
        $pObj = New-Object System.Net.NetworkInformation.Ping
        $best = $null; $bestMs = 99999
        foreach ($cand in $candidates) {
            $ok = 0; $sum = 0
            for ($i = 0; $i -lt 3; $i++) {
                try {
                    $rep = $pObj.Send($cand.Test, 1200)
                    if ($rep.Status -eq "Success") { $ok++; $sum += $rep.RoundtripTime }
                } catch {}
            }
            if ($ok -gt 0) {
                $avg = [math]::Round($sum / $ok, 1)
                if ($avg -lt $bestMs) { $bestMs = $avg; $best = $cand }
            }
        }
        if ($best) {
            Set-QuickDns "$($best.Name) (${bestMs}ms)" $best.Servers
            Clear-DnsClientCache -ErrorAction SilentlyContinue
            Write-Log ($(if ($isTR) { "⚡ İnternet hızlandırıldı! En hızlı DNS seçildi: $($best.Name) ($bestMs ms)" } else { "⚡ Boosted! Fastest DNS applied: $($best.Name) ($bestMs ms)" })) "OK"
        } else {
            Write-Log ($(if ($isTR) { "DNS ölçümü yapılamadı, internet bağlantısını kontrol edin." } else { "Could not measure DNS latency." })) "WARN"
        }
    } finally {
        Hide-BusyOverlay
    }
})


# ==============================================================================
# V19: TÜM KATEGORİLERİ DARALT / GENİŞLET & AYARLAR GERİ AL DÜĞMESİ
# ==============================================================================
$BtnToggleAllCats.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $script:AllCatsOpen = -not $script:AllCatsOpen
    foreach ($d in $script:CatAccordions) {
        $d.Open = $script:AllCatsOpen
        $d.Wrap.Visibility = if ($d.Open) { "Visible" } else { "Collapsed" }
        $d.Label.Text = if ($d.Open) { "▾  $($d.BaseText)" } else { "▸  $($d.BaseText)" }
    }
    $BtnToggleAllCats.Content = if ($script:AllCatsOpen) {
        if ($isTR) { "▾ Tümünü Daralt" } else { "▾ Collapse All" }
    } else {
        if ($isTR) { "▸ Tümünü Genişlet" } else { "▸ Expand All" }
    }
})

$BtnUndoLastTw.Add_Click({
    $BtnUndoLastAction.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
})


# ==============================================================================
# V20: KOYU PENCERE BAŞLIK ÇUBUĞU (DWM DARK TITLE BAR) & YENİ ARAÇLAR
# ==============================================================================
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class AstrDwm {
    [DllImport("dwmapi.dll", PreserveSig = true)]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);
}
"@ -ErrorAction SilentlyContinue
    $window.Add_SourceInitialized({
        try {
            $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper($window)).Handle
            $val = 1
            [void][AstrDwm]::DwmSetWindowAttribute($hwnd, 20, [ref]$val, 4)
        } catch {}
    })
} catch {}

$BtnCloseProgress.Add_Click({ $InstallProgressBorder.Visibility = "Collapsed" })
$BtnRetryFailed.Add_Click({
    if ($script:FailedInstallIds.Count -eq 0) { return }
    foreach ($e in $script:AppCheckBoxes) { $e.Box.IsChecked = ($script:FailedInstallIds -contains $e.App.Id) }
    Update-SelectedCount
    $BtnInstallApps.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
})

$BtnCustomWinget.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $w = New-Object System.Windows.Window
    $w.Title = if ($isTR) { "Özel WinGet Paketi Kur" } else { "Install Custom WinGet ID" }
    $w.Width = 400; $w.Height = 165; $w.WindowStartupLocation = "CenterOwner"; $w.Owner = $window; $w.Background = "#0F1117"
    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = "14"
    $lbl = New-Object System.Windows.Controls.TextBlock
    $lbl.Text = if ($isTR) { "Kurmak istediğiniz paketin WinGet ID'sini girin (ör. Spotify.Spotify):" } else { "Enter WinGet Package ID (e.g. Spotify.Spotify):" }
    $lbl.Foreground = "#F1F5F9"; $lbl.Margin = "0,0,0,8"; [void]$sp.Children.Add($lbl)
    $tb = New-Object System.Windows.Controls.TextBox
    $tb.Background = "#161B26"; $tb.Foreground = "#FFFFFF"; $tb.Padding = "6,4"; $tb.Margin = "0,0,0,10"; [void]$sp.Children.Add($tb)
    $btnGo = New-Object System.Windows.Controls.Button
    $btnGo.Content = if ($isTR) { "Kurulumu Başlat" } else { "Install Now" }
    $btnGo.Background = "#C8102E"; $btnGo.Foreground = "#FFFFFF"; $btnGo.Padding = "12,5"
    $btnGo.Add_Click({
        $id = $tb.Text.Trim()
        if ($id) {
            Start-Process powershell.exe -ArgumentList "-NoExit -Command `"winget install -e --id '$id' --accept-package-agreements --accept-source-agreements`""
            Write-Log "Custom WinGet install: $id" "INFO"
            $w.Close()
        }
    })
    [void]$sp.Children.Add($btnGo)
    $w.Content = $sp
    [void]$w.ShowDialog()
})

$BtnBatteryHealth.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $repPath = Join-Path $env:TEMP "astr_battery_report.html"
        powercfg /batteryreport /output "$repPath" 2>&1 | Out-Null
        if (Test-Path $repPath) {
            Start-Process $repPath
            Write-Log ($(if ($isTR) { "Pil sağlığı raporu açıldı." } else { "Opened battery health report." })) "OK"
        }
    } catch { Write-Log "Battery report error: $($_.Exception.Message)" "WARN" }
})

$BtnWifiPasswords.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $profiles = (netsh wlan show profiles 2>$null) | Select-String ":\s+(.+)$" | ForEach-Object { $_.Matches[0].Groups[1].Value.Trim() }
        $out = @()
        foreach ($pf in $profiles) {
            $det = (netsh wlan show profile name="$pf" key=clear 2>$null) -join "`n"
            $pw = if ($det -match '(?:Key Content|Anahtar İçeriği)\s*:\s*(.+)') { $matches[1].Trim() } else { "(Şifresiz / Yok)" }
            $out += "• $pf  →  $pw"
        }
        $body = if ($out.Count -gt 0) { $out -join "`r`n" } else { if ($isTR) { "Kayıtlı Wi-Fi ağı bulunamadı." } else { "No saved Wi-Fi profiles found." } }
        [void][System.Windows.MessageBox]::Show($body, "ASTR WinUtil v20 — Wi-Fi", "OK", "Information")
    } catch { Write-Log "Wi-Fi read error: $($_.Exception.Message)" "WARN" }
})

$BtnFixIconsTime.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        w32tm /resync 2>&1 | Out-Null
        ie4uinit.exe -show 2>&1 | Out-Null
        Write-Log ($(if ($isTR) { "Windows saati eşitlendi ve ikon önbelleği yenilendi." } else { "Windows time synced & icon cache refreshed." })) "OK"
    } catch { Write-Log "Icon/Time fix error: $($_.Exception.Message)" "WARN" }
})

function Check-GitHubUpdate {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add("User-Agent","ASTR-WinUtil/20")
        $head = $wc.DownloadString("https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1").Substring(0, 60)
        if ($head -match '#\s*VERSION:\s*(\d+)') {
            $remoteVer = [int]$matches[1]
            if ($remoteVer -gt 20) {
                $BtnVersionNotes.Content = "v20 → v$remoteVer!"
                $BtnVersionNotes.Background = New-Brush "#166534"
                Write-Log "Yeni sürüm mevcut: v$remoteVer (GitHub)!" "OK"
            }
        }
    } catch {}
}

Set-Language "TR"
Apply-AppTheme "Turkey"
$window.Add_ContentRendered({
    Invoke-LoadSystemSummary
    Invoke-ScanInstalled
    Check-GitHubUpdate
})
Write-Log "ASTR WinUtil v20 (by Ahmet Seval) hazır."
$window.ShowDialog() | Out-Null
