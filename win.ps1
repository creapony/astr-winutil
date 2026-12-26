# VERSION: 34
<#
.SYNOPSIS
    ASTR WinUtil v34 - Ahmet Seval imzali Windows 10/11 Hepsi-Bir-Arada Sistem Araci.
.DESCRIPTION
    Tek dosya, sifir dis bagimlilik, %100 Ucretsiz, TR/EN, Windows PowerShell 5.1+ & 7 uyumlu WPF arayuzu.
    Asenkron baslangic, 16-is parcacikli paralel ikon onbellegi, paralel WinGet taramasi ve anlik iptal destegi.
.NOTES
    Author : Ahmet Seval (ASTR WinUtil)
    Repo   : https://github.com/creapony/astr-winutil
#>

# Tek surum kaynagi (v34): baslik (# VERSION), guncelleme kontrolu, rozet ve UserAgent bu degerden beslenir.
$script:AppVersion = 34

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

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
    @{ Category = "Development"; Name = "Python 3.13"; Id = "Python.Python.3.13"; Recommended = $false }
    @{ Category = "Development"; Name = "Node.js LTS"; Id = "OpenJS.NodeJS.LTS"; Recommended = $false }
    @{ Category = "Development"; Name = "Notepad++"; Id = "Notepad++.Notepad++"; Recommended = $true; Eco = "Core" }
    @{ Category = "Development"; Name = "Claude Desktop"; Id = "Anthropic.Claude"; Recommended = $false ; AI = $true }
    @{ Category = "Development"; Name = "Claude Code"; Id = "Anthropic.ClaudeCode"; Recommended = $false ; AI = $true }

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
    @{ Category = "Multimedia"; Name = "GIMP 3"; Id = "GIMP.GIMP.3"; Recommended = $false }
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
    @{ Category = "Browser"; Name = "Vivaldi"; Id = "Vivaldi.Vivaldi"; Recommended = $false }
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
    @{ Category = "Development"; Name = "Cursor"; Id = "Anysphere.Cursor"; Recommended = $false ; AI = $true }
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
    @{ Category = "Multimedia"; Name = "mpv"; Id = "shinchiro.mpv"; Recommended = $false; GH = $true }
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
    @{ Category = "Communication"; Name = "Chatterino (Twitch Chat)"; Id = "ChatterinoTeam.Chatterino"; Recommended = $false; Eco = "Gaming"; GH = $true }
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
    # V32: GitHub Açık Kaynak Yıldızları & Yerel AI (+31 Doğrulanmış WinGet Paketi)
    @{ Category = "Utilities"; Name = "Ventoy"; Id = "Ventoy.Ventoy"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Syncthing"; Id = "Syncthing.Syncthing"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "CopyQ"; Id = "hluk.CopyQ"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "BleachBit"; Id = "BleachBit.BleachBit"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "AutoHotkey v2"; Id = "AutoHotkey.AutoHotkey"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Espanso"; Id = "Espanso.Espanso"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "GlazeWM"; Id = "glzr-io.glazewm"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Cryptomator"; Id = "Cryptomator.Cryptomator"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Ollama (Local AI)"; Id = "Ollama.Ollama"; Recommended = $false; GH = $true ; AI = $true }
    @{ Category = "Development"; Name = "LM Studio (Local AI)"; Id = "ElementLabs.LMStudio"; Recommended = $false ; AI = $true }
    @{ Category = "Development"; Name = "VSCodium"; Id = "VSCodium.VSCodium"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Bruno (API Client)"; Id = "Bruno.Bruno"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "DevToys"; Id = "DevToys-app.DevToys"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Oh My Posh"; Id = "JanDeDobbeleer.OhMyPosh"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Alacritty"; Id = "Alacritty.Alacritty"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Lazygit"; Id = "JesseDuffield.lazygit"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "ripgrep (rg)"; Id = "BurntSushi.ripgrep.MSVC"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "fzf"; Id = "junegunn.fzf"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "bat"; Id = "sharkdp.bat"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "yt-dlp"; Id = "yt-dlp.yt-dlp"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Upscayl (AI Upscaler)"; Id = "Upscayl.Upscayl"; Recommended = $false; GH = $true ; AI = $true }
    @{ Category = "Multimedia"; Name = "LosslessCut"; Id = "ch.LosslessCut"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Flameshot"; Id = "Flameshot.Flameshot"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "darktable"; Id = "darktable.darktable"; Recommended = $false; GH = $true }
    @{ Category = "Gaming"; Name = "Sunshine (Game Stream)"; Id = "LizardByte.Sunshine"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "Moonlight (Game Stream)"; Id = "MoonlightGameStreamingProject.Moonlight"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Gaming"; Name = "RetroArch"; Id = "Libretro.RetroArch"; Recommended = $false; Eco = "Gaming"; GH = $true }
    @{ Category = "Pro Tools"; Name = "LibreHardwareMonitor"; Id = "LibreHardwareMonitor.LibreHardwareMonitor"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "Portmaster (Firewall)"; Id = "Safing.Portmaster"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "AppFlowy"; Id = "AppFlowy.AppFlowy"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Logseq"; Id = "Logseq.Logseq"; Recommended = $false; GH = $true }
    # V33: 2. Dalga GitHub Açık Kaynak & Power-User (+25 Doğrulanmış WinGet Paketi)
    @{ Category = "Utilities"; Name = "Windhawk"; Id = "RamenSoftware.Windhawk"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Mica For Everyone"; Id = "MicaForEveryone.MicaForEveryone"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "QuickLook"; Id = "QL-Win.QuickLook"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Monitorian"; Id = "emoacht.Monitorian"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Twinkle Tray"; Id = "xanderfrangos.twinkletray"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Rclone"; Id = "Rclone.Rclone"; Recommended = $false; GH = $true }
    @{ Category = "Utilities"; Name = "Nilesoft Shell"; Id = "Nilesoft.Shell"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "WezTerm"; Id = "wez.wezterm"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Helix"; Id = "Helix.Helix"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "HeidiSQL"; Id = "HeidiSQL.HeidiSQL"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Insomnia"; Id = "Insomnia.Insomnia"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Lazydocker"; Id = "JesseDuffield.Lazydocker"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "fd (Find)"; Id = "sharkdp.fd"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "zoxide"; Id = "ajeetdsouza.zoxide"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "eza"; Id = "eza-community.eza"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "uv (Python)"; Id = "astral-sh.uv"; Recommended = $false; GH = $true }
    @{ Category = "Development"; Name = "Jan (Local AI)"; Id = "Jan.Jan"; Recommended = $false; GH = $true; AI = $true }
    @{ Category = "Multimedia"; Name = "ScreenToGif"; Id = "NickeManarin.ScreenToGif"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Shutter Encoder"; Id = "PaulPacifico.ShutterEncoder"; Recommended = $false; GH = $true }
    @{ Category = "Multimedia"; Name = "Spotube"; Id = "KRTirtho.Spotube"; Recommended = $false; GH = $true }
    @{ Category = "Document"; Name = "Calibre (E-Book)"; Id = "calibre.calibre"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "Proton VPN"; Id = "Proton.ProtonVPN"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "Mullvad VPN"; Id = "MullvadVPN.MullvadVPN"; Recommended = $false; GH = $true }
    @{ Category = "Pro Tools"; Name = "GlassWire"; Id = "GlassWire.GlassWire"; Recommended = $false }
    @{ Category = "Pro Tools"; Name = "NetLimiter"; Id = "LocktimeSoftware.NetLimiter"; Recommended = $false }
)

# 2. TWEAK RİSK & TOOLTIP METADATASI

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
        Title="ASTR WinUtil v34 — Sistem Sağlığı &amp; Donanım — by Ahmet Seval"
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
                            <TextBlock Text="WinUtil v34 • Ahmet Seval" FontSize="9.5" Foreground="#94A3B8" Margin="0,-3,0,0"/>
                        </StackPanel>
                    </StackPanel>
                    <TextBlock Name="TxtAppSubtitle" Text="Özgün Sistem Sağlığı, Gizlilik &amp; Kurulum Merkezi" FontSize="10.2" Foreground="#94A3B8" TextWrapping="Wrap"/>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                        <Border Name="FreeBadge" Background="#0C4A6E" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="10" Padding="8,2" HorizontalAlignment="Left">
                            <TextBlock Name="FreeBadgeText" Text="100% Ücretsiz" FontSize="10" FontWeight="SemiBold" Foreground="#BAE6FD"/>
                        </Border>
                        <Button Name="BtnVersionNotes" Content="v34" Style="{StaticResource WinBtn}" Padding="7,1" FontSize="10" Margin="6,0,0,0" ToolTip="Sürüm notlarını görüntüle"/>
                    </StackPanel>
                </StackPanel>

                <Border Grid.Row="1" Height="1" Background="#1F2430" Margin="0,0,0,12"/>

                <!-- Dikey Menü Butonları -->
                <StackPanel Grid.Row="2">
                    <Button Name="NavSystem"  Content="♥  Sağlık &amp; Donanım"   HorizontalContentAlignment="Left" Background="#C8102E" Foreground="#FFFFFF" BorderBrush="#FFFFFF" BorderThickness="1,0,0,0" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavPrivacy" Content="🛡  Gizlilik (ShutUp10)" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"       Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavInstall" Content="📦  Uygulama Kur / Kaldır"        HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1"       Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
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
                                        <Button Name="BtnRefreshSys" Content="Yeniden Tara" Style="{StaticResource GreenBtn}" Margin="0,0,6,4" Padding="11,5" FontSize="11"/>
                                        <Button Name="BtnFormatWizard" Content="🚀 Format Sihirbazı" Style="{StaticResource PrimaryBtn}" Margin="0,0,0,4" Padding="11,5" FontSize="11"/>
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
                            <!-- V25: Canlı Donanım Kullanım Şeridi (2.5sn hafif yenileme, sadece Sağlık sekmesi açıkken) -->
                            <Border Name="LiveMetricsStrip" Background="#0D1118" BorderBrush="#262B36" BorderThickness="1" CornerRadius="7" Padding="10,5" Margin="0,0,0,8">
                                <Grid>
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="Auto"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="Auto"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Name="LblLiveTag" Grid.Column="0" Text="● CANLI" FontSize="10" FontWeight="Bold" Foreground="#22C55E" VerticalAlignment="Center" Margin="0,0,12,0"/>
                                    <TextBlock Name="TxtLiveCpu" Grid.Column="1" Text="CPU: —%" FontSize="10.5" FontWeight="SemiBold" Foreground="#38BDF8" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtLiveRam" Grid.Column="2" Text="RAM: —%" FontSize="10.5" FontWeight="SemiBold" Foreground="#4ADE80" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtLiveNet" Grid.Column="3" Text="Ağ: — KB/s" FontSize="10.5" FontWeight="SemiBold" Foreground="#FBBF24" VerticalAlignment="Center"/>
                                    <TextBlock Name="TxtLivePower" Grid.Column="4" Text="⚡ Güç: —" FontSize="10.5" FontWeight="SemiBold" Foreground="#7DD3FC" VerticalAlignment="Center" Cursor="Hand" ToolTip="Güç planını ve Oyun Hazırlık denetimini açmak için tıklayın"/>
                                </Grid>
                            </Border>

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
                                                <TextBlock Name="TxtBenchScore" Text="— / 10.000" FontSize="11.5" FontWeight="Bold" Foreground="#38BDF8"/>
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
                                        <Button Name="BtnGameReadiness" Content="🎯 Oyun Hazırlık" Style="{StaticResource WinBtn}" Padding="9,7" Margin="0,0,6,0" BorderBrush="#38BDF8" Foreground="#7DD3FC"/>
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


                            <!-- V27: Mevcut Gizlilik Durumu (Salt Okunur Hızlı Özet) -->
                            <Border Name="PrivStatusBorder" Background="#10131A" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="13,10" Margin="0,12,0,0">
                                <StackPanel>
                                    <Grid Margin="0,0,0,8">
                                        <TextBlock Name="LblPrivStatusTitle" Text="🔍 Mevcut Windows Gizlilik Durumu (Salt Okunur Özet)" FontSize="12" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                                        <Button Name="BtnRefreshPrivStatus" Content="↻ Durumu Yenile" Style="{StaticResource WinBtn}" Padding="8,3" FontSize="10.5" HorizontalAlignment="Right"/>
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
                                        </Grid.ColumnDefinitions>
                                        <Border Grid.Column="0" Background="#151923" BorderBrush="#262B36" BorderThickness="1" CornerRadius="6" Padding="8,6">
                                            <TextBlock Name="TxtPrivTel" Text="Telemetri: —" FontSize="11" FontWeight="SemiBold" Foreground="#CBD5E1" HorizontalAlignment="Center"/>
                                        </Border>
                                        <Border Grid.Column="2" Background="#151923" BorderBrush="#262B36" BorderThickness="1" CornerRadius="6" Padding="8,6">
                                            <TextBlock Name="TxtPrivAds" Text="Reklam ID: —" FontSize="11" FontWeight="SemiBold" Foreground="#CBD5E1" HorizontalAlignment="Center"/>
                                        </Border>
                                        <Border Grid.Column="4" Background="#151923" BorderBrush="#262B36" BorderThickness="1" CornerRadius="6" Padding="8,6">
                                            <TextBlock Name="TxtPrivCopilot" Text="Copilot: —" FontSize="11" FontWeight="SemiBold" Foreground="#CBD5E1" HorizontalAlignment="Center"/>
                                        </Border>
                                        <Border Grid.Column="6" Background="#151923" BorderBrush="#262B36" BorderThickness="1" CornerRadius="6" Padding="8,6">
                                            <TextBlock Name="TxtPrivActivity" Text="Etkinlik: —" FontSize="11" FontWeight="SemiBold" Foreground="#CBD5E1" HorizontalAlignment="Center"/>
                                        </Border>
                                    </Grid>
                                </StackPanel>
                            </Border>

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
                            <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="6" Padding="7,5" Margin="0,0,0,7">
                                <WrapPanel VerticalAlignment="Center">
                                    <TextBlock Name="LblEcoTitle" Text="Ekosistem:" FontSize="11" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                    <Button Name="BtnEcoAll" Content="Tümü" Style="{StaticResource PrimaryBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnToggleAllCats" Content="▾ Daralt" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="10.5" Margin="0,0,4,1" ToolTip="Tüm kategori kutularını tek tıkla daraltır veya genişletir"/>
                                    <Button Name="BtnEcoGaming" Content="Oyun &amp; Yayıncı" Style="{StaticResource WinBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnEcoGitHub" Content="GitHub Yıldızları" Style="{StaticResource WinBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnEcoAI" Content="AI" Style="{StaticResource WinBtn}" Padding="8,3" FontSize="10.5" BorderBrush="#38BDF8" Foreground="#7DD3FC" Margin="0,0,4,1"/>
                                    <Button Name="BtnFixStore" Content="MS Store Onar" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnEcoGpu" Content="DDU" Style="{StaticResource WarnBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnStarterPack" Content="⭐ Başlangıç Paketi" Style="{StaticResource GreenBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,4,1"/>
                                    <Button Name="BtnAllUninstaller" Content="🗑 PC'den Kaldır (Tümü)" Style="{StaticResource DangerBtn}" Padding="8,3" FontSize="10.5" Margin="0,0,0,1"/>
                                </WrapPanel>
                            </Border>
                            <Grid>
                                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                    <Button Name="LegInstalled"    Content="● Yüklü (Yeşil)" Background="#052E16" BorderBrush="#22C55E" Foreground="#22C55E" BorderThickness="1" Padding="8,3" FontSize="11" FontWeight="SemiBold" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece yüklü uygulamaları göster"/>
                                    <Button Name="LegOutdated"     Content="▲ Güncel Değil"  Background="#451A03" BorderBrush="#F59E0B" Foreground="#F59E0B" BorderThickness="1" Padding="8,3" FontSize="11" FontWeight="SemiBold" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece güncelleme bekleyen uygulamaları göster"/>
                                    <Button Name="LegNotInstalled" Content="○ Yüklü Değil"   Background="#1E222B" BorderBrush="#64748B" Foreground="#CBD5E1" BorderThickness="1" Padding="8,3" FontSize="11" Margin="0,0,6,0" Cursor="Hand" ToolTip="Sadece henüz kurulu olmayan uygulamaları göster"/>
                                    <Button Name="BtnCustomWinget" Content="+ Özel ID" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="11" ToolTip="Listede olmayan bir uygulamayı WinGet ID ile kur"/>
                                    <Button Name="BtnExportImportApps" Content="📤 PC Aktar" Style="{StaticResource WinBtn}" Padding="7,3" FontSize="11" Margin="6,0,0,0" BorderBrush="#38BDF8" Foreground="#7DD3FC"/>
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
                                    <Button Name="BtnUninstallApps" Content="🗑 Seçilenleri PC'den Kaldır" Style="{StaticResource WarnBtn}" Margin="0,0,8,0"/>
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

                        <!-- Üst: Tek Tık Hazır Planlar + Profil & Durum Tarama -->
                        <Border Grid.Row="0" Background="#10131A" BorderBrush="#C8102E" BorderThickness="1" CornerRadius="8" Padding="10,7" Margin="0,0,0,8">
                            <WrapPanel VerticalAlignment="Center">
                                <TextBlock Name="LblPlansBar" Text="Hazır Planlar:" FontSize="11.5" FontWeight="Bold" Foreground="#F8FAFC" VerticalAlignment="Center" Margin="0,0,7,2"/>
                                <Button Name="BtnPlanRecommended" Content="🟢 Önerilen (Güvenli)" Style="{StaticResource GreenBtn}" Padding="9,4" FontSize="11" Margin="0,0,5,2"/>
                                <Button Name="BtnPlanGaming" Content="🎮 Oyun &amp; Düşük Gecikme" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" BorderBrush="#38BDF8" Foreground="#7DD3FC" Margin="0,0,5,2"/>
                                <Button Name="BtnPlanOffice" Content="💼 Laptop &amp; Ofis" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" Margin="0,0,5,2"/>
                                <Button Name="BtnPlanAdvanced" Content="🔴 İleri Seviye (Riskli)" Style="{StaticResource DangerBtn}" Padding="9,4" FontSize="11" Margin="0,0,10,2"/>
                                <Button Name="BtnScanTweakStatus" Content="🔍 Mevcut Durumu Tara" Style="{StaticResource WinBtn}" Padding="9,4" FontSize="11" BorderBrush="#22C55E" Foreground="#86EFAC" Margin="0,0,8,2"/>
                                <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,0,2">
                                    <TextBlock Name="LblProfilesBar" Text="Araçlar:" FontSize="11" FontWeight="Bold" Foreground="#94A3B8" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                    <Button Name="BtnAppliedChanges" Content="📋 Değişiklikler / Geri Al" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" BorderBrush="#F59E0B" Foreground="#FDE68A" Margin="0,0,5,0"/>
                                    <Button Name="BtnDryRunTweaks" Content="👁 Önizle (Dry-Run)" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" BorderBrush="#38BDF8" Foreground="#7DD3FC" Margin="0,0,5,0"/>
                                    <Button Name="BtnTaskCleaner" Content="⏱ Görev Temizleyici" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" BorderBrush="#A855F7" Foreground="#D8B4FE" Margin="0,0,5,0"/>
                                    <Button Name="BtnSaveProfile" Content="Profil Kaydet" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" Margin="0,0,5,0"/>
                                    <Button Name="BtnLoadProfile" Content="Profil Yükle" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" Margin="0,0,5,0"/>
                                    <Button Name="BtnCleanWingetCache" Content="WinGet &amp; Temp" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="10.5" Margin="0,0,0,0"/>
                                </StackPanel>
                            </WrapPanel>
                        </Border>

                        <Border Name="ProfileInfoBorder" Grid.Row="1" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="3,1,1,1" CornerRadius="6" Padding="10,6" Margin="0,0,0,8">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Name="LblTweakHint" Grid.Column="0" Text="● Güvenli (Önerilen)   ▲ Dikkat (Kullanımına bağlı)   ■ İleri Seviye — Fareyi herhangi bir ayarın üzerine getirince sade açıklaması görünür." FontSize="11" Foreground="#E2E8F0" TextWrapping="Wrap" VerticalAlignment="Center"/>
                                <Border Grid.Column="1" Background="#161C29" BorderBrush="#334155" BorderThickness="1" CornerRadius="10" Padding="9,2" Margin="10,0,0,0" VerticalAlignment="Center">
                                    <TextBlock Name="TxtTweakSelCount" Text="Seçili: 0 / 37" FontSize="11" FontWeight="Bold" Foreground="#38BDF8"/>
                                </Border>
                            </Grid>
                        </Border>

                        <Grid Grid.Row="2">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <!-- Kart 1: Hız, Bakım & Oyun -->
                            <Border Grid.Column="0" Background="#11151E" BorderBrush="#243042" BorderThickness="1" CornerRadius="10" Padding="11,9">
                                <Grid>
                                    <Grid.RowDefinitions>
                                        <RowDefinition Height="Auto"/>
                                        <RowDefinition Height="*"/>
                                    </Grid.RowDefinitions>
                                    <Border Grid.Row="0" BorderBrush="#22C55E" BorderThickness="0,0,0,2" Padding="0,0,0,6" Margin="0,0,0,7">
                                        <StackPanel>
                                            <TextBlock Name="LblEssential" Text="🚀 Hız, Bakım &amp; Oyun" FontSize="13" FontWeight="Bold" Foreground="#4ADE80"/>
                                            <TextBlock Name="SubEssential" Text="Bilgisayarı hızlandırır, oyun gecikmesini azaltır." FontSize="10.5" Foreground="#94A3B8" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                    </Border>
                                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
                                        <StackPanel Margin="0,0,4,0">
                                            <CheckBox Name="TwRestorePoint" Content="● İşlem Öncesi Güvenli Yedek Noktası Al" Foreground="#4ADE80" IsChecked="True"/>
                                            <CheckBox Name="TwTempFiles" Content="● Eski Çöp &amp; Geçici Dosyaları Temizle" Foreground="#4ADE80" IsChecked="True"/>
                                            <CheckBox Name="TwDiskCleanup" Content="● Windows Disk Temizleyiciyi Aç" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="TwEndTaskRightClick" Content="● Görev Çubuğuna 'Görevi Sonlandır' Ekle" Foreground="#4ADE80" IsChecked="True"/>
                                            <CheckBox Name="TwFolderDiscovery" Content="● Klasörlerin Yavaş Açılmasını Düzelt" Foreground="#4ADE80" IsChecked="True"/>
                                            <CheckBox Name="DbExplorerHome" Content="● Dosya Gezgini 'Bu Bilgisayar' ile Açılsın" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="TwClassicRightClick" Content="● Klasik Tam Sağ Tık Menüsü (Win 10 Tarzı)" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="TwPowerThrottling" Content="● İşlemci Güç Kısıtlamasını Kaldır" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwUsbPciePower" Content="● Ekran Kartı &amp; USB Uyku Kesintisini Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwPrioritySep" Content="● Açık Oyuna / Uygulamaya İşlemci Önceliği Ver" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwGameDvrOff" Content="● Arka Planda Gizli Oyun Kaydını Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwMenuDelay" Content="● Anında Açılan Menüler &amp; Yapışkan Tuş Kapat" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwNagleOff" Content="● Çevrimiçi Oyunlarda Paket Gecikmesini Azalt" Foreground="#38BDF8" IsChecked="False"/>
                                            <CheckBox Name="TwHiberOff" Content="▲ Hazırda Bekletmeyi Kapat (15–20 GB Yer Açar)" Foreground="#FBBF24" IsChecked="False"/>
                                        </StackPanel>
                                    </ScrollViewer>
                                </Grid>
                            </Border>

                            <!-- Kart 2: Windows 11 Görünüm & Güç -->
                            <Border Grid.Column="2" Background="#11151E" BorderBrush="#243042" BorderThickness="1" CornerRadius="10" Padding="11,9">
                                <Grid>
                                    <Grid.RowDefinitions>
                                        <RowDefinition Height="Auto"/>
                                        <RowDefinition Height="*"/>
                                    </Grid.RowDefinitions>
                                    <Border Grid.Row="0" BorderBrush="#38BDF8" BorderThickness="0,0,0,2" Padding="0,0,0,6" Margin="0,0,0,7">
                                        <StackPanel>
                                            <TextBlock Name="LblPrefs" Text="🎨 Windows 11 Görünüm &amp; Konfor" FontSize="13" FontWeight="Bold" Foreground="#38BDF8"/>
                                            <TextBlock Name="SubPrefs" Text="Masaüstü, görev çubuğu, fare ve güç planı ayarları." FontSize="10.5" Foreground="#94A3B8" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                    </Border>
                                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
                                        <StackPanel Margin="0,0,4,0">
                                            <CheckBox Name="PrefDarkTheme" Content="● Windows Koyu Tema (Göz Dostu)" IsChecked="True"/>
                                            <CheckBox Name="PrefFileExt" Content="● Dosya Uzantılarını Göster (.exe, .zip)" IsChecked="True"/>
                                            <CheckBox Name="PrefHiddenFiles" Content="● Gizli Dosya ve Klasörleri Göster" IsChecked="False"/>
                                            <CheckBox Name="PrefGameMode" Content="● Windows Oyun Modu Açık" IsChecked="True"/>
                                            <CheckBox Name="PrefLockScreenDisable" Content="● Açılış Kilit Ekranını Kapat" IsChecked="False"/>
                                            <CheckBox Name="PrefMouseAccel" Content="● Fare İvmesini Kapat (1:1 Net Nişan)" IsChecked="False"/>
                                            <CheckBox Name="PrefNumLock" Content="● Bilgisayar Açılınca Num Lock Açık Olsun" IsChecked="True"/>
                                            <CheckBox Name="PrefScrollbarsVisible" Content="● Kaydırma Çubukları Gizlenmesin" IsChecked="True"/>
                                            <CheckBox Name="PrefTaskbarCentered" Content="● Görev Çubuğu Simgeleri Ortada" IsChecked="True"/>
                                            <CheckBox Name="PrefTaskbarSearchIcon" Content="● Görev Çubuğunda Arama Simgesi" IsChecked="False"/>
                                            <CheckBox Name="PrefTaskbarTaskView" Content="● Görev Görünümü (Masaüstü) Düğmesi" IsChecked="False"/>
                                            <CheckBox Name="PrefWindowSnapping" Content="● Pencereleri Kenara Yapıştır (Snap)" IsChecked="True"/>
                                            <Border Background="#161C29" BorderBrush="#263147" BorderThickness="1" CornerRadius="8" Padding="9,7" Margin="0,10,0,2">
                                                <StackPanel>
                                                    <TextBlock Name="LblPower" Text="⚡ Güç &amp; Performans Planı" FontSize="11.5" FontWeight="Bold" Foreground="#F8FAFC" Margin="0,0,0,6"/>
                                                    <Button Name="BtnUltimateEnable" Content="🚀 Nihai Performans Planını Aç" Style="{StaticResource WinBtn}" Margin="0,0,0,5"/>
                                                    <Button Name="BtnUltimateDisable" Content="⚖ Dengeli Plana Geri Dön" Style="{StaticResource WinBtn}"/>
                                                </StackPanel>
                                            </Border>
                                        </StackPanel>
                                    </ScrollViewer>
                                </Grid>
                            </Border>

                            <!-- Kart 3: Arka Plan Servislerini Hafiflet -->
                            <Border Grid.Column="4" Background="#11151E" BorderBrush="#243042" BorderThickness="1" CornerRadius="10" Padding="11,9">
                                <Grid>
                                    <Grid.RowDefinitions>
                                        <RowDefinition Height="Auto"/>
                                        <RowDefinition Height="*"/>
                                    </Grid.RowDefinitions>
                                    <Border Grid.Row="0" BorderBrush="#F59E0B" BorderThickness="0,0,0,2" Padding="0,0,0,6" Margin="0,0,0,7">
                                        <StackPanel>
                                            <TextBlock Name="LblServicesTitle" Text="⚙ Arka Plan Servislerini Hafiflet" FontSize="13" FontWeight="Bold" Foreground="#FBBF24"/>
                                            <TextBlock Name="SubServices" Text="Kullanılmayan Windows servislerini güvenle durdurur." FontSize="10.5" Foreground="#94A3B8" Margin="0,2,0,0" TextWrapping="Wrap"/>
                                        </StackPanel>
                                    </Border>
                                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
                                        <StackPanel Margin="0,0,4,0">
                                            <CheckBox Name="SvcDiagTrack" Content="● Telemetri &amp; Veri Toplamayı Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcWapPush" Content="● Telemetri İletişim Servisini Kapat (WAP)" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcSysMain" Content="● SysMain'i Kapat (Hızlı NVMe SSD İçin)" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="TwSearchIndexing" Content="● Sürekli Disk İndekslemeyi Kapat (WSearch)" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcWerSvc" Content="● Microsoft Hata Raporlamayı Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcMapsBroker" Content="● Çevrimdışı Harita Servisini Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcRetailDemo" Content="● Mağaza Tanıtım (Demo) Modunu Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcRemoteRegistry" Content="● Uzaktan Kayıt Defteri Erişimini Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcLfsvc" Content="● Konum Takibi Servisini Kapat" Foreground="#4ADE80" IsChecked="False"/>
                                            <CheckBox Name="SvcSpooler" Content="▲ Yazıcı Servisini Kapat (Yazıcın yoksa)" Foreground="#FBBF24" IsChecked="False"/>
                                            <CheckBox Name="SvcWbioSrvc" Content="▲ Parmak İzi / Yüz Tanımayı Kapat (Yoksa)" Foreground="#FBBF24" IsChecked="False"/>
                                        </StackPanel>
                                    </ScrollViewer>
                                </Grid>
                            </Border>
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
                                        <TextBlock Name="TxtSpeedSub" Text="Cloudflare sunucusu üzerinden anlık indirme hızı ve gecikme ölçümü yapar." FontSize="11" Foreground="#94A3B8" Margin="0,2,12,0" TextWrapping="Wrap"/>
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
                                        <Button Name="BtnInstallFeatures" Content="Seçili Özellikleri Kur" Style="{StaticResource PrimaryBtn}" Margin="0,8,0,12"/>
                                        <Border BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,10,0,0">
                                            <StackPanel>
                                                <Grid Margin="0,0,0,6">
                                                    <TextBlock Name="LblNetInfoTitle" Text="🌐 Ağ Özeti &amp; Hızlı Araçlar" FontSize="12.5" FontWeight="Bold" Foreground="#38BDF8" HorizontalAlignment="Left" VerticalAlignment="Center"/>
                                                    <Button Name="BtnRefreshNetInfo" Content="↻" Style="{StaticResource WinBtn}" Padding="6,1" FontSize="10.5" HorizontalAlignment="Right" ToolTip="Aktif ağ bilgilerini yenile"/>
                                                </Grid>
                                                <Border Background="#0B0F17" BorderBrush="#1F2937" BorderThickness="1" CornerRadius="6" Padding="8,6" Margin="0,0,0,8">
                                                    <TextBlock Name="TxtNetInfoBody" Text="Ağ bilgileri yükleniyor..." FontFamily="Consolas" FontSize="10.5" Foreground="#CBD5E1" TextWrapping="Wrap"/>
                                                </Border>
                                                <Button Name="BtnCopyNetInfo" Content="📋 Ağ Bilgisini Kopyala" Style="{StaticResource WinBtn}" Margin="0,0,0,4"/>
                                                <Button Name="BtnOpenHosts" Content="📝 Hosts Dosyasını Düzenle" Style="{StaticResource WinBtn}" Margin="0,0,0,4"/>
                                                <Button Name="BtnShowPorts" Content="🔌 Açık Portları Gör (netstat)" Style="{StaticResource WinBtn}"/>
                                            </StackPanel>
                                        </Border>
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
                <Border Background="#181B22" BorderBrush="#262B36" BorderThickness="1" CornerRadius="8" Padding="16" Margin="0,8,0,0">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,0,4,0">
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
                                <WrapPanel Margin="0,0,0,10" VerticalAlignment="Center">
                                    <CheckBox Name="ChkBkThunderbird" Content="Thunderbird" IsChecked="True" Margin="0,0,18,0" VerticalAlignment="Center"/>
                                    <CheckBox Name="ChkBkBrave" Content="Brave" IsChecked="True" Margin="0,0,18,0" VerticalAlignment="Center"/>
                                    <CheckBox Name="ChkBkShareX" Content="ShareX" IsChecked="True" Margin="0,0,18,0" VerticalAlignment="Center"/>
                                    <CheckBox Name="ChkBkWinget" Content="Winget Export (.json)" IsChecked="True" Margin="0,0,0,0" VerticalAlignment="Center"/>
                                </WrapPanel>
                                <StackPanel Orientation="Horizontal">
                                    <Button Name="BtnRunBackup" Content="Seçilenleri Yedekle" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnBackupDrivers" Content="💾 Sürücüleri Yedekle (DISM)" Style="{StaticResource WinBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnRestoreDrivers" Content="📥 Sürücüleri Geri Yükle" Style="{StaticResource WinBtn}" Margin="0,0,8,0"/>
                                    <Button Name="BtnCreateRestorePoint" Content="🛡 Geri Yükleme Noktası" Style="{StaticResource GreenBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <!-- V25: Akıllı Disk Temizleyici (Boyut Önizlemeli) & Büyük Klasör Avcısı -->
                        <Border BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,14,0,0" Margin="0,14,0,0">
                            <Border Background="#11151E" BorderBrush="#243042" BorderThickness="1" CornerRadius="10" Padding="13,10">
                                <StackPanel>
                                    <TextBlock Name="LblDiskCleanTitle" Text="🧹 Akıllı Disk Temizleyici &amp; Büyük Klasör Avcısı" FontSize="14.5" FontWeight="Bold" Foreground="#4ADE80"/>
                                    <TextBlock Name="LblDiskCleanSub" Text="Temp, Windows Update önbelleği, Teslim İyileştirme ve GPU Shader önbelleğinin kaç GB yer açacağını önceden hesaplar; C: diskindeki en büyük 15 klasörü listeler." FontSize="11" Foreground="#94A3B8" Margin="0,2,0,8" TextWrapping="Wrap"/>
                                    <Border Background="#0B0F17" BorderBrush="#1F2937" BorderThickness="1" CornerRadius="6" Padding="10,7" Margin="0,0,0,9">
                                        <TextBlock Name="TxtDiskCleanSummary" Text="Önizleme için 'Alanı Hesapla' butonuna tıklayın (hiçbir dosya onayınız olmadan silinmez)." FontSize="11" Foreground="#CBD5E1" TextWrapping="Wrap"/>
                                    </Border>
                                    <WrapPanel>
                                        <Button Name="BtnScanDiskClean" Content="🔍 Alanı Hesapla" Style="{StaticResource WinBtn}" BorderBrush="#38BDF8" Foreground="#7DD3FC" Margin="0,0,8,4"/>
                                        <Button Name="BtnRunDiskClean" Content="🧹 Güvenle Temizle" Style="{StaticResource PrimaryBtn}" IsEnabled="False" Margin="0,0,8,4"/>
                                        <Button Name="BtnScanBigFolders" Content="📊 En Büyük 15 Klasör (C:)" Style="{StaticResource WinBtn}" Margin="0,0,0,4"/>
                                    </WrapPanel>
                                </StackPanel>
                            </Border>
                        </Border>

                        <!-- Resmi Windows 11, USB & Lisans Merkezi (100% Yasal & Güvenli) -->
                        <Border BorderBrush="#262B36" BorderThickness="0,1,0,0" Padding="0,14,0,0" Margin="0,14,0,0">
                            <Border Background="#11151E" BorderBrush="#243042" BorderThickness="1" CornerRadius="10" Padding="13,10">
                                <StackPanel>
                                    <TextBlock Name="LblWin11HubTitle" Text="💿 Resmi Windows 11 İndirme, USB &amp; Lisans Merkezi" FontSize="14.5" FontWeight="Bold" Foreground="#38BDF8"/>
                                    <TextBlock Name="LblWin11HubSub" Text="Temiz format için %100 resmi Microsoft indirme sayfaları, Rufus USB hazırlama ve resmi lisans durumu kontrolü." FontSize="11" Foreground="#94A3B8" Margin="0,2,0,10" TextWrapping="Wrap"/>
                                    <WrapPanel>
                                        <Button Name="BtnDlWin11Iso" Content="⬇ Windows 11 Resmi ISO / İndir" Style="{StaticResource GreenBtn}" Margin="0,0,8,6"/>
                                        <Button Name="BtnDlWin11Ltsc" Content="🏢 Win11 LTSC Resmi Değerlendirme" Style="{StaticResource WinBtn}" Margin="0,0,8,6"/>
                                        <Button Name="BtnDlRufus" Content="💾 Rufus USB Hazırlama" Style="{StaticResource WinBtn}" Margin="0,0,8,6"/>
                                        <Button Name="BtnCheckLicense" Content="🔑 Resmi Lisans Durumu (slmgr)" Style="{StaticResource WinBtn}" Margin="0,0,8,6"/>
                                        <Button Name="BtnOpenActivation" Content="⚙ Etkinleştirme Ayarları" Style="{StaticResource WinBtn}" Margin="0,0,0,6"/>
                                    </WrapPanel>
                                </StackPanel>
                            </Border>
                        </Border>
                    </StackPanel>
                    </ScrollViewer>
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
    "BtnRunShutUp10","PrivStatusBorder","LblPrivStatusTitle","BtnRefreshPrivStatus","TxtPrivTel","TxtPrivAds","TxtPrivCopilot","TxtPrivActivity","LblNetInfoTitle","BtnRefreshNetInfo","TxtNetInfoBody","BtnCopyNetInfo","BtnOpenHosts","BtnShowPorts",
    "LegInstalled","LegOutdated","LegNotInstalled","BtnEcoAI","BtnCustomWinget","BtnExportImportApps","TxtScanStatus","LblSearch","TxtAppSearch","BtnClearSearch","BtnSaveFavs","BtnLoadFavs","LblEcoTitle","BtnEcoGaming","BtnEcoGpu","BtnStarterPack","BtnAllUninstaller","BtnScanInstalled","AppsWrapPanel",
    "BtnSelectAllApps","BtnClearApps","InstallProgressBorder","TxtInstallProgress","TxtInstallPct","BarInstallProgress","BtnCancelInstall","BtnRetryFailed","BtnCloseProgress","TxtSelectedCount","BtnUninstallApps","BtnUpgradeAllApps","BtnInstallApps",
    "BtnFormatWizard","BtnAppliedChanges","BtnDryRunTweaks","BtnTaskCleaner","BtnSaveProfile","BtnLoadProfile","BtnCleanWingetCache","FreeBadge","FreeBadgeText","BtnVersionNotes","LblPlansBar","BtnPlanRecommended","BtnPlanGaming","BtnPlanOffice","BtnPlanAdvanced","BtnScanTweakStatus","TxtTweakSelCount","LblProfilesBar","LblTweakHint","LblEssential","SubEssential","LblPrefs","SubPrefs","LblPower","LblServicesTitle","SubServices","TwPowerThrottling","TwUsbPciePower","TwPrioritySep","TwGameDvrOff","TwMenuDelay","TwNagleOff","TwHiberOff","SvcDiagTrack","SvcWapPush","SvcSysMain","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry","SvcLfsvc","SvcSpooler","SvcWbioSrvc",
    "TwRestorePoint","TwTempFiles","TwDiskCleanup","TwEndTaskRightClick","TwFolderDiscovery","DbExplorerHome","TwClassicRightClick","TwSearchIndexing",
    "PrefDarkTheme","PrefFileExt","PrefHiddenFiles","PrefGameMode","PrefLockScreenDisable","PrefMouseAccel","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefTaskbarSearchIcon","PrefTaskbarTaskView","PrefWindowSnapping",
    "BtnUltimateEnable","BtnUltimateDisable","BtnRunTweaks","BtnAppxCleaner","BtnUndoSelected","BtnUndoLastTw","BtnResetAll","BtnSelectAllTweaks","BtnClearAllTweaks",
    "LblDnsTitle","TxtActiveDns","BtnCheckDns","BtnTestDns","BtnBoostInternet","DnsDefTitle","DnsDefSub","DnsCfSub","DnsGgSub","DnsQ9Sub","DnsAgSub","BtnDnsDefault","BtnDnsCloudflare","BtnDnsGoogle","BtnDnsQuad9","BtnDnsAdGuard","BtnFixWinSxS","BtnToolMdSched","BtnToolMrt","BtnToolPerfMon",
    "LblFeatures","LblFixes","LblPanels","FeatDotNet3","FeatHyperV","FeatSandbox","FeatWsl","BtnInstallFeatures",
    "BtnFixNetwork","BtnFixSfcDism","BtnFixReTrim","BtnFixWinget","BtnFixIpRenew","BtnWifiPasswords","BtnFixIconsTime","BtnRestartExplorer2",
    "PanCompMgmt","PanControl","PanMouse","PanNet","PanPower","PanPrinter","PanPrograms","PanRegion","PanSound","PanSysProp","PanTime","PanFirewall","PanRestore",
    "LiveMetricsStrip","LblLiveTag","TxtLiveCpu","TxtLiveRam","TxtLiveNet","TxtLivePower","BtnGameReadiness","LblUpdTitle","LblUpdRecTitle","LblUpdRecDesc","LblUpdDefTitle","LblUpdDefDesc","LblUpdDisTitle","LblUpdDisDesc","BtnUpdRecommended","BtnUpdDefault","BtnUpdDisable","LblBackupDir","TxtBackupPath","BtnBrowseBackup","ChkBkThunderbird","ChkBkBrave","ChkBkShareX","ChkBkWinget","BtnRunBackup","BtnBackupDrivers","BtnRestoreDrivers","BtnCreateRestorePoint","LblDiskCleanTitle","LblDiskCleanSub","TxtDiskCleanSummary","BtnScanDiskClean","BtnRunDiskClean","BtnScanBigFolders","LblWin11HubTitle","LblWin11HubSub","BtnDlWin11Iso","BtnDlWin11Ltsc","BtnDlRufus","BtnCheckLicense","BtnOpenActivation",
    "LblLogTitle","BtnUndoLastAction","BtnToggleLog","BtnClearLog","TxtLog","BusyOverlay","TxtBusyTitle","TxtBusyDetail","BarBusyProgress","TxtBusyPct","BtnBusyCancel"
)
foreach ($n in $names) { Set-Variable -Name $n -Value $window.FindName($n) }

$TxtBackupPath.Text = Join-Path ([Environment]::GetFolderPath("Desktop")) "ASTR_WinUtil_Yedek"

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
        Write-Log $(if ($script:Lang -eq "TR") { "Registry atlandı ($Name): $($_.Exception.Message)" } else { "Registry skipped ($Name): $($_.Exception.Message)" }) "WARN"
        return $false
    }
}
function Remove-RegValue {
    param([string]$Path, [string]$Name)
    try {
        if (Test-Path $Path) { Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue }
    } catch {}
}
function Get-ServiceDefaultStartType {
    # v34: Windows varsayilan servis baslangic turleri (Undo ve sifirlama bu tabloyu kullanir)
    return @{
        "DiagTrack"        = "Automatic"
        "dmwappushservice" = "Manual"
        "SysMain"          = "Automatic"
        "WSearch"          = "Automatic"
        "WerSvc"           = "Manual"
        "MapsBroker"       = "Automatic"
        "RetailDemo"       = "Manual"
        "RemoteRegistry"   = "Manual"
        "lfsvc"            = "Manual"
        "Spooler"          = "Automatic"
        "WbioSrvc"         = "Manual"
    }
}
function Save-TextFileNoBom {
    param([string]$Path, [string]$Text)
    try {
        $encNoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Path, $Text, $encNoBom)
        return $true
    } catch { return $false }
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
    param([switch]$UseCache)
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
        # Dil degisiminde onbellekten aninda yenile; Yeniden Tara / F5 canli ceker
        if ($UseCache -and $script:SysCache) {
            $sysData = $script:SysCache
        } else {
        $psSys = [powershell]::Create()
        [void]$psSys.AddScript({
            @{
                OS        = Get-CimInstance Win32_OperatingSystem
                CPU       = Get-CimInstance Win32_Processor | Select-Object -First 1
                Mobo      = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
                BIOS      = Get-CimInstance Win32_BIOS | Select-Object -First 1
                MemSticks = @(Get-CimInstance Win32_PhysicalMemory)
                GPUs      = @(Get-CimInstance Win32_VideoController)
                Procs     = @(Get-Process)
                LastFix   = (Get-HotFix -ErrorAction SilentlyContinue | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1)
                Lic       = (Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1)
            }
        })
        $arSys = $psSys.BeginInvoke()
        while (-not $arSys.IsCompleted) { Update-UI; Start-Sleep -Milliseconds 35 }
        $sysData = $psSys.EndInvoke($arSys)[0]
        $psSys.Dispose()
        $script:SysCache = $sysData
        }

        $os = $sysData.OS
        $cpu = $sysData.CPU
        $mobo = $sysData.Mobo
        $bios = $sysData.BIOS
        $memSticks = $sysData.MemSticks
        $gpus = $sysData.GPUs
        $procs = $sysData.Procs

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
                ($(if ($isTR) { "$moboMfg $moboProd için BIOS sürümü '$biosVer' yaklaşık $([math]::Round($biosDaysOld/365,1)) yıllık. Kesin son sürüm doğrulaması için anakart üreticinizin destek sayfasını kontrol edin." } else { "BIOS '$biosVer' on $moboMfg $moboProd is ~$([math]::Round($biosDaysOld/365,1)) yrs old. Check your motherboard manufacturer's support page to verify the latest official version." }))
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

        $hasIntegrated = @($gpuNames | Where-Object { $_ -match "Intel.*(UHD|Iris|HD Graphics)|AMD Radeon\(TM\) Graphics|Radeon Graphics" }).Count -gt 0
        $hasDedicated = @($gpuNames | Where-Object { $_ -match "NVIDIA|GeForce|RTX|GTX|Quadro|Radeon RX|Arc A\d" }).Count -gt 0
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
            $lastFix = $sysData.LastFix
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
        $isDdr5 = ($maxRated -ge 4800) -or @($memSticks | Where-Object { $_.SMBIOSMemoryType -eq 34 }).Count -gt 0
        $isDdr4 = (-not $isDdr5) -and (($maxRated -ge 2133 -and $maxRated -lt 4800) -or @($memSticks | Where-Object { $_.SMBIOSMemoryType -eq 26 }).Count -gt 0)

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

        $lic = $sysData.Lic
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
        $script:FirstDiskTemp = 0
        $script:DiskTempMap = @{}
        $physDisks = @()
        try { $physDisks = @(Get-PhysicalDisk -ErrorAction Stop) } catch {}
        foreach ($pd in $physDisks) {
            $relInfo = ""
            if ($script:IsAdmin) {
                try {
                    $rel = Get-StorageReliabilityCounter -PhysicalDisk $pd -ErrorAction Stop
                    if ($rel) {
                        if ($rel.Temperature -gt 0) { $script:DiskTempMap["$($pd.DeviceId)"] = [int]$rel.Temperature; if ($script:FirstDiskTemp -eq 0) { $script:FirstDiskTemp = [int]$rel.Temperature } }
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

        # Mantıksal Disk Barları + Her Sürücüye (C:, D:, E:) Kendi Gerçek S.M.A.R.T. Sağlık & Sıcaklığı
        $drives = @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3")
        $driveSmartMap = @{}
        try {
            $pdByDevId = @{}
            foreach ($pd in $physDisks) {
                $tempVal = 0
                if ($script:DiskTempMap -and $script:DiskTempMap.ContainsKey("$($pd.DeviceId)")) { $tempVal = $script:DiskTempMap["$($pd.DeviceId)"] }
                $pdByDevId["$($pd.DeviceId)"] = @{ Health = $pd.HealthStatus; Temp = $tempVal }
            }
            foreach ($part in (Get-Partition -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter })) {
                $dl = "$($part.DriveLetter):"
                $dn = "$($part.DiskNumber)"
                if ($pdByDevId.ContainsKey($dn)) {
                    $info = $pdByDevId[$dn]
                    $hTxt = if ($info.Health -eq "Healthy") { if ($isTR) { "Sağlıklı" } else { "Healthy" } } else { "$($info.Health)" }
                    $tTxt = if ($info.Temp -gt 0) { " • $($info.Temp)°C" } else { "" }
                    $driveSmartMap[$dl] = " • $hTxt$tTxt"
                }
            }
        } catch {}

        foreach ($drv in $drives) {
            $tot = [math]::Round($drv.Size / 1GB, 1)
            $fre = [math]::Round($drv.FreeSpace / 1GB, 1)
            $usd = [math]::Round($tot - $fre, 1)
            $pct = if ($tot -gt 0) { [math]::Round(($usd / $tot) * 100, 0) } else { 0 }
            $barClr = if ($pct -ge 90) { "#EF4444" } elseif ($pct -ge 75) { "#F59E0B" } else { "#22C55E" }
            if ($pct -ge 90) {
                Add-DiagCard "CRIT" ($(if ($isTR) { "$($drv.DeviceID) Sürücüsü Kritik Derecede Dolu (%$pct)" } else { "Drive $($drv.DeviceID) Critically Full ($pct%)" })) `
                    ($(if ($isTR) { "Boş alan: $fre GB. SSD performansı ve Windows güncellemeleri için en az %15 boş alan bırakın. Gereksiz dosyaları temizlemeniz önerilir." } else { "Only $fre GB free. Keep at least 15% free for SSD speed and updates." }))
                $score -= 10; $critCount++
            } elseif ($pct -ge 80) {
                Add-DiagCard "WARN" ($(if ($isTR) { "$($drv.DeviceID) Sürücüsü Dolmaya Başlıyor (%$pct)" } else { "Drive $($drv.DeviceID) Getting Full ($pct%)" })) `
                    ($(if ($isTR) { "Boş alan: $fre GB / $tot GB." } else { "Free: $fre GB / $tot GB." }))
                $score -= 4; $warnCount++
            }
            $smartTxt = if ($driveSmartMap.ContainsKey($drv.DeviceID)) { $driveSmartMap[$drv.DeviceID] } else { "" }
            $volPart  = if ($drv.VolumeName -and $drv.VolumeName.Trim()) { " $($drv.VolumeName.Trim())" } else { "" }
            Add-VisualBar -Panel $DiskBarsPanel -Label "$($drv.DeviceID)$volPart$smartTxt" -RightText ($(if ($isTR) { "$usd / $tot GB (%$pct • Boş $fre GB)" } else { "$usd / $tot GB ($pct% • Free $fre GB)" })) -Percent $pct -BarColor $barClr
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
            "Auto-start apps ($($uStart.Count)): " + $(if($uStart.Count -gt 0){($uStart -join ", ")}else{"None"}) + "`r`nRunning processes: $($procs.Count) • Free RAM: $freeRamGB GB$bootStr"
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
# UYGULAMA KARTLARI + CANLI ARAMA
# ==============================================================================
$script:AppCheckBoxes = @(); $script:AppCards = @(); $script:InstalledCount = 0
function Update-SelectedCount {
    $selItems = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked })
    $c = $selItems.Count
    $TxtSelectedCount.Text = if ($script:Lang -eq "TR") { "Seçili: $c" } else { "Selected: $c" }
    if ($c -gt 0) {
        $TxtSelectedCount.ToolTip = (@($selItems | ForEach-Object { "• $($_.App.Name)" }) -join "`r`n")
    } else {
        $TxtSelectedCount.ToolTip = $null
    }
}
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
    if ($script:CatAccordions) {
        foreach ($ca in $script:CatAccordions) {
            $dispCat = if ($catMap.ContainsKey($ca.CatKey)) { $catMap[$ca.CatKey] } else { $ca.CatKey }
            $ca.BaseText = "$($ca.Icon)  $dispCat ($($ca.Count))"
            $ca.Label.Text = if ($ca.Open) { "▾  $($ca.BaseText)" } else { "▸  $($ca.BaseText)" }
        }
    }
    foreach ($entry in $script:AppCheckBoxes) {
        if ($entry.Outdated) {
            $outTag = if ($isTR) { "[GÜNCEL DEĞİL]" } else { "[OUTDATED]" }
            $entry.Box.Content = "▲ $($entry.App.Name) $outTag"
            $entry.Box.Foreground = New-Brush "#FBBF24"
            $entry.Box.FontWeight = "SemiBold"
            $entry.Box.IsEnabled = $true
            if ($entry.QuickRemBtn) {
                $entry.QuickRemBtn.Visibility = "Visible"
                $entry.QuickRemBtn.ToolTip = if ($isTR) { "🗑 $($entry.App.Name) uygulamasını tek tıkla PC'den kaldır" } else { "🗑 Uninstall $($entry.App.Name) from PC in 1 click" }
            }
            $entry.Box.ToolTip = if ($isTR) { "$($entry.App.Name) yüklü ama güncel değil! İşaretleyip güncelleyebilir veya yanındaki 🗑 ile kaldırabilirsin." } else { "$($entry.App.Name) is outdated! Check to upgrade or click 🗑 to uninstall." }
        } elseif ($entry.Installed) {
            $entry.Box.Content = "✓ $($entry.App.Name) $instTag"
            $entry.Box.Foreground = New-Brush "#4ADE80"
            $entry.Box.FontWeight = "SemiBold"
            $entry.Box.IsEnabled = $true
            if ($entry.QuickRemBtn) {
                $entry.QuickRemBtn.Visibility = "Visible"
                $entry.QuickRemBtn.ToolTip = if ($isTR) { "🗑 $($entry.App.Name) uygulamasını tek tıkla PC'den kaldır" } else { "🗑 Uninstall $($entry.App.Name) from PC in 1 click" }
            }
            $entry.Box.ToolTip = if ($isTR) { "$($entry.App.Name) PC'de kurulu ($($entry.App.Id)). Yanındaki 🗑 ile tek tıkla kaldırabilir veya işaretleyip toplu kaldırabilirsin." } else { "$($entry.App.Name) is installed ($($entry.App.Id)). Click 🗑 for 1-click removal or check for batch uninstall." }
        } else {
            if ($entry.QuickRemBtn) { $entry.QuickRemBtn.Visibility = "Collapsed" }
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
$script:IconCacheDir = Join-Path $env:TEMP "ASTR_Icons_v3"
if (-not (Test-Path $script:IconCacheDir)) { New-Item -Path $script:IconCacheDir -ItemType Directory -Force | Out-Null }

$script:AppDomainMap = @{
    # Store IDs & Microsoft
    "9NKSQGP7F2NH"                        = "whatsapp.com"
    "9P8LTPGCBZXD"                        = "microsoft.com"
    "abbodi1406.vcredist"                 = "microsoft.com"
    "Microsoft.VisualStudioCode"          = "code.visualstudio.com"
    "Microsoft.VisualStudio.2022.Community" = "visualstudio.microsoft.com"
    "Microsoft.PowerToys"                 = "learn.microsoft.com"
    "Microsoft.WindowsTerminal"           = "microsoft.com"
    "Microsoft.PowerShell"                = "microsoft.com"
    "Microsoft.DotNet.DesktopRuntime.6"   = "dotnet.microsoft.com"
    "Microsoft.DotNet.DesktopRuntime.8"   = "dotnet.microsoft.com"
    "Microsoft.DotNet.DesktopRuntime.9"   = "dotnet.microsoft.com"
    "Microsoft.VCRedist.2015+.x64"        = "microsoft.com"
    "Microsoft.Teams"                     = "teams.microsoft.com"
    "Microsoft.Office"                    = "office.com"
    "Microsoft.OneDrive"                  = "onedrive.live.com"
    "Microsoft.Outlook"                   = "outlook.live.com"

    # Browsers
    "Google.Chrome"                       = "google.com"
    "Google.GoogleDrive"                  = "drive.google.com"
    "Brave.Brave"                         = "brave.com"
    "Mozilla.Firefox"                     = "firefox.com"
    "Mozilla.Thunderbird"                 = "thunderbird.net"
    "TorProject.TorBrowser"               = "torproject.org"
    "Vivaldi.Vivaldi"                     = "vivaldi.com"
    "Opera.Opera"                         = "opera.com"
    "LibreWolf.LibreWolf"                 = "librewolf.net"
    "Zen-Team.Zen-Browser"                = "zen-browser.app"
    "Ablaze.Floorp"                       = "floorp.app"
    "Waterfox.Waterfox"                   = "waterfox.net"
    "MullvadVPN.MullvadBrowser"           = "mullvad.net"

    # Communication
    "Discord.Discord"                     = "discord.com"
    "Telegram.TelegramDesktop"            = "telegram.org"
    "Zoom.Zoom"                           = "zoom.us"
    "SlackTechnologies.Slack"             = "slack.com"
    "OpenWhisperSystems.Signal"           = "signal.org"
    "Element.Element"                     = "element.io"
    "Proton.ProtonMail"                   = "proton.me"
    "Proton.ProtonDrive"                  = "proton.me"
    "Proton.ProtonPass"                   = "proton.me"
    "Betterbird.Betterbird"               = "betterbird.eu"
    "Mumble.Mumble.Client"                = "mumble.info"
    "TeamSpeakSystems.TeamSpeakClient"    = "teamspeak.com"
    "Vencord.Vesktop"                     = "vencord.dev"
    "ChatterinoTeam.Chatterino"           = "chatterino.com"

    # Development
    "Git.Git"                             = "git-scm.com"
    "GitHub.GitHubDesktop"                = "github.com"
    "GitHub.cli"                          = "cli.github.com"
    "Python.Python.3.13"                  = "python.org"
    "OpenJS.NodeJS.LTS"                   = "nodejs.org"
    "Notepad++.Notepad++"                 = "notepad-plus-plus.org"
    "Anthropic.Claude"                    = "claude.ai"
    "Anthropic.ClaudeCode"                = "claude.ai"
    "Anysphere.Cursor"                    = "cursor.com"
    "Docker.DockerDesktop"                = "docker.com"
    "Postman.Postman"                     = "postman.com"
    "dbeaver.dbeaver"                     = "dbeaver.io"
    "SublimeHQ.SublimeText.4"             = "sublimetext.com"
    "Neovim.Neovim"                       = "neovim.io"
    "TimKosse.FileZilla.Client"           = "filezilla-project.org"
    "WinSCP.WinSCP"                       = "winscp.net"
    "PuTTY.PuTTY"                         = "putty.org"
    "WinMerge.WinMerge"                   = "winmerge.org"
    "GoLang.Go"                           = "go.dev"
    "Rustlang.Rustup"                     = "rust-lang.org"
    "Kitware.CMake"                       = "cmake.org"
    "EclipseAdoptium.Temurin.21.JDK"      = "adoptium.net"
    "Amazon.Corretto.17.JDK"              = "aws.amazon.com"
    "ArduinoSA.IDE.stable"                = "arduino.cc"

    # Documents
    "SumatraPDF.SumatraPDF"               = "sumatrapdfreader.org"
    "Adobe.Acrobat.Reader.64-bit"         = "adobe.com"
    "Obsidian.Obsidian"                   = "obsidian.md"
    "ONLYOFFICE.DesktopEditors"           = "onlyoffice.com"
    "TheDocumentFoundation.LibreOffice"   = "libreoffice.org"
    "Foxit.FoxitReader"                   = "foxit.com"
    "geeksoftwareGmbH.PDF24Creator"       = "tools.pdf24.org"
    "PDFgear.PDFgear"                     = "pdfgear.com"
    "JGraph.Draw"                         = "app.diagrams.net"
    "Joplin.Joplin"                       = "joplinapp.org"
    "DigitalScholar.Zotero"               = "zotero.org"
    "Automattic.Simplenote"               = "simplenote.com"

    # Gaming
    "Valve.Steam"                         = "steampowered.com"
    "EpicGames.EpicGamesLauncher"         = "epicgames.com"
    "Ubisoft.Connect"                     = "ubisoft.com"
    "ElectronicArts.EADesktop"            = "ea.com"
    "Blizzard.BattleNet"                  = "battle.net"
    "Playnite.Playnite"                   = "playnite.link"
    "Guru3D.Afterburner"                  = "msi.com"
    "Guru3D.RTSS"                         = "guru3d.com"
    "Rem0o.FanControl"                    = "getfancontrol.com"
    "GOG.Galaxy"                          = "gog.com"
    "HeroicGamesLauncher.HeroicGamesLauncher" = "heroicgameslauncher.com"
    "ItchIo.Itch"                         = "itch.io"
    "Overwolf.CurseForge"                 = "curseforge.com"
    "Modrinth.ModrinthApp"                = "modrinth.com"
    "PrismLauncher.PrismLauncher"         = "prismlauncher.org"
    "Nvidia.GeForceNow"                   = "nvidia.com"
    "Roblox.Roblox"                       = "roblox.com"

    # Multimedia
    "VideoLAN.VLC"                        = "videolan.org"
    "ShareX.ShareX"                       = "getsharex.com"
    "File-New-Project.EarTrumpet"         = "eartrumpet.app"
    "clsid2.mpc-hc"                       = "github.com"
    "OBSProject.OBSStudio"                = "obsproject.com"
    "CodecGuide.K-LiteCodecPack.Standard" = "codecguide.com"
    "Audacity.Audacity"                   = "audacityteam.org"
    "HandBrake.HandBrake"                 = "handbrake.fr"
    "GIMP.GIMP.3"                         = "gimp.org"
    "dotPDN.PaintDotNet"                  = "getpaint.net"
    "BlenderFoundation.Blender"           = "blender.org"
    "Inkscape.Inkscape"                   = "inkscape.org"
    "KDE.Krita"                           = "krita.org"
    "KDE.Kdenlive"                        = "kdenlive.org"
    "Spotify.Spotify"                     = "spotify.com"
    "AIMP.AIMP"                           = "aimp.ru"
    "PeterPawlowski.foobar2000"           = "foobar2000.org"
    "MusicBee.MusicBee"                   = "getmusicbee.com"
    "IrfanSkiljan.IrfanView"              = "irfanview.com"
    "Greenshot.Greenshot"                 = "getgreenshot.org"
    "DuongDieuPhap.ImageGlass"            = "imageglass.org"
    "Meltytech.Shotcut"                   = "shotcut.org"
    "shinchiro.mpv"                       = "mpv.io"
    "nomacs.nomacs"                       = "nomacs.org"
    "Streamlabs.Streamlabs"               = "streamlabs.com"
    "Elgato.StreamDeck"                   = "elgato.com"
    "Elgato.CameraHub"                    = "elgato.com"
    "VB-Audio.Voicemeeter"                = "vb-audio.com"
    "VB-Audio.Voicemeeter.Banana"         = "vb-audio.com"
    "Gyan.FFmpeg"                         = "ffmpeg.org"

    # Pro Tools & Hardware
    "REALiX.HWiNFO"                       = "hwinfo.com"
    "CPUID.HWMonitor"                     = "cpuid.com"
    "CPUID.CPU-Z"                         = "cpuid.com"
    "Wagnardsoft.DisplayDriverUninstaller"= "wagnardsoft.com"
    "OCBase.OCCT.Personal"                = "ocbase.com"
    "Rufus.Rufus"                         = "rufus.ie"
    "RaspberryPiFoundation.RaspberryPiImager" = "raspberrypi.com"
    "Henry++.simplewall"                  = "henrypp.org"
    "OO-Software.ShutUp10"                = "oo-software.com"
    "AntibodySoftware.WizTree"            = "diskanalyzer.com"
    "WiresharkFoundation.Wireshark"       = "wireshark.org"
    "Insecure.Nmap"                       = "nmap.org"
    "Tailscale.Tailscale"                 = "tailscale.com"
    "WireGuard.WireGuard"                 = "wireguard.com"
    "Balena.Etcher"                       = "etcher.balena.io"
    "Oracle.VirtualBox"                   = "virtualbox.org"
    "Malwarebytes.Malwarebytes"           = "malwarebytes.com"
    "TechPowerUp.GPU-Z"                   = "techpowerup.com"
    "TechPowerUp.NVCleanstall"            = "techpowerup.com"
    "Ventoy.Ventoy"                       = "ventoy.net"
    "Syncthing.Syncthing"                 = "syncthing.net"
    "hluk.CopyQ"                          = "hluk.github.io"
    "BleachBit.BleachBit"                 = "bleachbit.org"
    "AutoHotkey.AutoHotkey"               = "autohotkey.com"
    "Espanso.Espanso"                     = "espanso.org"
    "glzr-io.glazewm"                     = "github.com"
    "Cryptomator.Cryptomator"             = "cryptomator.org"
    "Ollama.Ollama"                       = "ollama.com"
    "ElementLabs.LMStudio"                = "lmstudio.ai"
    "VSCodium.VSCodium"                   = "vscodium.com"
    "Bruno.Bruno"                         = "usebruno.com"
    "DevToys-app.DevToys"                 = "devtoys.app"
    "JanDeDobbeleer.OhMyPosh"             = "ohmyposh.dev"
    "Alacritty.Alacritty"                 = "alacritty.org"
    "JesseDuffield.lazygit"               = "github.com"
    "BurntSushi.ripgrep.MSVC"             = "github.com"
    "junegunn.fzf"                        = "github.com"
    "sharkdp.bat"                         = "github.com"
    "yt-dlp.yt-dlp"                       = "github.com"
    "Upscayl.Upscayl"                     = "upscayl.org"
    "ch.LosslessCut"                      = "mifi.no"
    "Flameshot.Flameshot"                 = "flameshot.org"
    "darktable.darktable"                 = "darktable.org"
    "LizardByte.Sunshine"                 = "app.lizardbyte.dev"
    "MoonlightGameStreamingProject.Moonlight" = "moonlight-stream.org"
    "Libretro.RetroArch"                  = "retroarch.com"
    "LibreHardwareMonitor.LibreHardwareMonitor" = "github.com"
    "Safing.Portmaster"                   = "safing.io"
    "AppFlowy.AppFlowy"                   = "appflowy.io"
    "Logseq.Logseq"                       = "logseq.com"
    "RamenSoftware.Windhawk"              = "windhawk.net"
    "MicaForEveryone.MicaForEveryone"     = "github.com"
    "QL-Win.QuickLook"                    = "github.com"
    "emoacht.Monitorian"                  = "github.com"
    "xanderfrangos.twinkletray"           = "twinkletray.com"
    "Rclone.Rclone"                       = "rclone.org"
    "Nilesoft.Shell"                      = "nilesoft.org"
    "wez.wezterm"                         = "wezfurlong.org"
    "Helix.Helix"                         = "helix-editor.com"
    "HeidiSQL.HeidiSQL"                   = "heidisql.com"
    "Insomnia.Insomnia"                   = "insomnia.rest"
    "JesseDuffield.Lazydocker"            = "github.com"
    "sharkdp.fd"                          = "github.com"
    "ajeetdsouza.zoxide"                  = "github.com"
    "eza-community.eza"                   = "eza.rocks"
    "astral-sh.uv"                        = "docs.astral.sh"
    "Jan.Jan"                             = "jan.ai"
    "NickeManarin.ScreenToGif"            = "screentogif.com"
    "PaulPacifico.ShutterEncoder"         = "shutterencoder.com"
    "KRTirtho.Spotube"                    = "spotube.krtirtho.dev"
    "calibre.calibre"                     = "calibre-ebook.com"
    "Proton.ProtonVPN"                    = "protonvpn.com"
    "MullvadVPN.MullvadVPN"               = "mullvad.net"
    "GlassWire.GlassWire"                 = "glasswire.com"
    "LocktimeSoftware.NetLimiter"         = "netlimiter.com"
    "FinalWire.AIDA64.Extreme"            = "aida64.com"
    "OpenRGB.OpenRGB"                     = "openrgb.org"
    "WhirlwindFX.SignalRGB"               = "signalrgb.com"
    "Logitech.GHUB"                       = "logitechg.com"
    "Corsair.iCUE.5"                      = "corsair.com"
    "SteelSeries.GG"                      = "steelseries.com"
    "seerge.g-helper"                     = "github.com"
    "Bitsum.ProcessLasso"                 = "bitsum.com"

    # Utilities
    "7zip.7zip"                           = "7-zip.org"
    "RARLab.WinRAR"                       = "win-rar.com"
    "M2Team.NanaZip"                      = "github.com"
    "voidtools.Everything"                = "voidtools.com"
    "Bitwarden.Bitwarden"                 = "bitwarden.com"
    "LocalSend.LocalSend"                 = "localsend.org"
    "RevoUninstaller.RevoUninstaller"     = "revouninstaller.com"
    "Cloudflare.Warp"                     = "one.one.one.one"
    "CrystalDewWorld.CrystalDiskMark"     = "crystalmark.info"
    "CrystalDewWorld.CrystalDiskInfo"     = "crystalmark.info"
    "AnyDesk.AnyDesk"                     = "anydesk.com"
    "Flow-Launcher.Flow-Launcher"         = "flowlauncher.com"
    "qBittorrent.qBittorrent"             = "qbittorrent.org"
    "Devolutions.UniGetUI"                = "marticliment.com"
    "Klocman.BulkCrapUninstaller"         = "bcuninstaller.com"
    "KeePassXCTeam.KeePassXC"             = "keepassxc.org"
    "Giorgiotani.Peazip"                  = "peazip.github.io"
    "CodeSector.TeraCopy"                 = "codesector.com"
    "JAMSoftware.TreeSize.Free"           = "jam-software.com"
    "WinDirStat.WinDirStat"               = "windirstat.net"
    "Open-Shell.Open-Shell-Menu"          = "open-shell.github.io"
    "Parsec.Parsec"                       = "parsec.app"
    "CharlesMilette.TranslucentTB"        = "github.com"
    "Dropbox.Dropbox"                     = "dropbox.com"
    "AgileBits.1Password"                 = "1password.com"
    "DominikReichl.KeePass"               = "keepass.info"
    "TeamViewer.TeamViewer"               = "teamviewer.com"
    "RustDesk.RustDesk"                   = "rustdesk.com"
    "LIGHTNINGUK.ImgBurn"                 = "imgburn.com"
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
            $wc.Headers.Add("User-Agent","ASTR-WinUtil/34")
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
    $missing = @()
    foreach ($e in $script:AppCheckBoxes) {
        $safeId = ($e.App.Id -replace '[^A-Za-z0-9_.-]', '_')
        $cPath = Join-Path $script:IconCacheDir "$safeId.png"
        if (-not (Test-Path $cPath)) {
            $dom = Infer-AppDomain $e.App.Id
            if ($dom) { $missing += @{ Domain = $dom; Path = $cPath } }
        }
    }

    # 16-is parcacikli paralel indirme (ilk acilis ~45sn -> ~2-3sn!)
    if ($missing.Count -gt 0) {
        $showOv = ($missing.Count -gt 5)
        if ($showOv) {
            Show-BusyOverlay -Title ($(if ($isTR) { "Uygulama simgeleri hızla indiriliyor (16 kanal)..." } else { "Downloading app icons in parallel (16 threads)..." })) -Detail ($(if ($isTR) { "İlk açılışta simgeler paralel önbelleğe alınıyor. Sonraki açılışlar anlık olacak." } else { "Caching icons in parallel. Future opens will be instant." })) -Total $missing.Count
        }
        try {
            $pool = [runspacefactory]::CreateRunspacePool(1, 16)
            $pool.Open()
            $jobs = New-Object System.Collections.Generic.List[object]
            foreach ($m in $missing) {
                $ps = [powershell]::Create()
                $ps.RunspacePool = $pool
                [void]$ps.AddScript({
                    param($dom, $outPath)
                    try {
                        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                        $req = [System.Net.HttpWebRequest]::Create("https://www.google.com/s2/favicons?sz=128&domain=$dom")
                        $req.Timeout = 2500
                        $req.ReadWriteTimeout = 2500
                        $req.UserAgent = "ASTR-WinUtil/34"
                        $resp = $req.GetResponse()
                        $st = $resp.GetResponseStream()
                        $fs = [System.IO.File]::Create($outPath)
                        $st.CopyTo($fs)
                        $fs.Close(); $st.Close(); $resp.Close()
                    } catch {}
                }).AddArgument($m.Domain).AddArgument($m.Path)
                $jobs.Add(@{ PS = $ps; AR = $ps.BeginInvoke() })
            }
            $totM = $jobs.Count
            while ($true) {
                if ($script:CancelInstall) { break }
                $done = 0
                foreach ($j in $jobs) { if ($j.AR.IsCompleted) { $done++ } }
                if ($showOv) {
                    $pct = [int][math]::Round(($done / $totM) * 100, 0)
                    $BarBusyProgress.IsIndeterminate = $false
                    $BarBusyProgress.Value = $pct
                    $TxtBusyPct.Text = "$done / $totM (%$pct)"
                }
                Update-UI
                if ($done -ge $totM) { break }
                Start-Sleep -Milliseconds 40
            }
            foreach ($j in $jobs) {
                try { if ($j.AR.IsCompleted) { [void]$j.PS.EndInvoke($j.AR) } else { $j.PS.Stop() } } catch {}
                $j.PS.Dispose()
            }
            $pool.Close(); $pool.Dispose()
        } catch {}
        if ($showOv) { Hide-BusyOverlay }
    }

    # Onbellekteki tum ikonlari aninda WPF kartlarina bagla
    foreach ($e in $script:AppCheckBoxes) {
        if (-not $e.IconSlot) { continue }
        $safeId = ($e.App.Id -replace '[^A-Za-z0-9_.-]', '_')
        $cPath = Join-Path $script:IconCacheDir "$safeId.png"
        $loadedReal = $false
        if ((Test-Path $cPath) -and ((Get-Item $cPath).Length -gt 320)) {
            try {
                $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
                $bmp.BeginInit()
                $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
                $bmp.UriSource = New-Object System.Uri($cPath)
                $bmp.EndInit()
                $bmp.Freeze()
                if ($bmp.PixelWidth -ge 20) {
                    $img = New-Object System.Windows.Controls.Image
                    $img.Width = 22; $img.Height = 22
                    $img.Stretch = [System.Windows.Media.Stretch]::Uniform
                    $img.SnapsToDevicePixels = $true
                    [System.Windows.Media.RenderOptions]::SetBitmapScalingMode($img, [System.Windows.Media.BitmapScalingMode]::HighQuality)
                    $e.IconSlot.Background = New-Brush "#F1F5F9"
                    $e.IconSlot.CornerRadius = New-Object System.Windows.CornerRadius(6)
                    $e.IconSlot.Padding = New-Object System.Windows.Thickness(2)
                    $e.IconSlot.Child = $img
                    $img.Source = $bmp
                    $loadedReal = $true
                }
            } catch {}
        }
        if (-not $loadedReal) {
            $init = ($e.App.Name -replace '[^A-Za-z0-9]', '')
            $ltr  = if ($init.Length -ge 2) { $init.Substring(0,2).ToUpper() } elseif ($init.Length -eq 1) { $init.ToUpper() } else { "AP" }
            $tb = New-Object System.Windows.Controls.TextBlock
            $tb.Text = $ltr; $tb.FontSize = 10.5; $tb.FontWeight = "Bold"; $tb.Foreground = New-Brush "#FFFFFF"
            $tb.HorizontalAlignment = "Center"; $tb.VerticalAlignment = "Center"
            $e.IconSlot.Background = New-Brush "#263147"
            $e.IconSlot.CornerRadius = New-Object System.Windows.CornerRadius(6)
            $e.IconSlot.Child = $tb
        }
    }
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
    $hdrBtn.Padding = "4,3,4,6"; $hdrBtn.Cursor = "Hand"
    $hdrTplXaml = '<ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" TargetType="Button"><Border Name="bd" Background="Transparent" CornerRadius="6" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Background" Value="#1B2230"/></Trigger></ControlTemplate.Triggers></ControlTemplate>'
    $hdrBtn.Template = [Windows.Markup.XamlReader]::Parse($hdrTplXaml)
    $t = New-Object System.Windows.Controls.TextBlock
    $catApps = @($script:AppCatalog | Where-Object { $_.Category -eq $cat })
    $t.Text = "▾  $ico  $cat ($($catApps.Count))"; $t.FontSize = 13; $t.FontWeight = "Bold"; $t.Foreground = "#F1F5F9"
    $hdrBtn.Content = $t
    [void]$stack.Children.Add($hdrBtn)

    $tileWrap = New-Object System.Windows.Controls.WrapPanel
    $tileWrap.Orientation = "Horizontal"
    $hdrBtn.Tag = @{ Wrap = $tileWrap; Label = $t; Icon = $ico; CatKey = $cat; Count = $catApps.Count; BaseText = "$ico  $cat ($($catApps.Count))"; Open = $true }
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
        $qRemBtn = New-Object System.Windows.Controls.Button
        $qRemBtn.Content = "🗑"; $qRemBtn.FontSize = 10.5; $qRemBtn.Padding = "5,1"; $qRemBtn.Margin = "7,0,0,0"
        $qRemBtn.Background = New-Brush "#2A1215"; $qRemBtn.Foreground = New-Brush "#FCA5A5"
        $qRemBtn.BorderBrush = New-Brush "#7F1D1D"; $qRemBtn.BorderThickness = "1"; $qRemBtn.Cursor = "Hand"
        $qRemBtn.Visibility = "Collapsed"; $qRemBtn.VerticalAlignment = "Center"
        $qRemBtn.Tag = $app
        $qRemBtn.Add_Click({
            $aObj = $this.Tag
            foreach ($x in $script:AppCheckBoxes) { $x.Box.IsChecked = ($x.App.Id -eq $aObj.Id) }
            Update-SelectedCount
            $BtnUninstallApps.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        })
        [void]$row.Children.Add($iconSlot)
        [void]$row.Children.Add($cb)
        [void]$row.Children.Add($qRemBtn)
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
        $miWeb = New-Object System.Windows.Controls.MenuItem
        $miWeb.Header = "🌐 Resmi Sitesini Aç ($($app.Name))"
        $miWeb.Tag = $app
        $miWeb.Add_Click({
            $aObj = $this.Tag
            $dom = Get-AppDomain $aObj.Id
            $url = if ($dom -and $dom -ne "github.com") { "https://$dom" } else { "https://winstall.app/apps/$($aObj.Id)" }
            try { Start-Process $url; Write-Log "Opened website: $url" "INFO" } catch {}
        })
        [void]$cm.Items.Add($miInst); [void]$cm.Items.Add($miRem); [void]$cm.Items.Add($miWeb)
        $tile.ContextMenu = $cm
        $tile.Child = $row
        [void]$tileWrap.Children.Add($tile)
        $entry = @{ Box = $cb; Tile = $tile; IconSlot = $iconSlot; QuickRemBtn = $qRemBtn; App = $app; Installed = $false; Outdated = $false }
        $script:AppCheckBoxes += $entry; $ce += $entry
    }
    [void]$stack.Children.Add($tileWrap)
    $card.Child = $stack; [void]$AppsWrapPanel.Children.Add($card)
    $script:AppCards += @{ Card = $card; Entries = $ce; Header = $t; CatKey = $cat }
}

function Update-AppListVisibility {
    $q = $TxtAppSearch.Text.Trim().ToLower()
    $st = $script:CurrentAppStatusFilter
    $cnt = 0
    foreach ($c in $script:AppCards) {
        $any = $false
        foreach ($e in $c.Entries) {
            $mSearch = [string]::IsNullOrEmpty($q) -or $e.App.Name.ToLower().Contains($q) -or $e.App.Id.ToLower().Contains($q) -or $e.App.Category.ToLower().Contains($q)
            $mStatus = switch ($st) {
                "Installed"    { [bool]$e.Installed }
                "Outdated"     { [bool]$e.Outdated }
                "NotInstalled" { -not [bool]$e.Installed }
                default        { $true }
            }
            $show = ($mSearch -and $mStatus)
            $e.Box.Visibility = if ($show) { "Visible" } else { "Collapsed" }; if ($e.Tile) { $e.Tile.Visibility = $e.Box.Visibility }
            if ($show) { $any = $true; $cnt++ }
        }
        $c.Card.Visibility = if ($any) { "Visible" } else { "Collapsed" }
    }
    return $cnt
}
$TxtAppSearch.Add_TextChanged({ [void](Update-AppListVisibility) })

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

$script:AppScanDone = $false
function Get-InstalledAppInventory {
    # 3 kaynak (Registry + AppX + paralel WinGet list & upgrade) arka planda UI dondurmadan taranir
    $psInv = [powershell]::Create()
    [void]$psInv.AddScript({
        $regNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $regPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )
        foreach ($rp in $regPaths) {
            try {
                foreach ($it in (Get-ItemProperty -Path $rp -ErrorAction SilentlyContinue)) {
                    if ($it.DisplayName -and $it.DisplayName.Trim().Length -ge 2) {
                        [void]$regNames.Add($it.DisplayName.Trim())
                    }
                }
            } catch {}
        }

        $appxNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        try {
            foreach ($px in (Get-AppxPackage -ErrorAction SilentlyContinue)) {
                if ($px.Name) { [void]$appxNames.Add($px.Name) }
            }
        } catch {}

        $ansiRe = '\x1b\[[0-9;]*[A-Za-z]'
        $wingetListLines = @()
        $wingetUpdLines  = @()
        $wgExePath = $null
        $wgCmd = Get-Command winget -ErrorAction SilentlyContinue
        if ($wgCmd -and $wgCmd.Source) { $wgExePath = $wgCmd.Source }
        elseif (Test-Path "$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe") { $wgExePath = "$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe" }
        else {
            try {
                $wa = Get-ChildItem -Path "$env:ProgramFiles\WindowsApps" -Directory -Filter "Microsoft.DesktopAppInstaller_*__8wekyb3d8bbwe" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
                if ($wa -and (Test-Path (Join-Path $wa.FullName "winget.exe"))) { $wgExePath = Join-Path $wa.FullName "winget.exe" }
            } catch {}
        }
        if ($wgExePath) {
            # WinGet list ve upgrade eszamanli (paralel) calisir -> tarama suresi yariya iner
            $p1 = New-Object System.Diagnostics.Process
            $p1.StartInfo.FileName = $wgExePath
            $p1.StartInfo.Arguments = "list --accept-source-agreements"
            $p1.StartInfo.RedirectStandardOutput = $true
            $p1.StartInfo.UseShellExecute = $false
            $p1.StartInfo.CreateNoWindow = $true
            $p1.StartInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8

            $p2 = New-Object System.Diagnostics.Process
            $p2.StartInfo.FileName = $wgExePath
            $p2.StartInfo.Arguments = "upgrade --source winget --accept-source-agreements"
            $p2.StartInfo.RedirectStandardOutput = $true
            $p2.StartInfo.UseShellExecute = $false
            $p2.StartInfo.CreateNoWindow = $true
            $p2.StartInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8

            try {
                [void]$p1.Start(); [void]$p2.Start()
                $t1 = $p1.StandardOutput.ReadToEndAsync()
                $t2 = $p2.StandardOutput.ReadToEndAsync()
                [void]$p1.WaitForExit(25000)
                [void]$p2.WaitForExit(25000)
                if (-not $p1.HasExited) { try { $p1.Kill() } catch {} }
                if (-not $p2.HasExited) { try { $p2.Kill() } catch {} }

                $rawList = ""
                try { if ($t1.Wait(2000)) { $rawList = $t1.Result } } catch {}
                $afterSep = $false
                foreach ($ln in ($rawList -split "`r?`n")) {
                    $clean = ($ln -replace $ansiRe, '').Trim()
                    if (-not $clean) { continue }
                    if ($clean -match '^-{5,}') { $afterSep = $true; continue }
                    if ($afterSep) { $wingetListLines += $clean }
                }
                $rawUpd = ""
                try { if ($t2.Wait(2000)) { $rawUpd = $t2.Result } } catch {}
                $afterSep = $false
                foreach ($ln in ($rawUpd -split "`r?`n")) {
                    $clean = ($ln -replace $ansiRe, '').Trim()
                    if (-not $clean) { continue }
                    if ($clean -match '^-{5,}') { $afterSep = $true; continue }
                    if ($afterSep -and $clean -notmatch 'upgrades? available|yükseltme mevcut|paket bulunamadı|no installed package') {
                        $wingetUpdLines += $clean
                    }
                }
            } catch {}
            finally {
                try { $p1.Dispose() } catch {}
                try { $p2.Dispose() } catch {}
            }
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
    })
    $arInv = $psInv.BeginInvoke()
    while (-not $arInv.IsCompleted) { Update-UI; Start-Sleep -Milliseconds 40 }
    $res = $psInv.EndInvoke($arInv)[0]
    $psInv.Dispose()
    $script:AppScanDone = $true
    return $res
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
    "9NKSQGP7F2NH"                     = @("whatsapp")
    "9P8LTPGCBZXD"                     = @("wintoys")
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
    $NavInstall.Content = if ($isTR) { "📦  Uygulama Kur / Kaldır" } else { "📦  Install / Uninstall" }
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

    $BtnRunShutUp10.Content = if ($isTR) { "Tam O&O ShutUp10++ Aç/Kur" } else { "Launch / Install OOSU10++" }

    $LegInstalled.Content = if ($isTR) { "● Yüklü (Yeşil)" } else { "● Installed (Green)" }

    $LegNotInstalled.Content = if ($isTR) { "○ Yüklü Değil" } else { "○ Not Installed" }
    $LblSearch.Text = if ($isTR) { "Ara:" } else { "Search:" }
    $BtnScanInstalled.Content = if ($isTR) { "Yüklü Durumu Tara" } else { "Scan Installed" }

    $BtnSelectAllApps.Content = if ($isTR) { "Tümünü Seç" } else { "Select All" }
    $BtnClearApps.Content = if ($isTR) { "Temizle" } else { "Clear" }
    $BtnUpgradeAllApps.Content = if ($isTR) { "Tümünü Güncelle" } else { "Upgrade All" }
    $BtnInstallApps.Content = if ($isTR) { "Seçilenleri Kur / Güncelle" } else { "Install / Upgrade Selected" }

    $BtnFormatWizard.Content = if ($isTR) { "🚀 Format Sihirbazı" } else { "🚀 Post-Format Wizard" }
    $BtnAppliedChanges.Content = if ($isTR) { "📋 Değişiklikler / Geri Al" } else { "📋 Applied Changes / Undo" }
    $BtnDryRunTweaks.Content = if ($isTR) { "👁 Önizle (Dry-Run)" } else { "👁 Preview (Dry-Run)" }
    $BtnTaskCleaner.Content = if ($isTR) { "⏱ Görev Temizleyici" } else { "⏱ Task Scheduler Cleaner" }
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
    $BtnEcoAI.Content = if ($isTR) { "AI" } else { "AI" }
    $BtnCustomWinget.Content = if ($isTR) { "+ Özel ID" } else { "+ Custom ID" }
    $BtnExportImportApps.Content = if ($isTR) { "📤 PC Aktar" } else { "📤 PC Transfer" }
    $BtnRetryFailed.Content = if ($isTR) { "Başarısızları Tekrar Dene" } else { "Retry Failed" }
    $BtnCloseProgress.Content = if ($isTR) { "✓ Kapat" } else { "✓ Close" }
    $BtnWifiPasswords.Content = if ($isTR) { "📶 Kayıtlı Wi-Fi Şifreleri" } else { "📶 Saved Wi-Fi Passwords" }
    $BtnFixIconsTime.Content = if ($isTR) { "İkon Önbelleği & Saat Eşitle" } else { "Rebuild Icon Cache & Sync Time" }
    Update-UndoCountLabel
    $BtnToggleAllCats.Content = if ($script:AllCatsOpen) { if ($isTR) { "▾ Daralt" } else { "▾ Collapse" } } else { if ($isTR) { "▸ Genişlet" } else { "▸ Expand" } }
    $BtnRestartExplorer2.Content = if ($isTR) { "Masaüstü Arayüzünü Yenile (explorer.exe)" } else { "Refresh Desktop UI (explorer.exe)" }
    $LblLogTitle.Text = if ($isTR) { "Canlı İşlem Günlüğü" } else { "Live Activity Log" }
    $BtnClearLog.Content = if ($isTR) { "Temizle" } else { "Clear" }
    $BtnToggleLog.Content = if ($script:LogCollapsed) { if ($isTR) { "Genişlet ▲" } else { "Expand ▲" } } else { if ($isTR) { "Daralt ▼" } else { "Collapse ▼" } }
    $BtnExportReport.Content = if ($isTR) { "📄 Rapor Kaydet" } else { "📄 Save Report" }
    $BtnUninstallApps.Content = if ($isTR) { "🗑 Seçilenleri PC'den Kaldır" } else { "🗑 Uninstall Selected from PC" }
    $BtnAllUninstaller.Content = if ($isTR) { "🗑 PC'den Kaldır (Tümü)" } else { "🗑 PC Uninstaller (All)" }
    $BtnGamePing.Content = if ($isTR) { "🎮 Oyun Ping" } else { "🎮 Game Ping" }

    foreach ($k in $script:TweakMeta.Keys) {
        $cb = Get-Variable -Name $k -ValueOnly -ErrorAction SilentlyContinue
        if ($cb) { $cb.ToolTip = if ($isTR) { $script:TweakMeta[$k].TR } else { $script:TweakMeta[$k].EN } }
    }
    # --- EKOSİSTEMLER & UYGULAMA KUR ---
    $LblEcoTitle.Text = if ($isTR) { "Ekosistem:" } else { "Ecosystem:" }
    $BtnEcoAll.Content = if ($isTR) { "Tümü" } else { "All" }
    $BtnEcoGaming.Content = if ($isTR) { "Oyun & Yayıncı" } else { "Gaming & Streaming" }
    $BtnEcoGitHub.Content = if ($isTR) { "GitHub Yıldızları" } else { "GitHub Stars" }
    $BtnFixStore.Content = if ($isTR) { "MS Store Onar" } else { "MS Store Fix" }
    $BtnDrvAmd.Content = if ($isTR) { "AMD Sürücü" } else { "AMD Drivers" }
    $BtnDrvNvidia.Content = if ($isTR) { "NVIDIA Sürücü" } else { "NVIDIA Drivers" }
    $BtnDrvIntel.Content = if ($isTR) { "Intel Sürücü" } else { "Intel Drivers" }
    $BtnRunShutUp10.Content = if ($isTR) { "O&O ShutUp10++ İndir ve Başlat" } else { "Download & Launch O&O ShutUp10++" }
    $BtnOpenShutUpSite.Content = if ($isTR) { "Resmi Web Sitesini Aç" } else { "Open Official Website" }
    $LblPrivHubBadge.Text = if ($isTR) { "Resmi Taşınabilir Sürüm (346 Ayar)" } else { "Official Portable Edition (346 Settings)" }
    $LblPrivHubTitle.Text = if ($isTR) { "Windows Gizlilik ve Telemetri Yönetimi" } else { "Windows Privacy & Telemetry Manager" }
    $BtnEcoGpu.Content = "DDU"

    # --- AYARLAR & TERCİHLER (TAM TR / EN) ---
    $LblEssential.Text = if ($isTR) { "🚀 Hız, Bakım & Oyun" } else { "🚀 Speed, Maintenance & Gaming" }
    $SubEssential.Text = if ($isTR) { "Bilgisayarı hızlandırır, oyun gecikmesini azaltır." } else { "Speeds up Windows and reduces gaming latency." }
    $TwRestorePoint.Content = if ($isTR) { "● Önce Sistem Geri Yükleme Noktası Al" } else { "● Create System Restore Point First" }
    $TwTempFiles.Content = if ($isTR) { "● Geçici Dosyaları Temizle (>1 gün)" } else { "● Clean Temporary Files (>1 day)" }
    $TwDiskCleanup.Content = if ($isTR) { "● Disk Temizleme Aç (cleanmgr)" } else { "● Open Disk Cleanup (cleanmgr)" }
    $TwEndTaskRightClick.Content = if ($isTR) { "● Görev Çubuğu Sağ Tık 'Görevi Sonlandır'" } else { "● Taskbar Right-Click 'End Task'" }
    $TwFolderDiscovery.Content = if ($isTR) { "● Otomatik Klasör Tipi Keşfini Kapat" } else { "● Disable Auto Folder Discovery" }
    $DbExplorerHome.Content = if ($isTR) { "● Gezgin 'Bu Bilgisayar' ile Açılsın" } else { "● Open Explorer to 'This PC'" }
    $TwClassicRightClick.Content = if ($isTR) { "● Klasik Sağ Tık Menüsü (Win10)" } else { "● Classic Right-Click Menu (Win10)" }
    $TwSearchIndexing.Content = if ($isTR) { "■ Windows Arama Dizinlemeyi Kapat (WSearch)" } else { "■ Disable Windows Search Indexing (WSearch)" }

    $LblPrefs.Text = if ($isTR) { "🎨 Windows 11 Görünüm & Konfor" } else { "🎨 Windows 11 Look & Feel" }
    $SubPrefs.Text = if ($isTR) { "Masaüstü, görev çubuğu, fare ve güç planı ayarları." } else { "Desktop, taskbar, mouse, and power plan preferences." }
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
    $LblPower.Text = if ($isTR) { "⚡ Güç & Performans Planı" } else { "⚡ Power & Performance Plan" }
    $BtnUltimateEnable.Content = if ($isTR) { "🚀 Nihai Performans Planını Aç" } else { "🚀 Enable Ultimate Performance" }
    $BtnUltimateDisable.Content = if ($isTR) { "⚖ Dengeli Plana Geri Dön" } else { "⚖ Switch Back to Balanced" }

    # --- YAPILANDIRMA, ONARIM & KLASİK PANELLER (TAM TR / EN) ---
    $LblBenchTitle.Text = if ($isTR) { "PC Performans Testi & Puanı" } else { "PC Performance Benchmark & Score" }
    $BtnRunBenchmark.Content = if ($isTR) { "⚡ Testi Başlat" } else { "⚡ Run Benchmark" }
    if ($TxtBenchScore.Text -eq "— / 10.000") {
        $TxtBenchDetail.Text = if ($isTR) { "CPU, RAM ve Disk hızını test ederek bilgisayarınıza genel performans puanı verir (3-5 sn)." } else { "Tests CPU, RAM, and Disk throughput to give your PC an overall performance score (3-5 s)." }
    }
    $LblSpeedTitle.Text = if ($isTR) { "İnternet Hız Testi (Speedtest)" } else { "Internet Speed Test (Speedtest)" }
    $TxtSpeedSub.Text = if ($isTR) { "Ookla Speedtest CLI (yüklüyse) veya Cloudflare üzerinden anlık hız ve ping ölçer." } else { "Measures live speed & ping via Ookla Speedtest CLI (if installed) or Cloudflare." }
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
    $LblServicesTitle.Text = if ($isTR) { "⚙ Arka Plan Servislerini Hafiflet" } else { "⚙ Lighten Background Services" }
    $SubServices.Text = if ($isTR) { "Kullanılmayan Windows servislerini güvenle durdurur." } else { "Safely stops unused background Windows services." }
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
    $BtnThemeCycle.Content = Get-ThemeButtonLabel; if ($script:SettingsFile) { Save-UserSettings }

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
    $SvcDiagTrack.Content      = if ($isTR) { "● Telemetri & Veri Toplamayı Kapat" } else { "● Disable Telemetry & Data Collection" }
    $SvcWapPush.Content        = if ($isTR) { "● Telemetri İletişim Servisini Kapat (WAP)" } else { "● Disable Telemetry Push Service (WAP)" }
    $SvcSysMain.Content        = if ($isTR) { "● SysMain'i Kapat (Hızlı NVMe SSD İçin)" } else { "● Disable SysMain (Best for NVMe SSDs)" }
    $TwSearchIndexing.Content  = if ($isTR) { "● Sürekli Disk İndekslemeyi Kapat (WSearch)" } else { "● Disable Constant Disk Indexing (WSearch)" }
    $SvcWerSvc.Content         = if ($isTR) { "● Microsoft Hata Raporlamayı Kapat" } else { "● Disable Windows Error Reporting" }
    $SvcMapsBroker.Content     = if ($isTR) { "● Çevrimdışı Harita Servisini Kapat" } else { "● Disable Offline Maps Service" }
    $SvcRetailDemo.Content     = if ($isTR) { "● Mağaza Tanıtım (Demo) Modunu Kapat" } else { "● Disable Store Retail Demo Service" }
    $SvcRemoteRegistry.Content = if ($isTR) { "● Uzaktan Kayıt Defteri Erişimini Kapat" } else { "● Disable Remote Registry Access" }
    $SvcLfsvc.Content          = if ($isTR) { "● Konum Takibi Servisini Kapat" } else { "● Disable Location Tracking Service" }
    $SvcSpooler.Content        = if ($isTR) { "▲ Yazıcı Servisini Kapat (Yazıcın yoksa)" } else { "▲ Disable Print Spooler (If no printer)" }
    $SvcWbioSrvc.Content       = if ($isTR) { "▲ Parmak İzi / Yüz Tanımayı Kapat (Yoksa)" } else { "▲ Disable Biometrics (If unused)" }

    # Kreatif & sade TR/EN etiketler (Kart 1 & 2)
    $TwRestorePoint.Content      = if ($isTR) { "● İşlem Öncesi Güvenli Yedek Noktası Al" } else { "● Create Safety Restore Point First" }
    $TwTempFiles.Content         = if ($isTR) { "● Eski Çöp & Geçici Dosyaları Temizle" } else { "● Clean Old Temp & Junk Files" }
    $TwDiskCleanup.Content       = if ($isTR) { "● Windows Disk Temizleyiciyi Aç" } else { "● Open Windows Disk Cleanup" }
    $TwEndTaskRightClick.Content = if ($isTR) { "● Görev Çubuğuna 'Görevi Sonlandır' Ekle" } else { "● Add 'End Task' to Taskbar Right-Click" }
    $TwFolderDiscovery.Content   = if ($isTR) { "● Klasörlerin Yavaş Açılmasını Düzelt" } else { "● Fix Slow Folder Auto-Discovery" }
    $DbExplorerHome.Content      = if ($isTR) { "● Dosya Gezgini 'Bu Bilgisayar' ile Açılsın" } else { "● Open File Explorer to 'This PC'" }
    $TwClassicRightClick.Content = if ($isTR) { "● Klasik Tam Sağ Tık Menüsü (Win 10 Tarzı)" } else { "● Classic Full Right-Click Menu (Win 10)" }
    $TwPowerThrottling.Content   = if ($isTR) { "● İşlemci Güç Kısıtlamasını Kaldır" } else { "● Disable CPU Power Throttling" }
    $TwUsbPciePower.Content      = if ($isTR) { "● Ekran Kartı & USB Uyku Kesintisini Kapat" } else { "● Stop PCIe & USB Power Sleep Hiccups" }
    $TwPrioritySep.Content       = if ($isTR) { "● Açık Oyuna / Uygulamaya İşlemci Önceliği Ver" } else { "● Boost Active Game / App CPU Priority" }
    $TwGameDvrOff.Content        = if ($isTR) { "● Arka Planda Gizli Oyun Kaydını Kapat" } else { "● Disable Hidden Background Game DVR" }
    $TwMenuDelay.Content         = if ($isTR) { "● Anında Açılan Menüler & Yapışkan Tuş Kapat" } else { "● Instant Menus (0ms) & No Sticky Keys" }
    $TwNagleOff.Content          = if ($isTR) { "● Çevrimiçi Oyunlarda Paket Gecikmesini Azalt" } else { "● Lower Online Game Latency (Disable Nagle)" }
    $TwHiberOff.Content          = if ($isTR) { "▲ Hazırda Bekletmeyi Kapat (15–20 GB Yer Açar)" } else { "▲ Disable Hibernation (Frees 15–20 GB)" }

    $PrefDarkTheme.Content         = if ($isTR) { "● Windows Koyu Tema (Göz Dostu)" } else { "● Windows Dark Theme (Eye-Friendly)" }
    $PrefFileExt.Content           = if ($isTR) { "● Dosya Uzantılarını Göster (.exe, .zip)" } else { "● Show File Extensions (.exe, .zip)" }
    $PrefHiddenFiles.Content       = if ($isTR) { "● Gizli Dosya ve Klasörleri Göster" } else { "● Show Hidden Files & Folders" }
    $PrefGameMode.Content          = if ($isTR) { "● Windows Oyun Modu Açık" } else { "● Windows Game Mode Enabled" }
    $PrefLockScreenDisable.Content = if ($isTR) { "● Açılış Kilit Ekranını Kapat" } else { "● Skip Startup Lock Screen" }
    $PrefMouseAccel.Content        = if ($isTR) { "● Fare İvmesini Kapat (1:1 Net Nişan)" } else { "● Disable Mouse Acceleration (1:1 Aim)" }
    $PrefNumLock.Content           = if ($isTR) { "● Bilgisayar Açılınca Num Lock Açık Olsun" } else { "● Turn Num Lock ON at Startup" }
    $PrefScrollbarsVisible.Content = if ($isTR) { "● Kaydırma Çubukları Gizlenmesin" } else { "● Always Show Scrollbars" }
    $PrefTaskbarCentered.Content   = if ($isTR) { "● Görev Çubuğu Simgeleri Ortada" } else { "● Centered Taskbar Icons" }
    $PrefTaskbarSearchIcon.Content = if ($isTR) { "● Görev Çubuğunda Arama Simgesi" } else { "● Taskbar Search Icon" }
    $PrefTaskbarTaskView.Content   = if ($isTR) { "● Görev Görünümü (Masaüstü) Düğmesi" } else { "● Task View Button on Taskbar" }
    $PrefWindowSnapping.Content    = if ($isTR) { "● Pencereleri Kenara Yapıştır (Snap)" } else { "● Window Edge Snapping" }

    # Eksik kalan tüm buton & etiketlerin %100 TR/EN çevirisi
    $applyLbl = if ($isTR) { "Uygula" } else { "Apply" }
    foreach ($db in @($BtnDnsDefault,$BtnDnsCloudflare,$BtnDnsGoogle,$BtnDnsQuad9,$BtnDnsAdGuard)) { $db.Content = $applyLbl }
    $BtnUndoLastAction.Content = if ($isTR) { "↩ Son İşlemi Geri Al" } else { "↩ Undo Last Action" }
    if ($TxtActiveDns.Text -match 'Aktif DNS:|Active DNS:') {
        $dnsVal = ($TxtActiveDns.Text -replace '^(Aktif DNS:|Active DNS:)\s*', '')
        $TxtActiveDns.Text = if ($isTR) { "Aktif DNS: $dnsVal" } else { "Active DNS: $dnsVal" }
    }
    if ($TxtSpeedResult.Text -match '—') {
        $TxtSpeedResult.Text = if ($isTR) { "Ping: — ms • İndirme: — Mbps" } else { "Ping: — ms • Download: — Mbps" }
    }
    if (-not $script:AppScanDone) {
        $TxtScanStatus.Text = if ($isTR) { "Durum: Uygulama sekmesinde otomatik taranır" } else { "Status: Auto-scans when opening Apps tab" }
    }
    $TxtBusyTitle.Text  = if ($isTR) { "Lütfen bekleyin..." } else { "Please wait..." }
    $TxtBusyDetail.Text = if ($isTR) { "İşlem devam ediyor, tamamlanana kadar lütfen bekleyin." } else { "Operation in progress, please wait until it completes." }

    # Uygulama Kategori Başlıkları TR/EN
    $catMapTR = @{
        "Browser"="Tarayıcılar"; "Utilities"="Yardımcı Araçlar"; "Gaming"="Oyun & Platformlar"
        "Communication"="İletişim & Sohbet"; "Media & Editing"="Medya & Düzenleme"
        "Development"="Geliştirici Araçları"; "Microsoft"="Microsoft & Runtime"
        "Microsoft Ecosystem"="Microsoft Ekosistemi"; "Security & Privacy"="Güvenlik & Gizlilik"
        "Hardware & Tuning"="Donanım & İzleme"; "Documents & Office"="Belge & Ofis"
        "Cloud & Sync"="Bulut & Senkronizasyon"; "Streaming & Audio"="Yayın & Ses"
        "Design & 3D"="Tasarım & 3D"; "Network & Remote"="Ağ & Uzak Masaüstü"
    }
    if ($script:CatAccordions) {
        foreach ($ca in $script:CatAccordions) {
            $dispCat = if ($isTR -and $catMapTR.ContainsKey($ca.CatKey)) { $catMapTR[$ca.CatKey] } else { $ca.CatKey }
            $ca.BaseText = "$($ca.Icon)  $dispCat ($($ca.Count))"
            $ca.Label.Text = if ($ca.Open) { "▾  $($ca.BaseText)" } else { "▸  $($ca.BaseText)" }
        }
    }

    # v34 yeni kontrollerin %100 TR/EN çevirisi
    $BtnStarterPack.Content     = if ($isTR) { "⭐ Başlangıç Paketi" } else { "⭐ Starter Pack" }
    $BtnAllUninstaller.Content  = if ($isTR) { "🗑 PC'den Kaldır (Tümü)" } else { "🗑 PC Uninstaller (All)" }
    $LblPrivStatusTitle.Text    = if ($isTR) { "🔍 Mevcut Windows Gizlilik Durumu (Salt Okunur Özet)" } else { "🔍 Current Windows Privacy Status (Read-Only Summary)" }
    $BtnRefreshPrivStatus.Content = if ($isTR) { "↻ Durumu Yenile" } else { "↻ Refresh Status" }
    $LblNetInfoTitle.Text       = if ($isTR) { "🌐 Ağ Özeti & Hızlı Araçlar" } else { "🌐 Network Summary & Quick Tools" }
    $BtnCopyNetInfo.Content     = if ($isTR) { "📋 Ağ Bilgisini Kopyala" } else { "📋 Copy Network Info" }
    $BtnOpenHosts.Content       = if ($isTR) { "📝 Hosts Dosyasını Düzenle" } else { "📝 Edit Hosts File" }
    $BtnShowPorts.Content       = if ($isTR) { "🔌 Açık Portları Gör (netstat)" } else { "🔌 View Open Ports (netstat)" }
    $LblPlansBar.Text           = if ($isTR) { "Hazır Planlar:" } else { "Quick Plans:" }
    $BtnPlanRecommended.Content = if ($isTR) { "🟢 Önerilen (Güvenli)" } else { "🟢 Recommended (Safe)" }
    $BtnPlanGaming.Content      = if ($isTR) { "🎮 Oyun & Düşük Gecikme" } else { "🎮 Gaming & Low Latency" }
    $BtnPlanOffice.Content      = if ($isTR) { "💼 Laptop & Ofis" } else { "💼 Laptop & Office" }
    $BtnPlanAdvanced.Content    = if ($isTR) { "🔴 İleri Seviye (Riskli)" } else { "🔴 Advanced (Risky)" }
    $BtnScanTweakStatus.Content = if ($isTR) { "🔍 Mevcut Durumu Tara" } else { "🔍 Scan Current Status" }
    $LblWin11HubTitle.Text      = if ($isTR) { "💿 Resmi Windows 11 İndirme, USB & Lisans Merkezi" } else { "💿 Official Windows 11 Download, USB & License Center" }
    $LblWin11HubSub.Text        = if ($isTR) { "Temiz format için %100 resmi Microsoft indirme sayfaları, Rufus USB hazırlama ve resmi lisans durumu kontrolü." } else { "100% official Microsoft download links for clean installs, Rufus USB creator, and official license status check." }
    $BtnDlWin11Iso.Content      = if ($isTR) { "⬇ Windows 11 Resmi ISO / İndir" } else { "⬇ Official Windows 11 ISO / Download" }
    $BtnDlWin11Ltsc.Content     = if ($isTR) { "🏢 Win11 LTSC Resmi Değerlendirme" } else { "🏢 Official Win11 LTSC Evaluation" }
    $BtnDlRufus.Content         = if ($isTR) { "💾 Rufus USB Hazırlama" } else { "💾 Rufus USB Creator" }
    $BtnCheckLicense.Content    = if ($isTR) { "🔑 Resmi Lisans Durumu (slmgr)" } else { "🔑 Official License Status (slmgr)" }
    $BtnOpenActivation.Content  = if ($isTR) { "⚙ Etkinleştirme Ayarları" } else { "⚙ Activation Settings" }
    $LblTweakHint.Text          = if ($isTR) { "● Güvenli (Önerilen)   ▲ Dikkat (Kullanımına bağlı)   ■ İleri Seviye — Fareyi herhangi bir ayarın üzerine getirince sade açıklaması görünür." } else { "● Safe (Recommended)   ▲ Caution (Depends on use)   ■ Advanced — Hover over any option for a plain-language explanation." }
    $LblUpdRecTitle.Text        = if ($isTR) { "🟢 Önerilen (Güvenli)" } else { "🟢 Recommended (Safe)" }
    $LblUpdDisTitle.Text        = if ($isTR) { "🔴 Güncellemeleri Kapat (İleri Seviye)" } else { "🔴 Disable Updates (Advanced)" }
    # v34 yeni kontrollerin %100 TR/EN çevirisi
    $LblLiveTag.Text            = if ($isTR) { "● CANLI" } else { "● LIVE" }
    $BtnGameReadiness.Content   = if ($isTR) { "🎯 Oyun Hazırlık" } else { "🎯 Game Ready" }
    $BtnCreateRestorePoint.Content = if ($isTR) { "🛡 Geri Yükleme Noktası" } else { "🛡 Restore Point" }
    $LblDiskCleanTitle.Text     = if ($isTR) { "🧹 Akıllı Disk Temizleyici & Büyük Klasör Avcısı" } else { "🧹 Smart Disk Cleaner & Top 15 Largest Folders" }
    $LblDiskCleanSub.Text       = if ($isTR) { "Temp, Windows Update önbelleği, Teslim İyileştirme ve GPU Shader önbelleğinin kaç GB yer açacağını önceden hesaplar; C: diskindeki en büyük 15 klasörü listeler." } else { "Pre-calculates exact reclaimable space across Temp, Windows Update cache, Delivery Optimization & GPU Shader Cache; lists top 15 largest folders on C:." }
    $BtnScanDiskClean.Content   = if ($isTR) { "🔍 Alanı Hesapla" } else { "🔍 Scan Space" }
    $BtnRunDiskClean.Content    = if ($isTR) { "🧹 Güvenle Temizle" } else { "🧹 Clean Safely" }
    $BtnScanBigFolders.Content  = if ($isTR) { "📊 En Büyük 15 Klasör (C:)" } else { "📊 Top 15 Largest Folders (C:)" }

    Update-SelectedCount
    Update-TweakSelectedCount
    Update-UndoCountLabel
    Apply-V5Tooltips
    Refresh-AppLabels
    if (Get-Command Update-PrivacyStatusStrip -ErrorAction SilentlyContinue) { Update-PrivacyStatusStrip }
    if (Get-Command Update-NetInfoCard -ErrorAction SilentlyContinue) { Update-NetInfoCard }
    if ($TxtLivePower) { $TxtLivePower.ToolTip = if ($isTR) { "Güç planını ve Oyun Hazırlık denetimini açmak için tıklayın" } else { "Click to open Power Plan & Game Readiness audit" } }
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
    $BtnThemeCycle.Content = Get-ThemeButtonLabel; if ($script:SettingsFile) { Save-UserSettings }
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
    # v34: Zoom artik hatirlanir (tema/dil gibi ayar dosyasina yazilir)
    if ($script:SettingsFile -and (Get-Command Save-UserSettings -ErrorAction SilentlyContinue)) { try { Save-UserSettings } catch {} }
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
    # v34: Genis -Recurse aramasi (UI donmasi) yerine once bilinen yollar, sonra sinirli derinlik
    $exe = $null
    $quickPaths = @(
        "$env:TEMP\OOSU10.exe",
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\OOSU10.exe",
        "$env:USERPROFILE\Downloads\OOSU10.exe",
        "$env:ProgramFiles\OOSU10.exe",
        "${env:ProgramFiles(x86)}\OOSU10.exe"
    )
    foreach ($qp in $quickPaths) { if ($qp -and (Test-Path -LiteralPath $qp -PathType Leaf)) { $exe = Get-Item -LiteralPath $qp; break } }
    if (-not $exe) {
        $scanDirs = @("$env:LOCALAPPDATA\Microsoft\WinGet\Packages", "$env:USERPROFILE\Downloads") | Where-Object { Test-Path $_ }
        if ($scanDirs) { $exe = Get-ChildItem -Path $scanDirs -Filter "OOSU10.exe" -Recurse -Depth 2 -File -ErrorAction SilentlyContinue | Select-Object -First 1 }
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
            # v34: Indirilen exe imza dogrulamasi olmadan Yonetici olarak calistirilmaz
            $sig = Get-AuthenticodeSignature -FilePath $outPath -ErrorAction Stop
            if ($sig.Status -ne "Valid" -or -not $sig.SignerCertificate -or $sig.SignerCertificate.Subject -notmatch 'O&O') {
                Remove-Item $outPath -Force -ErrorAction SilentlyContinue
                throw "Dijital imza dogrulanamadi (Durum: $($sig.Status))"
            }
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

$BtnLangTR.Add_Click({ Set-Language "TR"; Invoke-LoadSystemSummary -UseCache; Save-UserSettings })
$BtnLangEN.Add_Click({ Set-Language "EN"; Invoke-LoadSystemSummary -UseCache; Save-UserSettings })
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
            $ans = [System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34 — HWiNFO64", "YesNo", "Information")
            if ($ans -eq "Yes") {
                Write-Log ($(if ($isTR) { "Lütfen bekleyin, HWiNFO64 kuruluyor..." } else { "Please wait, installing HWiNFO64..." })) "INFO"
                $wgH = Ensure-WinGetReady; if ($wgH) { Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil: HWiNFO64 resmi kaynaktan kuruluyor, lutfen bekleyin...' -ForegroundColor Cyan; & '$wgH' install -e --id REALiX.HWiNFO --source winget --accept-package-agreements --accept-source-agreements`"" }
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
    $cnt = Update-AppListVisibility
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
    foreach ($b in @($BtnEcoAll, $BtnEcoGaming, $BtnEcoGitHub, $BtnEcoAI)) {
        $b.Background = New-Brush "#1E222B"
        $b.BorderBrush = New-Brush "#3F4654"
    }
}

function Select-Ecosystem {
    param([string]$EcoName, $ActiveBtn)
    $script:CurrentAppStatusFilter = "All"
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
                     elseif ($EcoName -eq "AI") { [bool]$e.App.AI }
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
$BtnEcoAI.Add_Click({        Select-Ecosystem "AI" $BtnEcoAI })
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
        $wgD = Ensure-WinGetReady; if ($wgD) { Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil: DDU kuruluyor...' -ForegroundColor Cyan; & '$wgD' install -e --id Wagnardsoft.DisplayDriverUninstaller --source winget --accept-package-agreements --accept-source-agreements`"" }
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

$script:WinGetSupportsNoInteract = $null
function Resolve-WinGetExe {
    $cmd = Get-Command winget -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source -and (Test-Path $cmd.Source -PathType Leaf)) { return $cmd.Source }
    $localAppWg = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\winget.exe"
    if (Test-Path $localAppWg -PathType Leaf) { return $localAppWg }
    try {
        $winApps = Get-ChildItem -Path "$env:ProgramFiles\WindowsApps" -Directory -Filter "Microsoft.DesktopAppInstaller_*__8wekyb3d8bbwe" -ErrorAction SilentlyContinue | Sort-Object Name -Descending
        foreach ($d in @($winApps)) {
            $cand = Join-Path $d.FullName "winget.exe"
            if (Test-Path $cand -PathType Leaf) { return $cand }
        }
    } catch {}
    return $null
}

function Get-WinGetExtraFlags {
    if ($null -eq $script:WinGetSupportsNoInteract) {
        $script:WinGetSupportsNoInteract = $false
        try {
            $verRes = Invoke-WinGetNonBlocking -ArgList @("--version")
            if ($verRes.Output -match 'v?(\d+)\.(\d+)') {
                $maj = [int]$matches[1]; $min = [int]$matches[2]
                if ($maj -gt 1 -or ($maj -eq 1 -and $min -ge 6)) {
                    $script:WinGetSupportsNoInteract = $true
                }
            }
        } catch {}
    }
    if ($script:WinGetSupportsNoInteract) { return @("--disable-interactivity") }
    return @()
}

function Ensure-WinGetReady {
    $exe = Resolve-WinGetExe
    if ($exe) { return $exe }
    $isTR = ($script:Lang -eq "TR")

    # Adım 1: Paket sistemde zaten kurulu ama kullanıcıya kayıtlı değilse indirmeden anında kaydet
    try {
        $existingPkg = Get-AppxPackage -AllUsers -Name "Microsoft.DesktopAppInstaller" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($existingPkg) {
            Write-Log ($(if ($isTR) { "WinGet paketi sistemde bulundu, kullanıcıya kaydediliyor..." } else { "WinGet package found on system, registering for user..." })) "INFO"
            try { Add-AppxPackage -RegisterByFamilyName -MainPackage "Microsoft.DesktopAppInstaller_8wekyb3d8bbwe" -ErrorAction Stop } catch {}
            $exe = Resolve-WinGetExe
            if ($exe) { return $exe }
        }
    } catch {}

    $ask = if ($isTR) {
        "Bu bilgisayarda Microsoft WinGet (App Installer) kurulu değil veya bulunamadı.`r`n`r`nUygulama kurulumlarının çalışması için Microsoft'un resmi WinGet paketi ve gerekli bağımlılıkları şimdi otomatik olarak indirilip kurulsun mu?"
    } else {
        "Microsoft WinGet (App Installer) is not installed or could not be found on this PC.`r`n`r`nDownload and install the official Microsoft WinGet package and required dependencies automatically now?"
    }
    if ([System.Windows.MessageBox]::Show($ask, "ASTR WinUtil v34 — WinGet", "YesNo", "Question") -ne "Yes") { return $null }

    Show-BusyOverlay -Title ($(if ($isTR) { "Resmi Microsoft WinGet Kuruluyor..." } else { "Installing Official Microsoft WinGet..." })) -Detail "Microsoft.DesktopAppInstaller + VCLibs / UI.Xaml"
    $wgTmpDir = Join-Path $env:TEMP ("ASTR_WinGetSetup_" + [guid]::NewGuid().ToString("N").Substring(0,8))
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        New-Item -ItemType Directory -Path $wgTmpDir -Force | Out-Null
        $bundlePath = Join-Path $wgTmpDir "Microsoft.DesktopAppInstaller.msixbundle"
        $dlUrl = "https://aka.ms/getwinget"
        $depZipUrl = $null
        try {
            $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/microsoft/winget-cli/releases/latest" -Headers @{ "User-Agent" = "ASTR-WinUtil/$($script:AppVersion)" } -TimeoutSec 12 -ErrorAction Stop
            $asset = @($rel.assets | Where-Object { $_.name -like "*.msixbundle" }) | Select-Object -First 1
            if ($asset -and $asset.browser_download_url) { $dlUrl = $asset.browser_download_url }
            $depAsset = @($rel.assets | Where-Object { $_.name -like "*Dependencies*.zip" }) | Select-Object -First 1
            if ($depAsset -and $depAsset.browser_download_url) { $depZipUrl = $depAsset.browser_download_url }
        } catch {}

        $archFolder = if ($env:PROCESSOR_ARCHITECTURE -match 'ARM64') { "arm64" } elseif ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
        $depPaths = @()
        if ($depZipUrl) {
            try {
                Write-Log ($(if ($isTR) { "WinGet bağımlılıkları indiriliyor (VCLibs + UI.Xaml)..." } else { "Downloading WinGet dependencies (VCLibs + UI.Xaml)..." })) "INFO"
                $depZip = Join-Path $wgTmpDir "deps.zip"
                $depExt = Join-Path $wgTmpDir "deps"
                Invoke-WebRequest -Uri $depZipUrl -OutFile $depZip -UseBasicParsing -ErrorAction Stop
                Expand-Archive -Path $depZip -DestinationPath $depExt -Force -ErrorAction Stop
                $archDir = Join-Path $depExt $archFolder
                if (Test-Path $archDir) {
                    $depPaths = @(Get-ChildItem -Path $archDir -Filter "*.appx" -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
                }
            } catch {}
        }
        if ($depPaths.Count -eq 0 -and $archFolder -eq "x64") {
            try {
                $vcPath = Join-Path $wgTmpDir "Microsoft.VCLibs.x64.14.00.UWPDesktop.appx"
                Invoke-WebRequest -Uri "https://aka.ms/Microsoft.VCLibs.x64.14.00.UWPDesktop.appx" -OutFile $vcPath -UseBasicParsing -ErrorAction Stop
                if (Test-Path $vcPath) { $depPaths += $vcPath }
            } catch {}
        }

        Write-Log ($(if ($isTR) { "Resmi WinGet indiriliyor: $dlUrl" } else { "Downloading official WinGet: $dlUrl" })) "INFO"
        Invoke-WebRequest -Uri $dlUrl -OutFile $bundlePath -UseBasicParsing -ErrorAction Stop

        if ($depPaths.Count -gt 0) {
            try {
                Add-AppxPackage -Path $bundlePath -DependencyPath $depPaths -ErrorAction Stop
            } catch {
                foreach ($dp in $depPaths) { try { Add-AppxPackage -Path $dp -ErrorAction SilentlyContinue } catch {} }
                Add-AppxPackage -Path $bundlePath -ErrorAction Stop
            }
        } else {
            Add-AppxPackage -Path $bundlePath -ErrorAction Stop
        }

        $script:WinGetSupportsNoInteract = $null
        $exe = Resolve-WinGetExe
        if ($exe) {
            Write-Log ($(if ($isTR) { "WinGet başarıyla kuruldu! Kaynaklar senkronize ediliyor..." } else { "WinGet installed! Syncing sources..." })) "OK"
            $xFlags = Get-WinGetExtraFlags
            $null = Invoke-WinGetNonBlocking -ArgList (@("source","reset","--force") + $xFlags)
            $null = Invoke-WinGetNonBlocking -ArgList (@("source","update") + $xFlags)
            return $exe
        }
    } catch {
        Write-Log ($(if ($isTR) { "Otomatik WinGet kurulumu tamamlanamadı: $($_.Exception.Message) (Microsoft Store'dan 'Uygulama Yükleyici' güncelleyin)" } else { "Auto WinGet install failed: $($_.Exception.Message) (Update 'App Installer' in Microsoft Store)" })) "WARN"
    } finally {
        Remove-Item -Path $wgTmpDir -Recurse -Force -ErrorAction SilentlyContinue
        Hide-BusyOverlay
    }
    return $null
}

function Invoke-WinGetNonBlocking {
    param([string[]]$ArgList)
    $wgExe = Resolve-WinGetExe
    if (-not $wgExe) { return @{ ExitCode = -1; Output = "winget not found" } }
    $argStr = ($ArgList | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' '
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo.FileName = $wgExe
    $p.StartInfo.Arguments = $argStr
    $p.StartInfo.RedirectStandardOutput = $true
    $p.StartInfo.RedirectStandardError  = $true
    $p.StartInfo.UseShellExecute = $false
    $p.StartInfo.CreateNoWindow  = $true
    $p.StartInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $p.StartInfo.StandardErrorEncoding  = [System.Text.Encoding]::UTF8
    try {
        [void]$p.Start()
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        while (-not $p.HasExited) {
            if ($script:CancelInstall) {
                # v34: Sadece winget.exe'yi degil, kurucu alt sureclerini de sonlandir (msiexec/NSIS/Squirrel)
                try {
                    if (-not $p.HasExited) {
                        Start-Process -FilePath "taskkill.exe" -ArgumentList @("/T","/F","/PID",$p.Id) -WindowStyle Hidden -Wait -ErrorAction SilentlyContinue
                    }
                } catch {}
                try { if (-not $p.HasExited) { $p.Kill() } } catch {}
                break
            }
            Update-UI
            Start-Sleep -Milliseconds 60
        }
        $codeOut = if ($script:CancelInstall) { -999 } else { $p.ExitCode }
        $txtOut = ""
        try { if ($outTask.Wait(1500)) { $txtOut += $outTask.Result } } catch {}
        try { if ($errTask.Wait(500))  { $txtOut += "`n" + $errTask.Result } } catch {}
        return @{ ExitCode = $codeOut; Output = $txtOut }
    } catch {
        return @{ ExitCode = -1; Output = $_.Exception.Message }
    } finally {
        try { $p.Dispose() } catch {}
    }
}

function Get-WinGetCleanErrorLine {
    param([string]$RawOutput)
    if (-not $RawOutput) { return "" }
    $ansiRe = [char]27 + '\[[0-9;?]*[a-zA-Z]'
    $lines = @($RawOutput -split "`r?`n" | ForEach-Object { ($_ -replace $ansiRe, '').Trim() } | Where-Object {
        $_ -and $_.Length -gt 3 -and $_ -notmatch '^[-\\/|█▒░\s]+$' -and $_ -notmatch '^\d+%$' -and $_ -notmatch '^\d+(\.\d+)?\s*(KB|MB|GB)\s*/'
    })
    if ($lines.Count -gt 0) { return $lines[-1] }
    return ""
}

function Test-WinGetSuccess {
    param([int]$Code, [string]$Out)
    # 0=OK, -1978335189=0x8A15002B(UpdateNotApplicable), -1978335135=0x8A150061(AlreadyInstalled), -1978334963=0x8A15010D(InstallAlreadyInstalled), 1641/3010=RebootRequired
    if ($Code -in @(0, -1978335189, -1978335135, -1978334963, 1641, 3010)) { return $true }
    if ($Out -match "No applicable update found|No available upgrade found|Successfully installed|Successfully updated|already installed|Found an existing package already installed|zaten yüklü|uygun güncelleme bulunamadı|Başarıyla yüklendi") { return $true }
    return $false
}

function Get-WinGetErrorHint {
    param([int]$Code, [bool]$IsTR)
    switch ($Code) {
        -1978335146 { return $(if ($IsTR) { "Bu kurucu Yönetici modunda çalışmayı reddediyor (uygulamayı resmi sitesinden normal kullanıcı olarak kurun)" } else { "Installer prohibits Admin elevation (install as standard user)" }) }
        -1978335174 { return $(if ($IsTR) { "Windows Grup İlkesi (Group Policy) bu kurulumu engelliyor" } else { "Blocked by Windows Group Policy" }) }
        -1978335212 { return $(if ($IsTR) { "Paket kaynakta bulunamadı (WinGet kaynaklarını yenileyin)" } else { "Package not found in source" }) }
        -1978335215 { return $(if ($IsTR) { "Kurucu dosya bütünlüğü/hash uyuşmadı (yayıncı yeni sürüm yüklüyor olabilir)" } else { "Installer hash mismatch (publisher may be updating release)" }) }
        -1978335216 { return $(if ($IsTR) { "Bu PC mimarisi/Windows sürümü için uyumlu kurucu yok" } else { "No compatible installer for this OS/architecture" }) }
        default     { return "" }
    }
}

$script:WinGetSourceRefreshed = $false
$BtnInstallApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $allChecked = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked })
    $sel = @($allChecked | Where-Object { -not $_.Installed -or $_.Outdated })
    if ($allChecked.Count -eq 0) { Write-Log ($(if($isTR){"En az bir uygulama seçin."}else{"Select at least one app."})) "WARN"; return }
    if ($sel.Count -eq 0) {
        Write-Log ($(if($isTR){"Seçili $($allChecked.Count) uygulama zaten kurulu ve güncel (kaldırmak için 'Seçilenleri PC'den Kaldır' butonunu kullanın)."}else{"All $($allChecked.Count) selected app(s) are already installed and up to date (use 'Uninstall Selected' to remove)."})) "INFO"
        return
    }
    if (-not (Ensure-WinGetReady)) { return }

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
            $wgSrc = if ($app.Source) { $app.Source } else { "winget" }
            $pct = [math]::Round((($idx - 1) / $total) * 100, 0)
            $elSec = [int]$swRun.Elapsed.TotalSeconds
            $TxtInstallProgress.Text = if ($isTR) { "Kuruluyor / Güncelleniyor ($idx/$total • ${elSec}sn): $($app.Name)..." } else { "Installing / Upgrading ($idx/$total • ${elSec}s): $($app.Name)..." }
            $TxtInstallPct.Text = "$pct%"
            $BarInstallProgress.Value = $pct
            Update-UI

            Write-Log "$($app.Name) [$($app.Id) • $wgSrc]..."
            $wgVerb = if ($entry.Installed) { "upgrade" } else { "install" }
            $xFlags = Get-WinGetExtraFlags
            # Aşama 1: Sessiz + açık kaynak + (WinGet >=1.6 ise --disable-interactivity)
            $a1 = @($wgVerb,"-e","--id",$app.Id,"--source",$wgSrc,"--silent") + $xFlags + @("--accept-package-agreements","--accept-source-agreements")
            $wgRes = Invoke-WinGetNonBlocking -ArgList $a1
            if ($script:CancelInstall) { break }
            $wgCode = $wgRes.ExitCode; $wgOut = $wgRes.Output
            $ok = Test-WinGetSuccess -Code $wgCode -Out $wgOut

            # Aşama 2: Kaynak indeksi bozuk/eskiyse 1 kez source reset --force + source update yap ve tekrar dene
            if (-not $ok -and -not $script:CancelInstall -and -not $script:WinGetSourceRefreshed -and ($wgCode -in @(-1978335230, -1978335217, -1978335212, -1978335226, -1978335138) -or $wgOut -match "(?i)No package found|Failed when searching|Failed to update source|source data is corrupt|certificate|0x8a1500")) {
                $script:WinGetSourceRefreshed = $true
                Write-Log ($(if($isTR){"WinGet kaynakları sıfırlanıp yenileniyor (source reset --force), tekrar denenecek..."}else{"Resetting & refreshing WinGet sources (source reset --force) before retry..."})) "INFO"
                $null = Invoke-WinGetNonBlocking -ArgList (@("source","reset","--force") + $xFlags)
                $null = Invoke-WinGetNonBlocking -ArgList (@("source","update") + $xFlags)
                if (-not $script:CancelInstall) {
                    $wgRes = Invoke-WinGetNonBlocking -ArgList $a1
                    $wgCode = $wgRes.ExitCode; $wgOut = $wgRes.Output
                    $ok = Test-WinGetSuccess -Code $wgCode -Out $wgOut
                }
            }

            # Aşama 3: İnatçı kurucularda (Brave, Discord, Epic vb.) sessiz mod başarısız olursa standart/etkileşimli yedek kurulum
            if (-not $ok -and -not $script:CancelInstall) {
                $TxtInstallProgress.Text = if ($isTR) { "Alternatif mod ile tekrar deneniyor ($idx/$total): $($app.Name)..." } else { "Retrying with fallback mode ($idx/$total): $($app.Name)..." }
                Update-UI
                Write-Log ($(if($isTR){"$($app.Name): Sessiz kurulum kodu $wgCode, alternatif mod ile tekrar deneniyor..."}else{"$($app.Name): Silent code $wgCode, retrying with fallback mode..."})) "INFO"
                $a2 = @("install","-e","--id",$app.Id,"--source",$wgSrc,"--silent","--accept-package-agreements","--accept-source-agreements","--force")
                $wgRes = Invoke-WinGetNonBlocking -ArgList $a2
                if ($script:CancelInstall) { break }
                $wgCode = $wgRes.ExitCode; $wgOut = $wgRes.Output
                $ok = Test-WinGetSuccess -Code $wgCode -Out $wgOut
            }

            # Aşama 4: Kullanıcı kapsamlı (Spotify/Discord/Brave) uygulamalarda Yönetici çakışması varsa --scope user dene
            if (-not $ok -and -not $script:CancelInstall -and $wgSrc -eq "winget") {
                Write-Log ($(if($isTR){"$($app.Name): Kullanıcı kapsamı (--scope user) ile son deneme yapılıyor..."}else{"$($app.Name): Final retry with user scope (--scope user)..."})) "INFO"
                $a3 = @("install","-e","--id",$app.Id,"--source","winget","--scope","user","--silent","--accept-package-agreements","--accept-source-agreements")
                $wgRes = Invoke-WinGetNonBlocking -ArgList $a3
                if ($script:CancelInstall) { break }
                $wgCode = $wgRes.ExitCode; $wgOut = $wgRes.Output
                $ok = Test-WinGetSuccess -Code $wgCode -Out $wgOut
            }

            if ($ok) {
                $okCnt++
                $entry.Installed = $true
                $entry.Outdated  = $false
                [void]$script:RecentlyUpdatedIds.Add($app.Id)
                $entry.Box.IsChecked = $false
                if (-not $wasInst) { $installedThisRun += $app }
                Write-Log "$($app.Name) -> OK ($wgVerb)" "OK"
            } else {
                $script:FailedInstallIds += $app.Id
                $hint = Get-WinGetErrorHint -Code $wgCode -IsTR $isTR
                $errDetail = Get-WinGetCleanErrorLine -RawOutput $wgOut
                $detailSuffix = if ($hint) { " | $hint" } elseif ($errDetail) { " | $errDetail" } else { "" }
                Write-Log "$($app.Name) -> Code $wgCode ($wgVerb)$detailSuffix" "WARN"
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
                if ([System.Windows.MessageBox]::Show($rbMsg, "ASTR WinUtil v34", "YesNo", "Question") -eq "Yes") {
                    foreach ($ra in $installedThisRun) {
                        $null = Invoke-WinGetNonBlocking -ArgList @("uninstall","-e","--id",$ra.Id,"--silent","--accept-source-agreements")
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
        Update-SelectedCount
        Invoke-ScanInstalled
    } finally {
        $script:BusyOperation = $false
        $BtnInstallApps.IsEnabled = $true
    }
})
$BtnUpgradeAllApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $wgExe = Ensure-WinGetReady
    if (-not $wgExe) { return }
    $script:CancelInstall = $false
    $script:BusyOperation = $true
    $BtnUpgradeAllApps.IsEnabled = $false
    $InstallProgressBorder.Visibility = "Visible"
    $InstallProgressBorder.BorderBrush = New-Brush "#38BDF8"
    $BarInstallProgress.Foreground = New-Brush "#38BDF8"
    $BarInstallProgress.IsIndeterminate = $true
    $BtnCancelInstall.Visibility = "Visible"
    $BtnRetryFailed.Visibility   = "Collapsed"
    $BtnCloseProgress.Visibility = "Collapsed"
    $TxtInstallPct.Text = ""
    $TxtInstallProgress.Text = if ($isTR) { "⏳ Tüm uygulamalar güncelleniyor (winget upgrade --all)..." } else { "⏳ Upgrading all apps (winget upgrade --all)..." }
    Update-UI
    Write-Log ($(if ($isTR) { "Tüm uygulamalar güncelleniyor (winget upgrade --all)..." } else { "Upgrading all apps (winget upgrade --all)..." })) "INFO"
    try {
        $xFlags = Get-WinGetExtraFlags
        $res = Invoke-WinGetNonBlocking -ArgList (@("upgrade","--all","--source","winget","--accept-package-agreements","--accept-source-agreements") + $xFlags)
        $ok = ($res.ExitCode -in @(0, 1641, 3010, -1978335189, -1978335135)) -or ($res.Output -match "No applicable update found|No available upgrade found|Successfully installed|Successfully updated|already installed|uygun güncelleme bulunamadı|Başarıyla yüklendi")
        $BtnCancelInstall.Visibility = "Collapsed"
        $BtnCloseProgress.Visibility = "Visible"
        if ($script:CancelInstall) {
            $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
            $TxtInstallProgress.Text = if ($isTR) { "✕ Toplu güncelleme iptal edildi." } else { "✕ Bulk upgrade canceled." }
            Write-Log ($(if ($isTR) { "Toplu güncelleme kullanıcı tarafından iptal edildi." } else { "Bulk upgrade canceled by user." })) "WARN"
        } elseif ($ok) {
            $InstallProgressBorder.BorderBrush = New-Brush "#22C55E"
            $TxtInstallProgress.Text = if ($isTR) { "✓ Toplu güncelleme tamamlandı ve liste yenilendi." } else { "✓ Bulk upgrade finished and app list rescanned." }
            Write-Log ($(if ($isTR) { "Toplu güncelleme tamamlandı ve liste yenilendi." } else { "Bulk upgrade finished and app list rescanned." })) "OK"
        } else {
            $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
            $hint = Get-WinGetCleanErrorLine -RawOutput $res.Output
            $TxtInstallProgress.Text = if ($isTR) { "⚠ Toplu güncelleme tamamlandı: bazı uygulamalar güncellenemedi (kod $($res.ExitCode))." } else { "⚠ Bulk upgrade finished: some apps could not be updated (code $($res.ExitCode))." }
            Write-Log ($(if ($isTR) { "Toplu güncelleme kodu $($res.ExitCode) | $hint" } else { "Bulk upgrade code $($res.ExitCode) | $hint" })) "WARN"
        }
        Invoke-ScanInstalled
    } catch {
        Write-Log ($(if ($isTR) { "Toplu güncelleme hatası: $($_.Exception.Message)" } else { "Bulk upgrade error: $($_.Exception.Message)" })) "ERR"
    } finally {
        $BarInstallProgress.IsIndeterminate = $false
        $BtnCancelInstall.Visibility = "Collapsed"
        $BtnUpgradeAllApps.IsEnabled = $true
        $script:BusyOperation = $false
    }
})

$BtnSaveProfile.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Forms.SaveFileDialog; $dlg.Filter = "JSON (*.json)|*.json"; $dlg.FileName = "ASTR_WinUtil_Profil.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $selApps   = @($script:AppCheckBoxes | Where-Object { $_.Box.IsChecked } | ForEach-Object { $_.App.Id })
        $selTweaks = @(Get-LogicalCheckBoxes $TabTweaks | Where-Object { $_.IsChecked -and $_.Name } | ForEach-Object { $_.Name })
        $dnsList   = @()
        try {
            $upAd = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
            if ($upAd) { $dnsList = @((Get-DnsClientServerAddress -InterfaceIndex $upAd.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses) }
        } catch {}
        $profObj = @{
            Tool      = "ASTR WinUtil v34"
            Author    = "Ahmet Seval"
            SavedAt   = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            Apps      = $selApps
            Tweaks    = $selTweaks
            ActiveDns = $dnsList
            Theme     = $script:ThemeMode
            Lang      = $script:Lang
        }
        $null = Save-TextFileNoBom -Path $dlg.FileName -Text ($profObj | ConvertTo-Json -Depth 5)
        Write-Log ($(if ($isTR) { "Birleşik profil kaydedildi ($($selApps.Count) uygulama, $($selTweaks.Count) ayar): $($dlg.FileName)" } else { "Unified profile saved ($($selApps.Count) apps, $($selTweaks.Count) tweaks): $($dlg.FileName)" })) "OK"
    }
})
$BtnLoadProfile.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Forms.OpenFileDialog; $dlg.Filter = "JSON (*.json)|*.json"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $d = Get-Content $dlg.FileName -Raw -Encoding UTF8 | ConvertFrom-Json
            $aCnt = 0; $tCnt = 0
            if ($d.Apps) {
                foreach ($e in $script:AppCheckBoxes) {
                    $chk = ($d.Apps -contains $e.App.Id)
                    $e.Box.IsChecked = $chk
                    if ($chk) { $aCnt++ }
                }
                Update-SelectedCount
            }
            if ($d.Tweaks) {
                foreach ($cb in @(Get-LogicalCheckBoxes $TabTweaks)) {
                    if ($cb.Name) {
                        $chk = ($d.Tweaks -contains $cb.Name)
                        $cb.IsChecked = $chk
                        if ($chk) { $tCnt++ }
                    }
                }
                Update-TweakSelectedCount
            }
            Write-Log ($(if ($isTR) { "Birleşik profil yüklendi: $aCnt uygulama, $tCnt ayar seçildi." } else { "Unified profile loaded: $aCnt app(s), $tCnt tweak(s) selected." })) "OK"
            if ($d.ActiveDns -and @($d.ActiveDns).Count -gt 0) {
                # v34: Profilden gelen DNS adreslerini dogrula (gecersiz/kotu niyetli JSON DNS'i degistiremez)
                $rawDns = @($d.ActiveDns)
                $dnsList = @($rawDns | Where-Object { $_ -and ($_ -as [System.Net.IPAddress]) -ne $null } | ForEach-Object { "$_".Trim() })
                if ($dnsList.Count -ne $rawDns.Count -or $dnsList.Count -eq 0) {
                    Write-Log ($(if ($isTR) { "Profil DNS listesi geçersiz adres içeriyor, DNS değiştirilmedi: $($rawDns -join ', ')" } else { "Profile DNS list contains invalid address(es), DNS not changed: $($rawDns -join ', ')" })) "WARN"
                } else {
                    $dnsStr = ($dnsList -join ", ")
                    $askDns = if ($isTR) { "Profilde kayıtlı DNS sunucuları ($dnsStr) şimdi uygulansın mı?" } else { "Apply saved DNS servers ($dnsStr) from this profile now?" }
                    if ([System.Windows.MessageBox]::Show($askDns, "ASTR WinUtil v34", "YesNo", "Question") -eq "Yes") {
                        Set-QuickDns "Profil DNS" $dnsList
                    }
                }
            }
        } catch {
            Write-Log "Profile load error: $($_.Exception.Message)" "WARN"
        }
    }
})
$BtnCleanWingetCache.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    # v34: Silmeden once onizleme (adet + boyut) ve onay; standart Dry-Run gereksinimi
    $cutoff = (Get-Date).AddDays(-1)
    $oldFiles = @(Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer -and $_.LastWriteTime -lt $cutoff })
    $bytes = 0
    foreach ($f in $oldFiles) { $bytes += $f.Length }
    $mb = [math]::Round($bytes / 1MB, 1)
    $q = if ($isTR) {
        "1 günden eski $($oldFiles.Count) geçici dosya ($mb MB) ve WinGet önbelleği silinsin mi?`r`n`r`nBu dosyalar başka uygulamaların geçici verileri olabilir; kişisel dosyalarınıza dokunulmaz."
    } else {
        "Delete $($oldFiles.Count) temp file(s) older than 1 day ($mb MB) and the WinGet cache?`r`n`r`nThese may include other apps' temporary data; personal files are not touched."
    }
    if ([System.Windows.MessageBox]::Show($q, "ASTR WinUtil v34", "YesNo", "Question") -ne "Yes") { return }
    $removed = 0
    foreach ($f in $oldFiles) {
        try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $removed++ } catch {}
    }
    if (Test-Path "$env:TEMP\WinGet") { Remove-Item "$env:TEMP\WinGet\*" -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Log ($(if ($isTR) { "Temp & WinGet önbelleği temizlendi: $removed / $($oldFiles.Count) dosya ($mb MB) silindi." } else { "Temp & WinGet cache cleaned: removed $removed / $($oldFiles.Count) file(s) ($mb MB)." })) "OK"
})


# ==============================================================================
# V5: PROFİLLER, EXCEL SERVİSLERİ, DNS DURUM, DESTEK & TAM TOOLTIP SÖZLÜĞÜ
# ==============================================================================
$script:V5Tooltips = @{
    # --- Kart 1: Hız, Bakım & Oyun ---
    "TwRestorePoint"        = @{ TR="🛡️ Değişiklik yapmadan önce Windows'ta güvenli bir geri dönüş noktası alır. Herhangi bir şey hoşuna gitmezse tek tıkla bu ana dönebilirsin."; EN="🛡️ Creates a safety checkpoint before making changes so you can easily roll back anytime." }
    "TwTempFiles"           = @{ TR="🧹 1 günden eski geçici ve gereksiz kurulum artıklarını temizleyerek SSD'nde ferah alan açar."; EN="🧹 Sweeps away temporary files older than 1 day to free up clean space on your SSD." }
    "TwDiskCleanup"         = @{ TR="💿 Windows'un yerleşik Disk Temizleme aracını açar; eski güncelleme artıklarını güvenle silebilirsin."; EN="💿 Opens Windows Disk Cleanup so you can safely clear old system and update leftovers." }
    "TwEndTaskRightClick"   = @{ TR="⚡ Donan bir uygulamaya görev çubuğundan sağ tıklayıp Görev Yöneticisi'ni açmadan tek tıkla kapatmanı sağlar."; EN="⚡ Adds a handy 'End Task' option right on your taskbar context menu for frozen apps." }
    "TwFolderDiscovery"     = @{ TR="📂 Windows'un her klasörde görünüm tipi arayıp zaman kaybetmesini durdurur; klasörler anında açılır."; EN="📂 Stops Windows from guessing folder types every time, making File Explorer open noticeably faster." }
    "DbExplorerHome"        = @{ TR="💻 Dosya Gezgini'ni açtığında karışık 'Giriş' ekranı yerine doğrudan disklerini gördüğün 'Bu Bilgisayar' açılır."; EN="💻 Opens File Explorer straight to 'This PC' with your drives instead of the Home feed." }
    "TwClassicRightClick"   = @{ TR="🖱️ Windows 11'deki 'Daha fazla seçenek göster' derdini bitirir; tek sağ tıkta tüm menüyü eksiksiz açar."; EN="🖱️ Brings back the full classic right-click menu so you never have to click 'Show more options' again." }
    "TwPowerThrottling"     = @{ TR="🚀 Windows'un arka planda işlemci hızını kısarak güç tasarrufu yapmasını engeller; özellikle masaüstü PC'de tam performans verir."; EN="🚀 Stops Windows from throttling your CPU clock speeds in the background for steady peak performance." }
    "TwUsbPciePower"        = @{ TR="🔌 Ekran kartı (PCIe) ve USB fare/kulaklık gibi ekipmanların uyku moduna geçip anlık takılma yapmasını önler."; EN="🔌 Prevents PCIe GPUs and USB peripherals (mouse, headset) from entering power-saving sleep hiccups." }
    "TwPrioritySep"         = @{ TR="🎮 Oynadığın oyuna veya kullandığın aktif pencereye işlemci zamanlamasında öncelik vererek kare akıcılığını artırır."; EN="🎮 Prioritizes CPU scheduling for your active game or foreground app for smoother frame pacing." }
    "TwGameDvrOff"          = @{ TR="🎬 Windows'un oyun oynarken arka planda gizlice video tamponlamasını kapatır; FPS düşüşünü ve girdi gecikmesini azaltır."; EN="🎬 Turns off hidden background Game DVR recording to cut stutter and input lag while gaming." }
    "TwMenuDelay"           = @{ TR="💨 Açılır menülerdeki 400 ms bekleme süresini sıfırlar ve oyunlarda 5 kez Shift'e basınca çıkan Yapışkan Tuş uyarısını kapatır."; EN="💨 Makes menus pop open instantly (0 ms) and silences the annoying 5x Shift Sticky Keys popup." }
    "TwNagleOff"            = @{ TR="🌐 Çevrimiçi oyunlarda ağ paketlerinin biriktirilip geç gönderilmesini (Nagle) kapatır; daha seri ping tepkisi sağlar."; EN="🌐 Disables TCP packet batching (Nagle) so online game packets leave your PC immediately." }
    "TwHiberOff"            = @{ TR="💾 Hazırda Beklet (Hibernate) modunu kapatıp dev hiberfil.sys dosyasını siler — anında 15–20 GB SSD alanı kazandırır. (Masaüstü PC'ler için harika)"; EN="💾 Disables Hibernation and removes the giant hiberfil.sys file, freeing ~15–20 GB of SSD space." }

    # --- Kart 2: Windows 11 Görünüm & Konfor ---
    "PrefDarkTheme"         = @{ TR="🌙 Windows arayüzünü ve uygulamaları şık, göz yormayan Koyu Tema'ya geçirir."; EN="🌙 Switches Windows and supported apps to a sleek, eye-friendly Dark Theme." }
    "PrefFileExt"           = @{ TR="📄 Dosyaların gerçek uzantılarını (.exe, .pdf, .zip) görünür yapar; sahte dosyaları fark etmeni kolaylaştırır."; EN="📄 Shows real file extensions (.exe, .pdf, .zip) so you always know what you're opening." }
    "PrefHiddenFiles"       = @{ TR="👁️ Sistemdeki gizli klasör ve dosyaları (AppData vb.) görünür kılar."; EN="👁️ Reveals hidden folders and files like AppData in File Explorer." }
    "PrefGameMode"          = @{ TR="🕹️ Windows Oyun Modu'nu açarak oyun sırasında arka plan güncellemelerini ve bildirimleri frenler."; EN="🕹️ Enables Windows Game Mode to quiet background updates and notifications while you play." }
    "PrefLockScreenDisable" = @{ TR="🔓 Bilgisayarı açtığında kilit ekranı perdesini atlayıp doğrudan şifre/masaüstü ekranına geçmeni sağlar."; EN="🔓 Skips the lock screen curtain on startup and takes you straight to sign-in." }
    "PrefMouseAccel"        = @{ TR="🎯 İşaretçi hassasiyeti artırmayı (fare ivmesini) kapatır — oyunlarda 1:1 birebir keskin nişan için kapalı kalması önerilir."; EN="🎯 Turns off Enhance Pointer Precision (mouse acceleration) for true 1:1 raw aim in games." }
    "PrefNumLock"           = @{ TR="🔢 Bilgisayar her açıldığında klavyendeki sayısal tuş takımını (Num Lock) otomatik açık başlatır."; EN="🔢 Automatically turns Num Lock ON every time Windows boots up." }
    "PrefScrollbarsVisible" = @{ TR="↕️ Ayarlar ve modern uygulamalardaki ince kaydırma çubuklarının kaybolmasını önler, her zaman kolayca tutulur."; EN="↕️ Keeps scrollbars permanently visible instead of auto-hiding in modern Windows apps." }
    "PrefTaskbarCentered"   = @{ TR="✨ Görev çubuğu simgelerini Windows 11 tarzında ortalar (işareti kaldırırsan klasik sola yaslar)."; EN="✨ Centers taskbar icons in modern Windows 11 style (uncheck to align left)." }
    "PrefTaskbarSearchIcon" = @{ TR="🔍 Görev çubuğundaki arama simgesini gösterir veya sade bir görünüm için gizler."; EN="🔍 Shows or hides the Search icon on the taskbar for a cleaner look." }
    "PrefTaskbarTaskView"   = @{ TR="⊞ Görev çubuğundaki sanal masaüstü (Görev Görünümü) düğmesini açar veya gizler."; EN="⊞ Shows or hides the Task View (virtual desktops) button on the taskbar." }
    "PrefWindowSnapping"    = @{ TR="📐 Pencereleri ekran kenarına sürüklediğinde otomatik yarıya/dörde bölme (Snap) özelliğini kontrol eder."; EN="📐 Controls dragging windows to screen edges to automatically snap them side by side." }

    # --- Kart 3: Arka Plan Servisleri ---
    "SvcDiagTrack"          = @{ TR="🛡️ Microsoft'a kullanım ve tanılama verisi gönderen Telemetri servisini durdurur."; EN="🛡️ Stops Windows background telemetry and diagnostic data collection." }
    "SvcWapPush"            = @{ TR="📡 Telemetriyle birlikte çalışan WAP Push yönlendirme servisini kapatır."; EN="📡 Disables the WAP Push message routing service tied to telemetry." }
    "SvcSysMain"            = @{ TR="⚡ Eski mekanik HDD'ler için yapılan Superfetch önyükleme servisini kapatır. Hızlı NVMe SSD'lerde gereksiz disk yazımını azaltır."; EN="⚡ Disables Superfetch/SysMain — unnecessary on fast NVMe SSDs and reduces background disk writes." }
    "TwSearchIndexing"      = @{ TR="🔎 Arka planda sürekli disk tarayan Windows Arama Dizinleme (WSearch) servisini kapatır (Everything kullanıyorsan harika)."; EN="🔎 Stops constant background disk indexing (great if you use fast search tools like Everything)." }
    "SvcWerSvc"             = @{ TR="📋 Bir uygulama çöktüğünde Microsoft'a otomatik hata raporu yollayan servisi kapatır."; EN="📋 Stops Windows from preparing and sending crash reports to Microsoft." }
    "SvcMapsBroker"         = @{ TR="🗺️ Kullanılmayan çevrimdışı Windows Haritalar arka plan güncelleme servisini kapatır."; EN="🗺️ Disables the unused offline Maps background download service." }
    "SvcRetailDemo"         = @{ TR="🏪 Teknoloji mağazalarındaki teşhir bilgisayarları için olan demo servisini kapatır."; EN="🏪 Disables the in-store retail demo display service." }
    "SvcRemoteRegistry"     = @{ TR="🔒 Ağ üzerinden başka cihazların kayıt defterine erişme servisini kapatarak güvenliği artırır."; EN="🔒 Disables remote network access to your Windows Registry for better security." }
    "SvcLfsvc"              = @{ TR="📍 Uygulamaların coğrafi konumunu takip etmesini sağlayan konum servisini kapatır."; EN="📍 Disables the Windows Geolocation background tracking service." }
    "SvcSpooler"            = @{ TR="🖨️ DİKKAT: Fiziksel bir yazıcın varsa bunu işaretleme! Yazıcın yoksa arka planda boşuna çalışan yazdırma kuyruğunu kapatır."; EN="🖨️ CAUTION: Leave unchecked if you use a printer! Safely stops print queue if you don't own one." }
    "SvcWbioSrvc"           = @{ TR="👆 DİKKAT: Parmak izi veya yüz tanıma (Windows Hello) kullanıyorsan işaretleme! Kullanmıyorsan güvenle kapatabilirsin."; EN="👆 CAUTION: Leave unchecked if you use fingerprint or Windows Hello face sign-in." }

    # --- Global Üst/Yan Butonlar & Araçlar (TR/EN Tam Çift Dil) ---
    "BtnVersionNotes"       = @{ TR="✨ ASTR WinUtil v34 yeniliklerini ve sürüm notlarını görüntüle."; EN="✨ View ASTR WinUtil v34 changelog and release notes." }
    "BtnThemeCycle"         = @{ TR="🎨 Temalar arasında geçiş yap: Türkiye ☾★ → Koyu → Açık → Oto."; EN="🎨 Cycle themes: Turkey ☾★ → Dark → Light → Auto." }
    "BtnZoomOut"            = @{ TR="🔍 Yazı ve arayüz boyutunu küçült (Ctrl + Fare Tekerleği de çalışır)."; EN="🔍 Zoom out interface (Ctrl + Mouse Wheel also works)." }
    "BtnZoomReset"          = @{ TR="🔄 Arayüz yakınlaştırmasını %100 varsayılana sıfırla."; EN="🔄 Reset UI zoom back to 100%." }
    "BtnZoomIn"             = @{ TR="🔎 Yazı ve arayüz boyutunu büyüt (Ctrl + Fare Tekerleği de çalışır)."; EN="🔎 Zoom in interface (Ctrl + Mouse Wheel also works)." }
    "BtnBatteryHealth"      = @{ TR="🔋 Dizüstü bilgisayarının pil sağlığını, döngü sayısını ve gerçek kapasite raporunu açar."; EN="🔋 Generates a detailed laptop battery health & wear report." }
    "BtnMiniTmRefresh"      = @{ TR="↻ Açık uygulamalar ve başlangıç listesini anlık yenile."; EN="↻ Refresh running apps and startup items now." }
    "BtnRunBenchmark"       = @{ TR="⚡ CPU, RAM ve seçili diskin hızını ölçüp 10.000 üzerinden kalibreli performans puanı verir."; EN="⚡ Benchmarks CPU, RAM, and selected drive to score your PC out of 10,000." }
    "BtnExportReport"       = @{ TR="📄 Tüm donanım, BIOS, sıcaklık ve benchmark sonuçlarını temiz bir .txt raporu olarak kaydeder."; EN="📄 Exports full hardware, BIOS, SMART, and benchmark results to a neat .txt report." }
    "BtnOemKey"             = @{ TR="🔑 Anakart BIOS'una gömülü orijinal OEM Windows ürün anahtarını görüntüler."; EN="🔑 Reveals the original OEM Windows product key embedded in your motherboard BIOS." }
    "BtnGameModeHags"       = @{ TR="🎮 Donanım Hızlandırmalı GPU Zamanlama (HAGS) ayarını tek tıkla açar veya kapatır."; EN="🎮 Toggles Hardware-Accelerated GPU Scheduling (HAGS) on or off." }
    "BtnRunShutUp10"        = @{ TR="🛡️ Resmi ve ücretsiz O&O ShutUp10++ gizlilik aracını doğrudan indirip çalıştırır."; EN="🛡️ Downloads and launches the official portable O&O ShutUp10++ privacy tool." }
    "BtnToggleAllCats"      = @{ TR="📂 Tüm uygulama kategorilerini tek tıkla daraltır veya genişletir."; EN="📂 Collapse or expand all app categories with a single click." }
    "BtnAllUninstaller"     = @{ TR="🗑 Bilgisayarında kurulu TÜM programları (katalog dışı oyun ve yazılımlar dahil) listeler ve tek tıkla PC'den kaldırır."; EN="🗑 Lists ALL programs installed on your PC (even outside the catalog) for 1-click removal." }
    "LegInstalled"          = @{ TR="● Sadece bilgisayarında halihazırda kurulu uygulamaları filtrele."; EN="● Filter to show only apps currently installed on your PC." }
    "LegOutdated"           = @{ TR="▲ Sadece yeni sürümü çıkmış, güncelleme bekleyen uygulamaları filtrele."; EN="▲ Filter to show only apps with an available update." }
    "LegNotInstalled"       = @{ TR="○ Sadece henüz kurulu olmayan uygulamaları filtrele."; EN="○ Filter to show only apps not yet installed." }
    "BtnEcoAI"              = @{ TR="🤖 Yerel yapay zeka (Ollama, LM Studio, Jan, Upscayl) ve AI geliştirme araçlarını (Claude, Cursor) tek tıkla filtreler."; EN="🤖 Filters local AI models (Ollama, LM Studio, Jan, Upscayl) and AI dev tools (Claude, Cursor) in one click." }
    "BtnExportImportApps"   = @{ TR="📤 Bu bilgisayardaki tüm WinGet uygulamalarını JSON olarak dışa aktarır veya yeni bir bilgisayarda tek tıkla geri kurar (winget export/import)."; EN="📤 Export all WinGet apps on this PC to a JSON file or bulk-import them onto another PC (winget export/import)." }
    "BtnCustomWinget"       = @{ TR="➕ Listede olmayan herhangi bir uygulamayı WinGet paket ID'si ile doğrudan kur."; EN="➕ Install any app not listed here directly by its WinGet package ID." }
    "BtnClearSearch"        = @{ TR="✕ Arama kutusunu temizle (Esc tuşu da temizler)."; EN="✕ Clear search box (Esc key also clears)." }
    "BtnSaveFavs"           = @{ TR="⭐ Şu an işaretli uygulamaları favori listen olarak kaydet; format sonrası tek tıkla çağırabilirsin."; EN="⭐ Save currently checked apps as your favorites list for 1-click re-selection later." }
    "BtnLoadFavs"           = @{ TR="⭐ Daha önce kaydettiğin favori uygulama listeni tek tıkla işaretle."; EN="⭐ Select your previously saved favorite apps in one click." }
    "BtnUninstallApps"      = @{ TR="🗑 Katalogda işaretlediğin kurulu uygulamaları sessizce PC'den kaldırır."; EN="🗑 Silently uninstalls the selected catalog apps from your PC." }
    "BtnRefreshPrivStatus"  = @{ TR="🔄 Telemetri, Reklam Kimliği, Copilot ve Etkinlik Geçmişi durumlarını Kayıt Defteri'nden yeniden okur."; EN="🔄 Re-reads Telemetry, Advertising ID, Copilot & Activity History status from the Registry." }
    "BtnRefreshNetInfo"     = @{ TR="🔄 Aktif ağ bağdaştırıcısı, Yerel IP, Ağ Geçidi ve MAC bilgisini yeniler."; EN="🔄 Refreshes active network adapter, Local IP, Gateway & MAC details." }
    "BtnCopyNetInfo"        = @{ TR="📋 Aktif ağ özetini (Adaptör, IP, Gateway, MAC) tek tıkla panoya kopyalar."; EN="📋 Copies active network summary (Adapter, IP, Gateway, MAC) to clipboard." }
    "BtnOpenHosts"          = @{ TR="📝 Windows hosts dosyasını (C:\Windows\System32\drivers\etc\hosts) Yönetici Not Defteri ile açar."; EN="📝 Opens the Windows hosts file in elevated Notepad." }
    "BtnShowPorts"          = @{ TR="🔌 Bilgisayarında dinlemede olan aktif TCP/UDP portlarını ve ilişkili süreçleri gösterir."; EN="🔌 Displays active listening TCP/UDP ports and associated process IDs." }
    "BtnGameReadiness"      = @{ TR="🎯 HAGS, Oyun Modu, Visual C++, .NET, DirectX 12 ve Nihai Performans güç planını tek pencerede denetler."; EN="🎯 Audits HAGS, Game Mode, Visual C++, .NET, DirectX 12 & Ultimate Performance power plan in one dialog." }
    "BtnCreateRestorePoint" = @{ TR="🛡 24 saatlik Windows sınırını aşarak hemen güvenli bir Sistem Geri Yükleme Noktası oluşturur."; EN="🛡 Immediately creates a System Restore Point (bypassing Windows' 24h throttle)." }
    "BtnScanDiskClean"      = @{ TR="🔍 Temp, Windows Update önbelleği, Teslim İyileştirme ve GPU Shader önbelleğinde kaç GB yer açılacağını silmeden hesaplar."; EN="🔍 Pre-calculates reclaimable space across Temp, Windows Update, Delivery Optimization & GPU Shader Cache without deleting anything." }
    "BtnRunDiskClean"       = @{ TR="🧹 Önizlemesi hesaplanan geçici önbellekleri güvenle temizler ve açılan toplam alanı gösterir."; EN="🧹 Safely cleans the scanned temporary caches and reports total freed space." }
    "BtnScanBigFolders"     = @{ TR="📊 C: sürücüsünde en çok yer kaplayan ilk 15 klasörü hızlıca listeler ve tek tıkla klasörü açmanı sağlar."; EN="📊 Quickly lists the top 15 largest folders on C: with 1-click Explorer access." }
    "BtnRunTweaks"          = @{ TR="✅ İşaretlediğin tüm ince ayar, tercih ve servis değişikliklerini güvenle uygular."; EN="✅ Safely applies all checked tweaks, preferences, and service changes." }
    "BtnAppxCleaner"        = @{ TR="🧹 Windows ile gelen gereksiz ön yüklü mağaza (AppX) uygulamalarını seçerek kaldırmanı sağlar."; EN="🧹 Lets you pick and remove unwanted pre-installed Windows Store (AppX) bloatware." }
    "BtnFormatWizard"       = @{ TR="🚀 Yeni format sonrası tek akışta: Profil seç (Oyun/İş/Minimal) → Yedek noktası al → Güvenli ayarları ve hızlı DNS'i uygula → Temel uygulamaları seçip kur."; EN="🚀 Guided post-format setup: Choose profile (Gaming/Office/Minimal) → Create restore point → Apply safe tweaks & fast DNS → Queue essential apps." }
    "BtnDryRunTweaks"       = @{ TR="👁 Hiçbir sistem değişikliği yapmadan, işaretli ayarların hangi Kayıt Defteri anahtarlarını ve servisleri değiştireceğini canlı önizler (Dry-Run)."; EN="👁 Preview exact Registry keys, current vs. target values, and services for selected tweaks without making any changes (Dry-Run)." }
    "BtnTaskCleaner"        = @{ TR="⏱ Arka planda gizlice çalışan Windows telemetri ve 3. parti güncelleyici zamanlanmış görevlerini (Task Scheduler) güvenli ve geri alınabilir şekilde yönetir."; EN="⏱ Safely disable or re-enable background Windows telemetry and 3rd-party updater Scheduled Tasks (100% reversible)." }
    "BtnAppliedChanges"     = @{ TR="📋 Bilgisayarda uygulanan tüm ayar ve servisleri tek pencerede listeler; istediğini tek tıkla tek tek geri alabilirsin."; EN="📋 Lists every active tweak & service in one window so you can revert any item individually with one click." }
    "BtnUndoSelected"       = @{ TR="↩ Yalnızca şu an işaretli olan ayarları Windows varsayılanına geri döndürür."; EN="↩ Reverts ONLY the currently checked settings back to Windows defaults." }
    "BtnUndoLastTw"         = @{ TR="↩ Yaptığın en son kayıt defteri veya ayar değişikliğini tek tıkla geri alır."; EN="↩ Undoes the single most recent registry or setting change." }
    "BtnResetAll"           = @{ TR="🔄 Tüm ince ayar ve servisleri format sonrası temiz Windows varsayılanlarına döndürür."; EN="🔄 Restores all tweaks and services back to clean post-format Windows defaults." }
    "BtnUltimateEnable"     = @{ TR="🚀 Gizli Windows 'Nihai Performans' güç planını açıp aktif eder (masaüstü PC ve oyun için ideal)."; EN="🚀 Unlocks and activates Windows 'Ultimate Performance' power plan (great for desktops)." }
    "BtnUltimateDisable"    = @{ TR="⚖ Standart Windows 'Dengeli' güç planına geri döner."; EN="⚖ Switches back to the standard Windows 'Balanced' power plan." }
    "BtnBoostInternet"      = @{ TR="⚡ Tüm DNS sunucularını ölçer, en düşük pingli olanı otomatik uygular ve DNS önbelleğini tazeler."; EN="⚡ Pings DNS servers, applies the fastest one automatically, and flushes DNS cache." }
    "BtnInstallOokla"       = @{ TR="📶 Resmi Ookla Speedtest CLI aracını WinGet ile kurarak en doğru hız ölçümünü açar."; EN="📶 Installs official Ookla Speedtest CLI via WinGet for exact speed measurements." }
    "BtnGamePing"           = @{ TR="🎮 Popüler oyun sunucularına (Valorant, CS2, LoL, Fortnite vb.) canlı gecikme (ms) testi yapar."; EN="🎮 Measures live ping (ms) to major gaming servers (Valorant, CS2, LoL, Fortnite, etc.)." }
    "BtnWifiPasswords"      = @{ TR="📶 Bilgisayarında daha önce bağlandığın Wi-Fi ağlarının kayıtlı şifrelerini gösterir."; EN="📶 Displays saved passwords for Wi-Fi networks this PC has connected to." }
    "BtnFixIconsTime"       = @{ TR="🕒 Bozuk masaüstü simge önbelleğini yeniler ve Windows saatini internetle eşitler."; EN="🕒 Refreshes broken desktop icon cache and syncs Windows clock." }
    "BtnFixIpRenew"         = @{ TR="🌐 IP adresini yenileyip DNS önbelleğini temizleyerek anlık internet takılmalarını çözer."; EN="🌐 Releases/renews IP and flushes DNS cache to fix sudden connection hiccups." }
    "BtnRestartExplorer2"   = @{ TR="🖥 Eski tarayıcı değildir! Masaüstü, görev çubuğu ve Başlat menüsünü 1–2 saniyede tazeler (yeni ayarların anında görünmesi için)."; EN="🖥 Not Internet Explorer! Refreshes your desktop, taskbar & Start menu in 1–2 seconds." }
    "BtnFixWinSxS"          = @{ TR="🧹 Eski Windows güncelleme kalıntılarını (WinSxS) temizleyip SSD'de ciddi yer açar."; EN="🧹 Cleans superseded Windows update files (WinSxS) to reclaim SSD space." }
    "BtnToolMdSched"        = @{ TR="🧪 Yeniden başlatmada RAM bellek modüllerinde donanım hatası olup olmadığını test eder."; EN="🧪 Schedules a hardware memory check for your RAM on next restart." }
    "BtnToolMrt"            = @{ TR="🛡️ Microsoft'un yerleşik Kötü Amaçlı Yazılım Temizleme Aracını (MRT) başlatır."; EN="🛡️ Launches Microsoft's built-in Malicious Software Removal Tool (MRT)." }
    "BtnToolPerfMon"        = @{ TR="📊 60 saniyelik ayrıntılı Windows performans, sürücü ve donanım sağlık raporu üretir."; EN="📊 Generates a 60-second Windows performance and hardware health report." }
    "BtnUndoLastAction"     = @{ TR="↩ En son yapılan kayıt defteri veya sistem değişikliğini tek tıkla geri alır."; EN="↩ Undoes the last registry or system change with one click." }
    "BtnBackupDrivers"      = @{ TR="💾 Bilgisayarındaki tüm 3. parti sürücüleri (DISM ile) seçtiğin klasöre yedekler; format sonrası hayat kurtarır."; EN="💾 Exports all 3rd-party Windows drivers (via DISM) to a folder for easy post-format restore." }
    "BtnStarterPack"        = @{ TR="⭐ Yeni format attıysan hiç düşünmeden başla! 7-Zip, VLC, Everything, Visual C++ AIO, .NET 8, PowerToys ve Brave gibi temel güvenli uygulamaları tek tıkla seçer."; EN="⭐ Fresh Windows install? 1-click selects essential safe starter apps (7-Zip, VLC, Everything, VC++ AIO, .NET 8, PowerToys, Brave)." }
    "BtnPlanRecommended"    = @{ TR="🟢 Hiç bilmeyenler için en güvenli plan! Bilgisayarı temizler ve hızlandırır; yazıcı, parmak izi veya hazırda bekletmeye kesinlikle dokunmaz."; EN="🟢 Safest beginner plan! Cleans and speeds up Windows without touching printers, biometrics, or hibernation." }
    "BtnPlanGaming"         = @{ TR="🎮 Oyuncular için maksimum akıcılık! Önerilen ayarlara ek olarak güç kısıtlaması, Game DVR, Nagle gecikmesi, 1:1 fare ve NVMe SysMain ayarlarını seçer."; EN="🎮 Maximum gaming responsiveness! Adds CPU unthrottling, Game DVR off, Nagle off, 1:1 raw mouse, and NVMe SysMain off." }
    "BtnPlanOffice"         = @{ TR="💼 Laptop ve ofis kullanıcıları için pil dostu plan! Pil ömrünü, uyku/hazırda bekletmeyi, yazıcıyı ve Windows Hello'yu tamamen korur."; EN="💼 Battery-friendly laptop & office plan! Preserves battery life, hibernation, printers, and Windows Hello." }
    "BtnPlanAdvanced"       = @{ TR="🔴 İLERİ SEVİYE: Tüm performans ve servis ayarlarıyla birlikte Hazırda Bekletme (15–20 GB), Yazıcı ve Biyometrik servislerini de seçer. Onay ister."; EN="🔴 ADVANCED: Selects all performance & service tweaks including Hibernation (15–20 GB), Print Spooler, and Biometrics. Asks confirmation." }
    "BtnScanTweakStatus"    = @{ TR="🔍 Bilgisayarında şu an hangi Windows 11 ayarlarının ve servislerinin zaten uygulanmış olduğunu tarayıp yanlarına yeşil [AKTİF] etiketi ekler."; EN="🔍 Scans your live Windows registry & services and tags already-applied tweaks with a green [ACTIVE] badge." }
    "BtnDlWin11Iso"         = @{ TR="⬇ Microsoft'un resmi Windows 11 ISO ve Medya Oluşturma Aracı indirme sayfasını tarayıcında açar (%100 resmi)."; EN="⬇ Opens Microsoft's official Windows 11 ISO & Media Creation Tool download page (100% official)." }
    "BtnDlWin11Ltsc"        = @{ TR="🏢 Microsoft Evaluation Center'ın resmi Windows 11 Enterprise LTSC değerlendirme sayfasını açar."; EN="🏢 Opens Microsoft Evaluation Center's official Windows 11 Enterprise LTSC page." }
    "BtnDlRufus"            = @{ TR="💾 Format USB'si hazırlamak için en popüler ücretsiz araç olan Rufus'un resmi sitesini açar."; EN="💾 Opens the official Rufus website to create bootable Windows 11 USB drives." }
    "BtnCheckLicense"       = @{ TR="🔑 Windows'un yerleşik resmi lisans aracını (slmgr) kullanarak lisans türünü ve etkinleştirme durumunu görüntüler."; EN="🔑 Uses Windows' built-in official license manager (slmgr) to display license channel and activation status." }
    "BtnOpenActivation"     = @{ TR="⚙ Kendi yasal ürün anahtarını girmek veya dijital lisansını doğrulamak için Windows Etkinleştirme Ayarları'nı açar."; EN="⚙ Opens Windows Activation Settings to enter your legal product key or verify your digital license." }
    "BtnRestoreDrivers"     = @{ TR="📥 Daha önce yedeklediğin sürücü klasörünü tek tıkla (pnputil ile) sisteme geri yükler."; EN="📥 Restores your previously backed-up driver folder in one click via pnputil." }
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
    $isTR = ($script:Lang -eq "TR")
    $appliedCnt = @(Get-LogicalCheckBoxes $TabTweaks | Where-Object { $_.IsChecked }).Count
    if ($appliedCnt -eq 0) {
        $ProfileInfoBorder.BorderBrush = New-Brush "#F59E0B"
        $LblTweakHint.Text = if ($isTR) { "⚠ Uygulamak için önce en az bir ayar seçin veya üstten bir Hazır Plan seçin." } else { "⚠ Select at least one tweak or choose a preset plan above first." }
        Write-Log ($(if ($isTR) { "Uygulanacak ayar seçilmedi." } else { "No tweaks selected to apply." })) "WARN"
        return
    }
    $origBtnTxt = $BtnRunTweaks.Content
    $BtnRunTweaks.IsEnabled = $false
    $BtnRunTweaks.Content = if ($isTR) { "⏳ Uygulanıyor ($appliedCnt)..." } else { "⏳ Applying ($appliedCnt)..." }
    $ProfileInfoBorder.BorderBrush = New-Brush "#38BDF8"
    $LblTweakHint.Text = if ($isTR) { "⏳ $appliedCnt seçili ayar ve servis uygulanıyor, lütfen bekleyin..." } else { "⏳ Applying $appliedCnt selected tweak(s) & service(s), please wait..." }
    Update-UI
    try {
    if ($TwRestorePoint.IsChecked -and (Need-Admin "Restore Point")) { Invoke-CreateSafeRestorePoint "ASTR WinUtil v34 (Ayarlar)" }
    if ($TwTempFiles.IsChecked) { Get-ChildItem $env:TEMP -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer -and $_.LastWriteTime -lt (Get-Date).AddDays(-1) } | ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue }; Write-Log "Temp cleaned." "OK" }
    if ($TwEndTaskRightClick.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 1 }
    if ($TwFolderDiscovery.IsChecked) { Set-Reg "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType" "NotSpecified" "String" }
    if ($DbExplorerHome.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" "LaunchTo" 1 }
    if ($TwClassicRightClick.IsChecked) { Set-Reg "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" "(Default)" "" "String" }
    if ($TwSearchIndexing.IsChecked -and (Need-Admin "WSearch")) { Stop-Service WSearch -Force -ErrorAction SilentlyContinue; Set-Service WSearch -StartupType Disabled -ErrorAction SilentlyContinue }
    if ($TwDiskCleanup.IsChecked) { Start-Process cleanmgr.exe }
    if ($PrefDarkTheme.IsChecked) {
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0
        Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0
    }
    if ($PrefFileExt.IsChecked)           { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 0 }
    if ($PrefHiddenFiles.IsChecked)       { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 1 }
    if ($PrefGameMode.IsChecked)          { Set-Reg "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled" 1 }
    if ($PrefMouseAccel.IsChecked)        { Set-Reg "HKCU:\Control Panel\Mouse" "MouseSpeed" "0" "String"; Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold1" "0" "String"; Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold2" "0" "String" }
    if ($PrefNumLock.IsChecked)           { Set-Reg "HKCU:\Control Panel\Keyboard" "InitialKeyboardIndicators" "2" "String" }
    if ($PrefScrollbarsVisible.IsChecked) { Set-Reg "HKCU:\Control Panel\Accessibility" "DynamicScrollbars" 0 }
    if ($PrefTaskbarCentered.IsChecked)   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" 1 }
    if ($PrefTaskbarSearchIcon.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" 1 }
    if ($PrefTaskbarTaskView.IsChecked)   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 1 }
    if ($PrefWindowSnapping.IsChecked)    { Set-Reg "HKCU:\Control Panel\Desktop" "WindowArrangementActive" "1" "String" }
    if ($PrefLockScreenDisable.IsChecked -and $script:IsAdmin) { Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization" "NoLockScreen" 1 }
    if ($TwPowerThrottling.IsChecked -and (Need-Admin "PowerThrottling")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 1 }
    if ($TwUsbPciePower.IsChecked -and (Need-Admin "PCIe/USB")) { powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>&1|Out-Null; powercfg /setactive SCHEME_CURRENT 2>&1|Out-Null }
    if ($TwPrioritySep.IsChecked -and (Need-Admin "Win32PrioritySeparation")) { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 38 }
    if ($TwGameDvrOff.IsChecked) { Set-Reg "HKCU:\Software\Microsoft\GameBar" "AllowAutoGameMode" 1; Set-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0 }
    if ($TwMenuDelay.IsChecked) { Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "0" "String"; Set-Reg "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "506" "String" }
    if ($TwNagleOff.IsChecked -and (Need-Admin "Nagle")) { Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue | ForEach-Object { [void](Set-Reg $_.PSPath "TCPNoDelay" 1); [void](Set-Reg $_.PSPath "TcpAckFrequency" 1) } }
    if ($TwHiberOff.IsChecked -and (Need-Admin "Hibernation")) { powercfg -h off 2>&1|Out-Null }
    foreach ($svcMap in @(@{B=$SvcDiagTrack;S="DiagTrack"},@{B=$SvcWapPush;S="dmwappushservice"},@{B=$SvcSysMain;S="SysMain"},@{B=$SvcWerSvc;S="WerSvc"},@{B=$SvcMapsBroker;S="MapsBroker"},@{B=$SvcRetailDemo;S="RetailDemo"},@{B=$SvcRemoteRegistry;S="RemoteRegistry"},@{B=$SvcLfsvc;S="lfsvc"},@{B=$SvcSpooler;S="Spooler"},@{B=$SvcWbioSrvc;S="WbioSrvc"})) {
        if ($svcMap.B.IsChecked -and (Need-Admin $svcMap.S)) { Stop-Service $svcMap.S -Force -ErrorAction SilentlyContinue; Set-Service $svcMap.S -StartupType Disabled -ErrorAction SilentlyContinue; Write-Log "$($svcMap.S) disabled." "OK" }
    }
    $appliedBoxNames = @(Get-LogicalCheckBoxes $TabTweaks | Where-Object { $_.IsChecked -and $_.Name } | ForEach-Object { $_.Name })
    if (Get-Command Save-AppliedTweakHistory -ErrorAction SilentlyContinue) { Save-AppliedTweakHistory -AddKeys $appliedBoxNames }
    $BtnScanTweakStatus.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    $ProfileInfoBorder.BorderBrush = New-Brush "#22C55E"
    $LblTweakHint.Text = if ($isTR) { "✓ $appliedCnt ayar başarıyla uygulandı ve [AKTİF] durumları güncellendi — tam etki için yeniden başlatma önerilir." } else { "✓ $appliedCnt tweak(s) applied and [ACTIVE] status refreshed — a reboot is recommended for full effect." }
    Write-Log ($(if ($isTR) { "$appliedCnt ayar başarıyla uygulandı ve durumlar doğrulandı." } else { "$appliedCnt tweak(s) applied and verified." })) "DONE"
    } catch {
        $ProfileInfoBorder.BorderBrush = New-Brush "#EF4444"
        $LblTweakHint.Text = if ($isTR) { "✕ Ayar uygulanırken beklenmeyen hata: $($_.Exception.Message)" } else { "✕ Unexpected error while applying tweaks: $($_.Exception.Message)" }
        Write-Log ($(if ($isTR) { "Ayar uygulama hatası: $($_.Exception.Message)" } else { "Tweak apply error: $($_.Exception.Message)" })) "ERR"
    } finally {
        $BtnRunTweaks.Content = $origBtnTxt
        $BtnRunTweaks.IsEnabled = $true
    }
})

$BtnUndoSelected.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $checkedBoxes = @(Get-LogicalCheckBoxes $TabTweaks | Where-Object { $_.IsChecked -and $_.Name })
    if ($checkedBoxes.Count -eq 0) {
        $ProfileInfoBorder.BorderBrush = New-Brush "#F59E0B"
        $LblTweakHint.Text = if ($isTR) { "⚠ Geri almak için önce ayar seçin veya üstten '📋 Değişiklikler / Geri Al' penceresini açın." } else { "⚠ Select tweaks to undo first, or open '📋 Applied Changes / Undo' above." }
        Write-Log ($(if ($isTR) { "Geri alınacak ayar seçilmedi." } else { "No tweaks selected to undo." })) "WARN"
        return
    }
    $revertedNames = New-Object System.Collections.Generic.List[string]
    foreach ($cb in $checkedBoxes) {
        $revLabel = Invoke-UndoSingleTweak -Key $cb.Name
        if ($revLabel) {
            [void]$revertedNames.Add($revLabel)
            Write-Log ($(if ($isTR) { "↩ Geri alındı: $revLabel" } else { "↩ Reverted: $revLabel" })) "OK"
        }
    }
    $BtnScanTweakStatus.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    Update-UndoCountLabel
    if ($revertedNames.Count -gt 0) {
        $preview = if ($revertedNames.Count -le 4) { $revertedNames -join ", " } else { (($revertedNames[0..3]) -join ", ") + $(if ($isTR) { " (+$($revertedNames.Count - 4) diğer)" } else { " (+$($revertedNames.Count - 4) more)" }) }
        $ProfileInfoBorder.BorderBrush = New-Brush "#F59E0B"
        $LblTweakHint.Text = if ($isTR) { "↩ Geri alındı ($($revertedNames.Count)): $preview" } else { "↩ Reverted ($($revertedNames.Count)): $preview" }
        Write-Log ($(if ($isTR) { "Toplam $($revertedNames.Count) ayar geri alındı: $($revertedNames -join ', ')" } else { "Reverted $($revertedNames.Count) setting(s): $($revertedNames -join ', ')" })) "DONE"
    } else {
        $ProfileInfoBorder.BorderBrush = New-Brush "#94A3B8"
        $LblTweakHint.Text = if ($isTR) { "Seçili kutular tek seferlik araç (Yedek/Temp/Disk Temizleyici) olduğu için geri alınacak kayıt defteri değişikliği yok." } else { "Selected items are one-time tools (Backup/Temp/Disk Cleanup) with no reversible setting." }
    }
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
    if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34", "YesNo", "Warning") -ne "Yes") { return }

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
        Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold1" "6" "String"
        Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold2" "10" "String"

        if ($script:IsAdmin) {
            Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 0
            Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 2
            try { powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>&1 | Out-Null } catch {}
            try { powercfg -h on 2>&1 | Out-Null } catch {}
            $svcDefaults = Get-ServiceDefaultStartType
            foreach ($svcName in $svcDefaults.Keys) {
                try {
                    Set-Service -Name $svcName -StartupType $svcDefaults[$svcName] -ErrorAction SilentlyContinue
                    if ($svcDefaults[$svcName] -eq "Automatic") { Start-Service -Name $svcName -ErrorAction SilentlyContinue }
                } catch {}
            }
        }
        try { if (Test-Path $script:AppliedTweaksPath) { Remove-Item $script:AppliedTweaksPath -Force -ErrorAction SilentlyContinue } } catch {}
        $BtnScanTweakStatus.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        $ProfileInfoBorder.BorderBrush = New-Brush "#22C55E"
        $LblTweakHint.Text = if ($isTR) { "✓ $osLabel format sonrası ilk haline döndürüldü ve değişiklik geçmişi temizlendi." } else { "✓ Restored fresh $osLabel defaults and cleared change history." }
        Write-Log ($(if ($isTR) { "$osLabel format sonrası ilk haline döndürüldü!" } else { "Restored fresh $osLabel defaults!" })) "DONE"
    } finally {
        Hide-BusyOverlay
        Update-UndoCountLabel
    }
    $askExp = if ($isTR) { "Görsel değişikliklerin (görev çubuğu hizalaması vb.) hemen uygulanması için Masaüstü Arayüzü (explorer.exe) 1-2 saniyeliğine yenilensin mi?" } else { "Refresh Desktop UI (explorer.exe) now so visual changes apply immediately?" }
    if ([System.Windows.MessageBox]::Show($askExp, "ASTR WinUtil v34", "YesNo", "Question") -eq "Yes") {
        Restart-ExplorerNow
    }
})

$BtnUltimateEnable.Add_Click({ if (Need-Admin "Ultimate Power") { $dup = (powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1) -join " "; if ($dup -match "([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})") { powercfg /setactive $matches[1] 2>&1 | Out-Null } else { powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>&1 | Out-Null }; $np = Get-ActivePowerPlanShort; $TxtLivePower.Text = if ($script:Lang -eq "TR") { "⚡ Güç: $np" } else { "⚡ Power: $np" }; Write-Log "Power plan ON: $np" "OK" } })
$BtnUltimateDisable.Add_Click({ powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>&1|Out-Null; Write-Log $(if ($script:Lang -eq "TR") { "Dengeli güç planı açıldı." } else { "Balanced power plan ON." }) "OK" })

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
$BtnFixWinget.Add_Click({ $wgExe = Ensure-WinGetReady; if ($wgExe) { Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil: WinGet kaynaklari sifirlanip guncelleniyor...' -ForegroundColor Cyan; & '$wgExe' source reset --force; & '$wgExe' source update`"" } })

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
    $wgBk = Resolve-WinGetExe; if($ChkBkWinget.IsChecked -and $wgBk){ & $wgBk export -o (Join-Path $dest "winget_paketler.json") --accept-source-agreements 2>$null | Out-Null; Write-Log "winget_paketler.json OK." "OK" }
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
        $req.UserAgent = "ASTR-WinUtil/34"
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

# --- PC'DEKİ TÜM YÜKLÜ UYGULAMALAR KALDIRICISI (Katalog Dışı Dahil) ---
$BtnAllUninstaller.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $uWin = New-Object System.Windows.Window
    $uWin.Title = if ($isTR) { "ASTR WinUtil v34 — Yüklü Uygulamaları Kaldır (Tüm PC)" } else { "ASTR WinUtil v34 — Uninstall Installed Apps (Full PC)" }
    $uWin.Width = 780; $uWin.Height = 600
    $uWin.WindowStartupLocation = "CenterOwner"; $uWin.Owner = $window
    $uWin.Background = New-Brush "#111318"; $uWin.Foreground = New-Brush "#F1F5F9"
    $uWin.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $root = New-Object System.Windows.Controls.Grid
    $root.Margin = "14"
    $r0 = New-Object System.Windows.Controls.RowDefinition; $r0.Height = "Auto"
    $r1 = New-Object System.Windows.Controls.RowDefinition; $r1.Height = "*"
    $r2 = New-Object System.Windows.Controls.RowDefinition; $r2.Height = "Auto"
    [void]$root.RowDefinitions.Add($r0); [void]$root.RowDefinitions.Add($r1); [void]$root.RowDefinitions.Add($r2)

    $top = New-Object System.Windows.Controls.DockPanel; $top.Margin = "0,0,0,10"
    $lblTitle = New-Object System.Windows.Controls.TextBlock
    $lblTitle.FontSize = 14; $lblTitle.FontWeight = "Bold"; $lblTitle.Foreground = New-Brush "#F8FAFC"
    $lblTitle.VerticalAlignment = "Center"
    [System.Windows.Controls.DockPanel]::SetDock($lblTitle, "Left")

    $rightBox = New-Object System.Windows.Controls.StackPanel; $rightBox.Orientation = "Horizontal"; $rightBox.HorizontalAlignment = "Right"
    $lblS = New-Object System.Windows.Controls.TextBlock
    $lblS.Text = if ($isTR) { "Ara:" } else { "Search:" }
    $lblS.Foreground = New-Brush "#CBD5E1"; $lblS.VerticalAlignment = "Center"; $lblS.Margin = "0,0,6,0"
    $txtS = New-Object System.Windows.Controls.TextBox
    $txtS.Width = 220; $txtS.Background = New-Brush "#1A1E28"; $txtS.Foreground = New-Brush "#FFFFFF"
    $txtS.BorderBrush = New-Brush "#3F4654"; $txtS.Padding = "7,4"; $txtS.FontSize = 12; $txtS.Margin = "0,0,6,0"
    $btnRef = New-Object System.Windows.Controls.Button
    $btnRef.Content = if ($isTR) { "↻ Yenile" } else { "↻ Refresh" }
    $btnRef.Background = New-Brush "#1E222B"; $btnRef.Foreground = New-Brush "#F1F5F9"; $btnRef.BorderBrush = New-Brush "#3F4654"
    $btnRef.Padding = "10,4"; $btnRef.Cursor = "Hand"
    [void]$rightBox.Children.Add($lblS); [void]$rightBox.Children.Add($txtS); [void]$rightBox.Children.Add($btnRef)
    [System.Windows.Controls.DockPanel]::SetDock($rightBox, "Right")
    [void]$top.Children.Add($lblTitle); [void]$top.Children.Add($rightBox)
    [System.Windows.Controls.Grid]::SetRow($top, 0); [void]$root.Children.Add($top)

    $sv = New-Object System.Windows.Controls.ScrollViewer; $sv.VerticalScrollBarVisibility = "Auto"
    $listPanel = New-Object System.Windows.Controls.StackPanel
    $sv.Content = $listPanel
    [System.Windows.Controls.Grid]::SetRow($sv, 1); [void]$root.Children.Add($sv)

    $foot = New-Object System.Windows.Controls.TextBlock
    $foot.Text = if ($isTR) { "İpucu: Kaldırma işlemi uygulamanın kendi resmi kaldırıcısını başlatır. Katalog uygulamalarını ana ekrandan da toplu kaldırabilirsiniz." } else { "Tip: Launches each app's official uninstaller. You can also batch-uninstall catalog apps from the main screen." }
    $foot.FontSize = 10.8; $foot.Foreground = New-Brush "#94A3B8"; $foot.Margin = "0,8,0,0"
    [System.Windows.Controls.Grid]::SetRow($foot, 2); [void]$root.Children.Add($foot)

    $uWin.Content = $root

    $allRows = New-Object System.Collections.Generic.List[object]
    $loadInstalled = {
        $listPanel.Children.Clear()
        $allRows.Clear()
        $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $rawList = New-Object System.Collections.Generic.List[object]
        $regPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
            "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
        )
        foreach ($rp in $regPaths) {
            try {
                foreach ($it in (Get-ItemProperty -Path $rp -ErrorAction SilentlyContinue)) {
                    if ($it.SystemComponent -eq 1) { continue }
                    if (-not $it.DisplayName -or $it.DisplayName.Trim().Length -lt 2) { continue }
                    $uCmd = if ($it.UninstallString) { $it.UninstallString } elseif ($it.QuietUninstallString) { $it.QuietUninstallString } else { $null }
                    if (-not $uCmd) { continue }
                    $nm = $it.DisplayName.Trim()
                    if (-not $seen.Add($nm)) { continue }
                    $szMb = if ($it.EstimatedSize -and $it.EstimatedSize -gt 0) { "$([math]::Round($it.EstimatedSize / 1024.0, 1)) MB" } else { "" }
                    $meta = (@($it.Publisher, $it.DisplayVersion, $szMb) | Where-Object { $_ -and "$_".Trim() -ne "" }) -join " • "
                    $rawList.Add([PSCustomObject]@{ Name = $nm; Meta = $meta; Cmd = "$uCmd" })
                }
            } catch {}
        }
        $sorted = @($rawList | Sort-Object Name)
        $lblTitle.Text = if ($isTR) { "🗑 PC'de Kurulu Uygulamalar ($($sorted.Count))" } else { "🗑 Installed PC Apps ($($sorted.Count))" }

        foreach ($app in $sorted) {
            $card = New-Object System.Windows.Controls.Border
            $card.Background = New-Brush "#161B26"; $card.BorderBrush = New-Brush "#262B36"; $card.BorderThickness = "1"
            $card.CornerRadius = "7"; $card.Padding = "10,7"; $card.Margin = "0,0,4,6"
            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = "*"
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "Auto"
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1)

            $info = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock; $t1.Text = $app.Name; $t1.FontSize = 12.5; $t1.FontWeight = "SemiBold"; $t1.Foreground = New-Brush "#F8FAFC"
            $t2 = New-Object System.Windows.Controls.TextBlock; $t2.Text = if ($app.Meta) { $app.Meta } else { "Windows App" }; $t2.FontSize = 10.5; $t2.Foreground = New-Brush "#94A3B8"; $t2.Margin = "0,2,0,0"
            [void]$info.Children.Add($t1); [void]$info.Children.Add($t2)
            [System.Windows.Controls.Grid]::SetColumn($info, 0); [void]$g.Children.Add($info)

            $btnDel = New-Object System.Windows.Controls.Button
            $btnDel.Content = if ($isTR) { "🗑 Kaldır" } else { "🗑 Uninstall" }
            $btnDel.Background = New-Brush "#7F1D1D"; $btnDel.Foreground = New-Brush "#FFFFFF"; $btnDel.BorderBrush = New-Brush "#EF4444"
            $btnDel.Padding = "12,5"; $btnDel.FontSize = 11; $btnDel.FontWeight = "SemiBold"; $btnDel.VerticalAlignment = "Center"; $btnDel.Cursor = "Hand"
            $btnDel.Tag = $app
            $btnDel.Add_Click({
                $a = $this.Tag
                $qMsg = if ($script:Lang -eq "TR") { "'$($a.Name)' uygulamasını kaldırmak istiyor musunuz?" } else { "Uninstall '$($a.Name)'?" }
                if ([System.Windows.MessageBox]::Show($qMsg, "ASTR WinUtil v34", "YesNo", "Warning") -ne "Yes") { return }
                try {
                    Write-Log ($(if ($script:Lang -eq "TR") { "Kaldırılıyor: $($a.Name)..." } else { "Uninstalling: $($a.Name)..." })) "INFO"
                    $cmdLine = $a.Cmd.Trim()
                    if ($cmdLine -match '(?i)msiexec(?:\.exe)?\s+(.*)$') {
                        $msiArgs = $matches[1]
                        # v34: yalnizca /I{GUID} veya /X{GUID} kalibini donustur; /I "dosya.msi" komutlarina dokunma
                        if ($msiArgs -match '(?i)^\s*/I\s*(\{[0-9A-Fa-f-]+\})') {
                            $msiArgs = ($msiArgs -replace '(?i)^\s*/I\s*(\{[0-9A-Fa-f-]+\})', '/X$1') + ' /qn /norestart'
                        } elseif ($msiArgs -match '(?i)^\s*/X\s*(\{[0-9A-Fa-f-]+\})') {
                            $msiArgs = $msiArgs + ' /qn /norestart'
                        }
                        Start-Process -FilePath "msiexec.exe" -ArgumentList $msiArgs -Wait
                    } else {
                        Start-Process -FilePath "cmd.exe" -ArgumentList "/s /c `"$cmdLine`"" -Wait
                    }
                    Write-Log ($(if ($script:Lang -eq "TR") { "Kaldırma işlemi tamamlandı: $($a.Name)" } else { "Uninstall finished: $($a.Name)" })) "OK"
                    & $loadInstalled
                } catch {
                    Write-Log ($(if ($script:Lang -eq "TR") { "Kaldırma hatası ($($a.Name)): $($_.Exception.Message)" } else { "Uninstall error ($($a.Name)): $($_.Exception.Message)" })) "ERR"
                }
            }.GetNewClosure())
            [System.Windows.Controls.Grid]::SetColumn($btnDel, 1); [void]$g.Children.Add($btnDel)

            $card.Child = $g
            [void]$listPanel.Children.Add($card)
            $allRows.Add(@{ Card = $card; Search = ($app.Name + " " + $app.Meta).ToLowerInvariant() })
        }
    }

    $txtS.Add_TextChanged({
        $q = $txtS.Text.Trim().ToLowerInvariant()
        foreach ($r in $allRows) {
            $r.Card.Visibility = if ([string]::IsNullOrEmpty($q) -or $r.Search.Contains($q)) { "Visible" } else { "Collapsed" }
        }
    }.GetNewClosure())
    $btnRef.Add_Click({ & $loadInstalled }.GetNewClosure())

    & $loadInstalled
    [void]$uWin.ShowDialog()
})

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
    $res = [System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34", "YesNo", "Warning")
    if ($res -ne "Yes") { return }
    if (-not (Ensure-WinGetReady)) { return }

    $script:CancelInstall = $false
    $script:BusyOperation = $true
    $InstallProgressBorder.Visibility = "Visible"
    $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
    $BarInstallProgress.Foreground = New-Brush "#F59E0B"
    $BarInstallProgress.Value = 0
    $BtnCancelInstall.Visibility = "Visible"
    $BtnRetryFailed.Visibility   = "Collapsed"
    $BtnCloseProgress.Visibility = "Collapsed"
    $BtnUninstallApps.IsEnabled = $false
    $total = $sel.Count; $idx = 0; $okCnt = 0
    $removedIds = New-Object System.Collections.Generic.List[string]
    try {
        foreach ($entry in $sel) {
            if ($script:CancelInstall) { Write-Log ($(if ($isTR) { "Kaldırma kullanıcı tarafından iptal edildi." } else { "Uninstall canceled by user." })) "WARN"; break }
            $idx++
            $app = $entry.App
            $pct = [math]::Round((($idx - 1) / $total) * 100, 0)
            $TxtInstallProgress.Text = if ($isTR) { "Kaldırılıyor ($idx/$total): $($app.Name)..." } else { "Uninstalling ($idx/$total): $($app.Name)..." }
            $TxtInstallPct.Text = "$pct%"
            $BarInstallProgress.Value = $pct
            Update-UI

            $wgSrc = if ($app.Source) { $app.Source } else { "winget" }
            $xFlags = Get-WinGetExtraFlags
            # Aşama 1: WinGet sessiz kaldırma
            $uRes = Invoke-WinGetNonBlocking -ArgList (@("uninstall","-e","--id",$app.Id,"--source",$wgSrc,"--silent") + $xFlags + @("--accept-source-agreements"))
            if ($script:CancelInstall) { break }
            $uOk = ($uRes.ExitCode -in @(0, 1641, 3010)) -or ($uRes.Output -match "Successfully uninstalled|Başarıyla kaldırıldı")
            # Aşama 2: Kaynak kısıtsız + etkileşimli WinGet kaldırma (ARP/Store eşleşmeleri için)
            if (-not $uOk -and -not $script:CancelInstall) {
                Write-Log ($(if($isTR){"$($app.Name): Sessiz kaldırma kodu $($uRes.ExitCode), etkileşimli WinGet modu deneniyor..."}else{"$($app.Name): Silent uninstall code $($uRes.ExitCode), retrying interactive WinGet..."})) "INFO"
                $uRes = Invoke-WinGetNonBlocking -ArgList @("uninstall","-e","--id",$app.Id,"--accept-source-agreements")
                if ($script:CancelInstall) { break }
                $uOk = ($uRes.ExitCode -in @(0, 1641, 3010)) -or ($uRes.Output -match "Successfully uninstalled|Başarıyla kaldırıldı")
            }
            # Aşama 3: WinGet dışında (elle .exe/.msi ile) kurulmuş uygulamalar için Windows Kayıt Defteri resmi kaldırıcı yedeği
            if (-not $uOk -and -not $script:CancelInstall) {
                $regCmd = $null
                $cleanTarget = Normalize-AppToken $app.Name
                $aliasList = if ($script:AppAliases.ContainsKey($app.Id)) { @($script:AppAliases[$app.Id]) } else { @() }
                foreach ($rp in @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*","HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*","HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*")) {
                    if ($regCmd) { break }
                    try {
                        foreach ($it in (Get-ItemProperty -Path $rp -ErrorAction SilentlyContinue)) {
                            if (-not $it.DisplayName) { continue }
                            $dn = $it.DisplayName.Trim()
                            $dnLow = $dn.ToLowerInvariant()
                            $dnNorm = Normalize-AppToken $dn
                            $matched = ($cleanTarget.Length -ge 4 -and ($dnNorm -eq $cleanTarget -or $dnLow.StartsWith($cleanTarget + " ") -or $dnLow -eq $cleanTarget))
                            if (-not $matched) {
                                foreach ($al in $aliasList) {
                                    if ($al -eq "git") { if ($dn -match '^Git(\s|$|-|\()') { $matched = $true; break } }
                                    elseif ($dnLow.Contains($al)) { $matched = $true; break }
                                }
                            }
                            if ($matched) {
                                $candCmd = if ($it.UninstallString) { $it.UninstallString } elseif ($it.QuietUninstallString) { $it.QuietUninstallString } else { $null }
                                if ($candCmd) { $regCmd = "$candCmd".Trim(); break }
                            }
                        }
                    } catch {}
                }
                if ($regCmd) {
                    Write-Log ($(if($isTR){"$($app.Name): WinGet eşleşmedi, Windows resmi kaldırıcısı başlatılıyor..."}else{"$($app.Name): Not matched in WinGet, launching official Windows uninstaller..."})) "INFO"
                    try {
                        if ($regCmd -match '(?i)msiexec(?:\.exe)?\s+(.*)$') {
                            $msiArgs = $matches[1]
                            if ($msiArgs -match '(?i)^\s*/I\s*(\{[0-9A-Fa-f-]+\})') {
                                $msiArgs = ($msiArgs -replace '(?i)^\s*/I\s*(\{[0-9A-Fa-f-]+\})', '/X$1') + ' /qn /norestart'
                            } elseif ($msiArgs -match '(?i)^\s*/X\s*(\{[0-9A-Fa-f-]+\})') {
                                $msiArgs = $msiArgs + ' /qn /norestart'
                            }
                            $rpProc = Start-Process -FilePath "msiexec.exe" -ArgumentList $msiArgs -Wait -PassThru
                        } else {
                            $rpProc = Start-Process -FilePath "cmd.exe" -ArgumentList "/s /c `"$regCmd`"" -Wait -PassThru
                        }
                        if ($rpProc -and $rpProc.ExitCode -in @(0, 1641, 3010)) { $uOk = $true }
                    } catch {}
                }
            }
            if ($uOk) {
                $okCnt++
                $entry.Installed = $false
                $entry.Outdated  = $false
                $entry.Box.IsChecked = $false
                [void]$removedIds.Add($app.Id)
                Write-Log "$($app.Name) -> UNINSTALLED" "OK"
            } else {
                $errDetail = Get-WinGetCleanErrorLine -RawOutput $uRes.Output
                $detailSuffix = if ($errDetail) { " | $errDetail" } else { "" }
                Write-Log "$($app.Name) -> Uninstall code $($uRes.ExitCode)$detailSuffix" "WARN"
            }
            $pctDone = [math]::Round(($idx / $total) * 100, 0)
            $BarInstallProgress.Value = $pctDone
            $TxtInstallPct.Text = "$pctDone%"
            Update-UI
        }
        $BtnCancelInstall.Visibility = "Collapsed"
        $BtnCloseProgress.Visibility = "Visible"
        if ($script:CancelInstall) {
            $InstallProgressBorder.BorderBrush = New-Brush "#F59E0B"
            $BarInstallProgress.Foreground = New-Brush "#F59E0B"
            $TxtInstallProgress.Text = if ($isTR) { "✕ Kaldırma iptal edildi ($okCnt / $total)" } else { "✕ Uninstall canceled ($okCnt / $total)" }
        } else {
            $InstallProgressBorder.BorderBrush = New-Brush "#22C55E"
            $BarInstallProgress.Foreground = New-Brush "#22C55E"
            $TxtInstallProgress.Text = if ($isTR) { "✓ Kaldırma tamamlandı: $okCnt / $total" } else { "✓ Uninstall complete: $okCnt / $total" }
            $TxtInstallPct.Text = "100%"; $BarInstallProgress.Value = 100
        }
        Update-SelectedCount
        Invoke-ScanInstalled
        if ($removedIds.Count -gt 0) {
            $reCmd = (@($removedIds) | ForEach-Object { "winget install -e --id $_" }) -join " ; "
            Write-Log ($(if ($isTR) { "Geri kurmak isterseniz: $reCmd" } else { "To reinstall later: $reCmd" })) "INFO"
        }
    } finally {
        $script:BusyOperation = $false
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
            "  ASTR WinUtil v34 — Sistem & Performans Raporu",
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
    $null = Save-TextFileNoBom -Path $script:FavFile -Text ($ids | ConvertTo-Json)
    Write-Log ($(if ($isTR) { "$($ids.Count) uygulama favorilere kaydedildi." } else { "Saved $($ids.Count) app(s) to favorites." })) "OK"
})

$BtnLoadFavs.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if (-not (Test-Path $script:FavFile)) {
        Write-Log ($(if ($isTR) { "Henüz kayıtlı favori liste yok." } else { "No saved favorites yet." })) "WARN"
        return
    }
    try { $ids = @(Get-Content -Path $script:FavFile -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { $ids = @() }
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

$script:RemoteNewVersion = 0
$BtnVersionNotes.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if ($script:RemoteNewVersion -gt $script:AppVersion) {
        $updMsg = if ($isTR) {
            "GitHub'da yeni sürüm hazır: ASTR WinUtil v$($script:RemoteNewVersion)!`r`n`r`nŞimdi mevcut pencere kapatılıp doğrudan yeni sürümle yeniden başlatılsın mı?"
        } else {
            "A newer version is available on GitHub: ASTR WinUtil v$($script:RemoteNewVersion)!`r`n`r`nClose this window and relaunch directly with the latest version now?"
        }
        if ([System.Windows.MessageBox]::Show($updMsg, "ASTR WinUtil v34", "YesNo", "Question") -eq "Yes") {
            $cmd = "irm 'https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1?v=$($script:RemoteNewVersion)' | iex"
            Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"$cmd`"" -Verb RunAs
            $window.Close()
            return
        }
    }
    $notes = if ($isTR) {
        "ASTR WinUtil v34 — Yenilikler:`r`n• Tek sürüm kaynağı: # VERSION artık 34; güncelleme kontrolü, rozet ve UserAgent aynı değerden beslenir`r`n• Güvenlik & Kararlılık: msiexec kaldırma komutları yalnızca /I{GUID} kalıbında dönüştürülür (+ /qn /norestart), WinGet iptalinde kurucu süreç ağacı da kapatılır (taskkill /T), WinGet JSON içe aktarma tırnak kaçışı düzeltildi ve kurulum öncesi paket listesi önizlemesi eklendi`r`n• Toplu güncelleme (upgrade --all) artık ilerleme çubuğu + iptal destekli çalışır; Windows Update servisleri (wuauserv/bits) temizlikte hata olsa bile geri başlatılır`r`n• Geri alma iyileştirmeleri: fare ivmesi eşikleri (MouseThreshold1/2) ve servislerin gerçek varsayılan başlangıç türleri geri gelir; O&O ShutUp10 indirmesi dijital imza doğrulamalı, dosya araması sınırlandırıldı`r`n• Küçük düzeltmeler: Zoom artık hatırlanır, profil DNS doğrulanır, Temp/WinGet temizliği önizlemeli, JSON dosyaları BOM'suz UTF-8, log mesajları TR/EN, zamanlanmış görev toplu işlemlerinde onay"
    } else {
        "ASTR WinUtil v34 — What's New:`r`n• Single version source: # VERSION is now 34; update check, badge and UserAgent all read the same value`r`n• Security & Stability: msiexec uninstall commands are only rewritten for /I{GUID} (+ /qn /norestart), WinGet cancel now terminates the installer process tree too (taskkill /T), WinGet JSON import quoting fixed and a package-list preview was added before install`r`n• Bulk upgrade (upgrade --all) now runs with a progress bar + cancel; Windows Update services (wuauserv/bits) are restarted even if cleanup fails`r`n• Undo improvements: mouse acceleration thresholds (MouseThreshold1/2) and real default service start types are restored; O&O ShutUp10 download is signature-verified and its file search is bounded`r`n• Small fixes: Zoom is remembered, profile DNS is validated, Temp/WinGet cleanup asks before deleting, JSON files are written as BOM-less UTF-8, log messages TR/EN, confirmation for bulk scheduled-task actions"
    }
    [void][System.Windows.MessageBox]::Show($notes, "ASTR WinUtil v34", "OK", "Information")
})

$BtnOemKey.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $key = (Get-CimInstance -ClassName SoftwareLicensingService -ErrorAction Stop).OA3xOriginalProductKey
        if (-not $key) { $key = if ($isTR) { "BIOS'ta gömülü OEM anahtar bulunamadı." } else { "No OEM product key embedded in BIOS." } }
        else { [System.Windows.Clipboard]::SetText($key) }
        $msg = if ($isTR) { "OEM Ürün Anahtarı:`r`n$key`r`n`r`n(Anahtar varsa panoya kopyalandı.)" } else { "OEM Product Key:`r`n$key`r`n`r`n(Copied to clipboard if found.)" }
        [void][System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34", "OK", "Information")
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
        if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34", "YesNo", "Question") -eq "Yes") {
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
    if (-not (Need-Admin "DISM Driver Backup")) { return }
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = if ($isTR) { "Sürücülerin yedekleneceği klasörü seçin" } else { "Choose folder to export drivers" }
    if ($fbd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $dest = Join-Path $fbd.SelectedPath "ASTR_Drivers_$(Get-Date -Format 'yyyyMMdd')"
    if (-not (Test-Path $dest)) { New-Item -Path $dest -ItemType Directory -Force | Out-Null }
    $dismCmd = "Write-Host 'Suruculer yedekleniyor...' -ForegroundColor Cyan; & dism.exe /online /export-driver `"/destination:$dest`""
    Start-Process powershell.exe -ArgumentList "-NoExit -Command `"$dismCmd`"" -Verb RunAs
    Write-Log "Driver backup started -> $dest" "OK"
})

$BtnRestoreDrivers.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if (-not (Need-Admin "Driver Restore")) { return }
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = if ($isTR) { "Yedeklenen sürücü klasörünü seçin" } else { "Choose backed-up drivers folder" }
    if ($fbd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $srcDir = $fbd.SelectedPath
    $pnpCmd = "Write-Host 'Suruculer geri yukleniyor...' -ForegroundColor Cyan; & pnputil.exe /add-driver `"$srcDir\*.inf`" /subdirs /install"
    Start-Process powershell.exe -ArgumentList "-NoExit -Command `"$pnpCmd`"" -Verb RunAs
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
    $btnGo.Content = if ($isTR) { "🗑 Seçilenleri PC'den Kaldır" } else { "Remove Selected" }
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
        Select-NavPage 2; Populate-RealAppIcons; if (-not $script:AppScanDone) { Invoke-ScanInstalled }; $TxtAppSearch.Focus()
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
        if ([System.Windows.MessageBox]::Show($msg, "ASTR WinUtil v34", "YesNo", "Warning") -ne "Yes") {
            $e.Cancel = $true
        }
    }
})

# Uygulama Kur sekmesine ilk girişte paralel ikonlar + paralel WinGet taraması çalışır
$NavInstall.Add_Click({
    Populate-RealAppIcons
    if (-not $script:AppScanDone) { Invoke-ScanInstalled }
})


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
    $wgO = Ensure-WinGetReady; if ($wgO) { Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'Ookla Speedtest CLI kuruluyor...' -ForegroundColor Cyan; & '$wgO' install -e --id Ookla.Speedtest.CLI --source winget --accept-package-agreements --accept-source-agreements`"" }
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
        if ($isTR) { "▾ Daralt" } else { "▾ Collapse" }
    } else {
        if ($isTR) { "▸ Genişlet" } else { "▸ Expand" }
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
            $wgExe = Ensure-WinGetReady
            if (-not $wgExe) { return }
            Start-Process powershell.exe -ArgumentList "-NoExit -Command `"& '$wgExe' install -e --id '$id' --source winget --accept-package-agreements --accept-source-agreements`""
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
            $pw = if ($det -match '(?:Key Content|Anahtar\s+[^:\r\n]+)\s*:\s*(.+)') { $matches[1].Trim() } else { "(Şifresiz / Yok)" }
            $out += "• $pf  →  $pw"
        }
        $body = if ($out.Count -gt 0) { $out -join "`r`n" } else { if ($isTR) { "Kayıtlı Wi-Fi ağı bulunamadı." } else { "No saved Wi-Fi profiles found." } }
        [void][System.Windows.MessageBox]::Show($body, "ASTR WinUtil v34 — Wi-Fi", "OK", "Information")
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
    # Arka plan Runspace + 4sn zaman asimi + yalnizca ilk 512 bayt okuma (acilis hizini etkilemez)
    try {
        $uaUpd = "ASTR-WinUtil/$($script:AppVersion)"
        $scriptUpd = @'
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $req = [System.Net.HttpWebRequest]::Create("https://raw.githubusercontent.com/creapony/astr-winutil/main/win.ps1")
    $req.Timeout = 4000
    $req.ReadWriteTimeout = 4000
    $req.UserAgent = "__ASTR_UA__"
    $resp = $req.GetResponse()
    $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
    $buf = New-Object char[] 512
    $read = $sr.Read($buf, 0, 512)
    $sr.Close(); $resp.Close()
    $head = New-Object string($buf, 0, $read)
    if ($head -match '#\s*VERSION:\s*(\d+)') { return [int]$matches[1] }
} catch {}
return 0
'@
        $psUpd = [powershell]::Create()
        [void]$psUpd.AddScript($scriptUpd.Replace("__ASTR_UA__", $uaUpd))
        $arUpd = $psUpd.BeginInvoke()
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(250)
        $timer.Add_Tick({
            if ($arUpd.IsCompleted) {
                $timer.Stop()
                try {
                    $remoteVer = [int]($psUpd.EndInvoke($arUpd)[0])
                    if ($remoteVer -gt $script:AppVersion) {
                        $script:RemoteNewVersion = $remoteVer
                        $BtnVersionNotes.Content = "v$($script:AppVersion) → v$remoteVer!"
                        $BtnVersionNotes.Background = New-Brush "#166534"
                        $isTRUpd = ($script:Lang -eq "TR")
                        Write-Log ($(if ($isTRUpd) { "Yeni sürüm mevcut: v$remoteVer (Güncellemek için yeşil v$($script:AppVersion) rozetine tıklayın)!" } else { "New version available: v$remoteVer (Click the green v$($script:AppVersion) badge to update)!" })) "OK"
                    }
                } catch {}
                finally { try { $psUpd.Dispose() } catch {} }
            }
        }.GetNewClosure())
        $timer.Start()
    } catch {}
}


# ==============================================================================
# V23: HAZIR PLANLAR, MEVCUT DURUM TARAMA, BAŞLANGIÇ PAKETİ & RESMİ WIN11 MERKEZİ
# ==============================================================================
function Update-TweakSelectedCount {
    try {
        $all = @(Get-LogicalCheckBoxes $TabTweaks)
        $sel = @($all | Where-Object { $_.IsChecked }).Count
        $TxtTweakSelCount.Text = if ($script:Lang -eq "TR") { "Seçili: $sel / $($all.Count)" } else { "Selected: $sel / $($all.Count)" }
    } catch {}
}

foreach ($twCb in (Get-LogicalCheckBoxes $TabTweaks)) {
    $twCb.Add_Checked({ Update-TweakSelectedCount })
    $twCb.Add_Unchecked({ Update-TweakSelectedCount })
}

function Apply-TweakPlan {
    param([string]$PlanName, [string[]]$CheckNames, [string]$HintTR, [string]$HintEN, [string]$AccentHex)
    Set-AllTweakChecks $false
    foreach ($nm in $CheckNames) {
        $cb = Get-Variable -Name $nm -ValueOnly -ErrorAction SilentlyContinue
        if ($cb) { $cb.IsChecked = $true }
    }
    Update-TweakSelectedCount
    $isTR = ($script:Lang -eq "TR")
    $ProfileInfoBorder.BorderBrush = New-Brush $AccentHex
    $LblTweakHint.Text = if ($isTR) { $HintTR } else { $HintEN }
    Write-Log ($(if ($isTR) { "Hazır plan seçildi: $PlanName ($($CheckNames.Count) ayar)" } else { "Preset selected: $PlanName ($($CheckNames.Count) items)" })) "OK"
}

$BtnPlanRecommended.Add_Click({
    Apply-TweakPlan -PlanName "Önerilen (Güvenli)" -AccentHex "#22C55E" `
        -CheckNames @("TwRestorePoint","TwTempFiles","TwEndTaskRightClick","TwFolderDiscovery","DbExplorerHome","PrefDarkTheme","PrefFileExt","PrefGameMode","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefWindowSnapping","SvcDiagTrack","SvcWapPush","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry") `
        -HintTR "🟢 Önerilen (Güvenli) planı seçildi — Sıfır riskli bakım, hızlandırma ve temel telemetri temizliği. Yazıcı ve parmak izine dokunmaz." `
        -HintEN "🟢 Recommended (Safe) plan selected — Zero-risk cleanup, speedup & telemetry trim. Keeps printers and biometrics intact."
})

$BtnPlanGaming.Add_Click({
    Apply-TweakPlan -PlanName "Oyun & Düşük Gecikme" -AccentHex "#38BDF8" `
        -CheckNames @("TwRestorePoint","TwTempFiles","TwEndTaskRightClick","TwFolderDiscovery","TwPowerThrottling","TwUsbPciePower","TwPrioritySep","TwGameDvrOff","TwMenuDelay","TwNagleOff","PrefDarkTheme","PrefFileExt","PrefGameMode","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefWindowSnapping","SvcDiagTrack","SvcWapPush","SvcSysMain","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry") `
        -HintTR "🎮 Oyun & Düşük Gecikme planı seçildi — CPU güç kısıtlama kapalı, Game DVR kapalı, 0ms menü, Nagle kapalı, 1:1 fare ve NVMe SysMain kapalı." `
        -HintEN "🎮 Gaming & Low Latency plan selected — CPU unthrottled, Game DVR off, 0ms menus, Nagle off, 1:1 raw aim & NVMe SysMain off."
})

$BtnPlanOffice.Add_Click({
    Apply-TweakPlan -PlanName "Laptop & Ofis" -AccentHex "#A855F7" `
        -CheckNames @("TwRestorePoint","TwTempFiles","TwEndTaskRightClick","TwFolderDiscovery","DbExplorerHome","PrefDarkTheme","PrefFileExt","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefWindowSnapping","SvcDiagTrack","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry") `
        -HintTR "💼 Laptop & Ofis (Pil Dostu) planı seçildi — Pil ömrünü, Hazırda Bekletme'yi, yazıcıyı ve Windows Hello parmak izini tamamen korur." `
        -HintEN "💼 Laptop & Office (Battery-Friendly) plan selected — Fully preserves battery life, hibernation, printers & Windows Hello."
})

$BtnPlanAdvanced.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $warnMsg = if ($isTR) {
        "🔴 İLERİ SEVİYE (RİSKLİ) PLAN UYARISI:`r`n`r`nBu plan aşağıdaki gelişmiş ayarları da seçer:`r`n• Hazırda Bekletme kapatılır (15–20 GB SSD alanı açar)`r`n• Yazıcı servisi (Spooler) kapatılır (yazıcın varsa işaretini kaldır!)`r`n• Parmak izi / Yüz tanıma servisi kapatılır (kullanıyorsan işaretini kaldır!)`r`n• Arama Dizinleme (WSearch) kapatılır`r`n`r`nDevam edip bu planı seçmek istiyor musun?"
    } else {
        "🔴 ADVANCED (RISKY) PLAN WARNING:`r`n`r`nThis plan also selects advanced options:`r`n• Disables Hibernation (frees 15–20 GB SSD space)`r`n• Disables Print Spooler (uncheck if you own a printer!)`r`n• Disables Biometrics / Windows Hello (uncheck if used!)`r`n• Disables Search Indexing (WSearch)`r`n`r`nProceed and select this plan?"
    }
    if ([System.Windows.MessageBox]::Show($warnMsg, "ASTR WinUtil v34", "YesNo", "Warning") -ne "Yes") { return }
    Apply-TweakPlan -PlanName "İleri Seviye (Riskli)" -AccentHex "#EF4444" `
        -CheckNames @("TwRestorePoint","TwTempFiles","TwEndTaskRightClick","TwFolderDiscovery","DbExplorerHome","TwClassicRightClick","TwPowerThrottling","TwUsbPciePower","TwPrioritySep","TwGameDvrOff","TwMenuDelay","TwNagleOff","TwHiberOff","PrefDarkTheme","PrefFileExt","PrefGameMode","PrefLockScreenDisable","PrefNumLock","PrefScrollbarsVisible","PrefTaskbarCentered","PrefWindowSnapping","SvcDiagTrack","SvcWapPush","SvcSysMain","TwSearchIndexing","SvcWerSvc","SvcMapsBroker","SvcRetailDemo","SvcRemoteRegistry","SvcLfsvc","SvcSpooler","SvcWbioSrvc") `
        -HintTR "🔴 İleri Seviye plan seçildi — Uygula'ya basmadan önce yazıcı veya parmak izi kullanıyorsan ilgili 2 kutunun işaretini kaldır!" `
        -HintEN "🔴 Advanced plan selected — Uncheck Print Spooler or Biometrics before applying if you use a printer or Windows Hello!"
})

# 🔍 Mevcut Windows 11 Ayar & Servis Durumunu Tara ([AKTİF] rozeti)
$BtnScanTweakStatus.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $tag = if ($isTR) { " [AKTİF]" } else { " [ACTIVE]" }
    $activeCnt = 0

    # Önce temiz etiketleri geri yükle
    Set-Language $script:Lang

    $regChecks = @(
        @{ Box=$TwEndTaskRightClick; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings"; Name="TaskbarEndTask"; Val="1" }
        @{ Box=$TwFolderDiscovery;   Path="HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell"; Name="FolderType"; Val="NotSpecified" }
        @{ Box=$DbExplorerHome;      Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"; Name="LaunchTo"; Val="1" }
        @{ Box=$TwPowerThrottling;   Path="HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling"; Name="PowerThrottlingOff"; Val="1" }
        @{ Box=$TwPrioritySep;       Path="HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"; Name="Win32PrioritySeparation"; Val="38" }
        @{ Box=$TwGameDvrOff;        Path="HKCU:\System\GameConfigStore"; Name="GameDVR_Enabled"; Val="0" }
        @{ Box=$TwMenuDelay;         Path="HKCU:\Control Panel\Desktop"; Name="MenuShowDelay"; Val="0" }
        @{ Box=$PrefDarkTheme;       Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"; Name="AppsUseLightTheme"; Val="0" }
        @{ Box=$PrefFileExt;         Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="HideFileExt"; Val="0" }
        @{ Box=$PrefHiddenFiles;     Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="Hidden"; Val="1" }
        @{ Box=$PrefGameMode;        Path="HKCU:\Software\Microsoft\GameBar"; Name="AutoGameModeEnabled"; Val="1" }
        @{ Box=$PrefLockScreenDisable; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization"; Name="NoLockScreen"; Val="1" }
        @{ Box=$PrefTaskbarCentered; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="TaskbarAl"; Val="1" }
        @{ Box=$PrefWindowSnapping;    Path="HKCU:\Control Panel\Desktop"; Name="WindowArrangementActive"; Val="1" }
        @{ Box=$TwHiberOff;            Path="HKLM:\SYSTEM\CurrentControlSet\Control\Power"; Name="HibernateEnabled"; Val="0" }
        @{ Box=$PrefMouseAccel;        Path="HKCU:\Control Panel\Mouse"; Name="MouseSpeed"; Val="0" }
        @{ Box=$PrefNumLock;           Path="HKCU:\Control Panel\Keyboard"; Name="InitialKeyboardIndicators"; Val="2" }
        @{ Box=$PrefScrollbarsVisible; Path="HKCU:\Control Panel\Accessibility"; Name="DynamicScrollbars"; Val="0" }
        @{ Box=$PrefTaskbarSearchIcon; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"; Name="SearchboxTaskbarMode"; Val="1" }
        @{ Box=$PrefTaskbarTaskView;   Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="ShowTaskViewButton"; Val="1" }
    )
    foreach ($rc in $regChecks) {
        try {
            $v = (Get-ItemProperty -Path $rc.Path -Name $rc.Name -ErrorAction Stop).($rc.Name)
            if ("$v" -eq $rc.Val) {
                $rc.Box.Content = "$($rc.Box.Content)$tag"
                $activeCnt++
            }
        } catch {}
    }
    if (Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32") {
        $TwClassicRightClick.Content = "$($TwClassicRightClick.Content)$tag"; $activeCnt++
    }
    $svcChecks = @(
        @{B=$SvcDiagTrack;S="DiagTrack"},@{B=$SvcWapPush;S="dmwappushservice"},@{B=$SvcSysMain;S="SysMain"},
        @{B=$TwSearchIndexing;S="WSearch"},@{B=$SvcWerSvc;S="WerSvc"},@{B=$SvcMapsBroker;S="MapsBroker"},
        @{B=$SvcRetailDemo;S="RetailDemo"},@{B=$SvcRemoteRegistry;S="RemoteRegistry"},@{B=$SvcLfsvc;S="lfsvc"},
        @{B=$SvcSpooler;S="Spooler"},@{B=$SvcWbioSrvc;S="WbioSrvc"}
    )
    foreach ($sc in $svcChecks) {
        try {
            $sv = Get-Service -Name $sc.S -ErrorAction Stop
            $isDisabled = $false
            if ($sv.PSObject.Properties.Name -contains "StartType") {
                $isDisabled = ($sv.StartType -eq "Disabled")
            } else {
                # v34: Windows 10 uyumu - StartType yoksa kayit defterindeki Start degerini kullan
                $regStart = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($sc.S)" -Name "Start" -ErrorAction Stop).Start
                $isDisabled = ([int]$regStart -eq 4)
            }
            if ($isDisabled) {
                $sc.B.Content = "$($sc.B.Content)$tag"
                $activeCnt++
            }
        } catch {}
    }
    $ProfileInfoBorder.BorderBrush = New-Brush "#22C55E"
    $LblTweakHint.Text = if ($isTR) { "🔍 Tarama tamamlandı: Bilgisayarında şu an $activeCnt ayar/servis zaten [AKTİF] durumda." } else { "🔍 Scan complete: $activeCnt tweak(s)/service(s) are currently [ACTIVE] on your PC." }
    Write-Log $LblTweakHint.Text "OK"
})

# ⭐ Uygulama Kur: Format Sonrası Başlangıç Paketi (Önerilen)
$BtnStarterPack.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $starterIds = @("7zip.7zip","VideoLAN.VLC","voidtools.Everything","abbodi1406.vcredist","Microsoft.DotNet.DesktopRuntime.8","Microsoft.PowerToys","Brave.Brave")
    $cnt = 0
    foreach ($e in $script:AppCheckBoxes) {
        $pick = ($starterIds -contains $e.App.Id) -and (-not $e.Installed -or $e.Outdated)
        $e.Box.IsChecked = $pick
        if ($pick) { $cnt++ }
    }
    Update-SelectedCount
    $msg = if ($isTR) { "⭐ Başlangıç Paketi (Önerilen): Kurulu olmayan $cnt temel uygulama seçildi." } else { "⭐ Starter Pack (Recommended): Selected $cnt missing essential app(s)." }
    Write-Log $msg "OK"
})

# 💿 Resmi Windows 11, USB & Lisans Merkezi (100% Yasal & Güvenli)
$BtnDlWin11Iso.Add_Click({ Start-Process "https://www.microsoft.com/software-download/windows11"; Write-Log "Opened official Microsoft Windows 11 download page." "INFO" })
$BtnDlWin11Ltsc.Add_Click({ Start-Process "https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise"; Write-Log "Opened Microsoft Evaluation Center (Win11 Enterprise LTSC)." "INFO" })
$BtnDlRufus.Add_Click({ Start-Process "https://rufus.ie"; Write-Log "Opened official Rufus website." "INFO" })
$BtnOpenActivation.Add_Click({ Start-Process "ms-settings:activation"; Write-Log "Opened Windows Activation Settings." "INFO" })
$BtnCheckLicense.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $dli = (& cscript //nologo "$env:SystemRoot\System32\slmgr.vbs" /dli 2>&1 | Out-String).Trim()
        $xpr = (& cscript //nologo "$env:SystemRoot\System32\slmgr.vbs" /xpr 2>&1 | Out-String).Trim()
        $body = "$dli`r`n`r`n$xpr"
        $title = if ($isTR) { "ASTR WinUtil v34 — Resmi Lisans Durumu" } else { "ASTR WinUtil v34 — Official License Status" }
        [void][System.Windows.MessageBox]::Show($body, $title, "OK", "Information")
        Write-Log ($(if ($isTR) { "Resmi Windows lisans durumu sorgulandı (slmgr)." } else { "Checked official Windows license status (slmgr)." })) "OK"
    } catch { Write-Log "License check error: $($_.Exception.Message)" "WARN" }
})

$script:SettingsFile = Join-Path $env:APPDATA "ASTR_WinUtil\settings.json"
function Save-UserSettings {
    try {
        $dir = Split-Path $script:SettingsFile -Parent
        if (-not (Test-Path $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
        $null = Save-TextFileNoBom -Path $script:SettingsFile -Text (@{ Lang = $script:Lang; Theme = $script:ThemeMode; Zoom = $script:ZoomLevel } | ConvertTo-Json)
    } catch {}
}
$initLang = "TR"; $initTheme = "Turkey"; $initZoom = 1.0
if (Test-Path $script:SettingsFile) {
    try {
        $cfg = Get-Content -Path $script:SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($cfg.Lang -in @("TR","EN")) { $initLang = $cfg.Lang }
        if ($cfg.Theme -in @("Turkey","Dark","Light","Auto")) { $initTheme = $cfg.Theme }
        if ($cfg.Zoom -ge 0.75 -and $cfg.Zoom -le 1.5) { $initZoom = [double]$cfg.Zoom }
    } catch {}
}
Set-Language $initLang
Apply-AppTheme $initTheme
if ($initZoom -ne 1.0) { Set-UiZoom $initZoom }

# ==============================================================================
# V25: CANLI DONANIM ŞERİDİ, OYUN HAZIRLIK, AKILLI DİSK TEMİZLEYİCİ & BÜYÜK KLASÖRLER
# ==============================================================================
function Invoke-CreateSafeRestorePoint {
    param([string]$Description = "ASTR WinUtil v34")
    $isTR = ($script:Lang -eq "TR")
    if (-not (Need-Admin "Restore Point")) { return }
    try {
        $srKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore"
        if (Test-Path $srKey) {
            Set-ItemProperty -Path $srKey -Name "SystemRestorePointCreationFrequency" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        }
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description $Description -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        Write-Log ($(if ($isTR) { "Sistem Geri Yükleme Noktası oluşturuldu: $Description" } else { "System Restore Point created: $Description" })) "OK"
    } catch {
        Write-Log ($(if ($isTR) { "Geri Yükleme Noktası atlandı (Sistem Koruması kapalı olabilir): $($_.Exception.Message)" } else { "Restore Point skipped (System Protection may be disabled): $($_.Exception.Message)" })) "WARN"
    }
}

$BtnCreateRestorePoint.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    Show-BusyOverlay -Title ($(if ($isTR) { "Geri Yükleme Noktası Oluşturuluyor..." } else { "Creating System Restore Point..." })) -Detail "Windows System Restore"
    try {
        Invoke-CreateSafeRestorePoint "ASTR WinUtil v34 ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
    } finally {
        Hide-BusyOverlay
    }
})

# --- 1. Canlı Donanım Kullanım Şeridi (CPU / RAM / Ağ / Güç Planı — 2.5sn hafif yenileme) ---
try { Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction SilentlyContinue } catch {}
$script:LiveCpuCounter = $null
$script:LivePrevNetBytes = -1
$script:LivePrevNetTime  = Get-Date
$script:LiveTimer = $null
try {
    $script:LiveCpuCounter = New-Object System.Diagnostics.PerformanceCounter("Processor", "% Processor Time", "_Total")
    $null = $script:LiveCpuCounter.NextValue()
} catch { $script:LiveCpuCounter = $null }

function Get-ActivePowerPlanShort {
    try {
        $out = (powercfg /getactivescheme 2>$null) -join " "
        if ($out -match '\(([^\)]+)\)') { return $matches[1].Trim() }
    } catch {}
    return "—"
}

function Update-LiveMetrics {
    try {
        if ($window.WindowState -eq "Minimized") { return }
        if ($MainTabControl.SelectedIndex -ne 0) { return }
        $isTR = ($script:Lang -eq "TR")
        # CPU %
        $cpuTxt = "—"
        if ($script:LiveCpuCounter) {
            try { $cpuTxt = "$([math]::Round($script:LiveCpuCounter.NextValue(), 0))%" } catch { $script:LiveCpuCounter = $null }
        }
        if ($cpuTxt -eq "—") {
            try {
                $wCpu = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue
                if ($wCpu -and $null -ne $wCpu.PercentProcessorTime) { $cpuTxt = "$($wCpu.PercentProcessorTime)%" }
            } catch {}
        }
        $TxtLiveCpu.Text = "CPU: $cpuTxt"
        # RAM %
        try {
            $ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
            $totR = [double]$ci.TotalPhysicalMemory
            $avaR = [double]$ci.AvailablePhysicalMemory
            if ($totR -gt 0) {
                $usedPct = [math]::Round((($totR - $avaR) / $totR) * 100, 0)
                $usedGb  = [math]::Round(($totR - $avaR) / 1GB, 1)
                $totGb   = [math]::Round($totR / 1GB, 1)
                $TxtLiveRam.Text = "RAM: $usedPct% ($usedGb/$totGb GB)"
            }
        } catch {}
        # Network KB/s or MB/s
        try {
            $now = Get-Date
            $totBytes = [long]0
            foreach ($ni in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
                if ($ni.OperationalStatus -eq "Up" -and $ni.NetworkInterfaceType -ne "Loopback") {
                    $st = $ni.GetIPv4Statistics()
                    $totBytes += ($st.BytesReceived + $st.BytesSent)
                }
            }
            if ($script:LivePrevNetBytes -ge 0) {
                $sec = ($now - $script:LivePrevNetTime).TotalSeconds
                if ($sec -gt 0.2) {
                    $bps = [math]::Max(0, ($totBytes - $script:LivePrevNetBytes) / $sec)
                    $netVal = if ($bps -ge 1MB) { "$([math]::Round($bps / 1MB, 1)) MB/s" } else { "$([math]::Round($bps / 1KB, 0)) KB/s" }
                    $TxtLiveNet.Text = if ($isTR) { "Ağ: $netVal" } else { "Net: $netVal" }
                }
            }
            $script:LivePrevNetBytes = $totBytes
            $script:LivePrevNetTime  = $now
        } catch {}
    } catch {}
}

$script:LiveTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:LiveTimer.Interval = [TimeSpan]::FromMilliseconds(2500)
$script:LiveTimer.Add_Tick({ Update-LiveMetrics })
$window.Add_Closed({
    try { if ($script:LiveTimer) { $script:LiveTimer.Stop() } } catch {}
    try { if ($script:LiveCpuCounter) { $script:LiveCpuCounter.Dispose() } } catch {}
})

# --- 2. Oyun Hazırlık Kontrolü & Tek Tıkla Nihai Performans (Ultimate Performance) ---
$BtnGameReadiness.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $hagsOn = $false
    try { $hagsOn = ((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction SilentlyContinue).HwSchMode -eq 2) } catch {}
    $gmOn = $true
    try {
        $gmVal = (Get-ItemProperty "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -ErrorAction SilentlyContinue).AutoGameModeEnabled
        if ($null -ne $gmVal) { $gmOn = ($gmVal -eq 1) }
    } catch {}
    $vcInstalled = $false
    try {
        $vcPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*")
        $vcInstalled = (@(Get-ItemProperty $vcPaths -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match "Microsoft Visual C\+\+ 2015-2022|Visual C\+\+ 2015-2019" }).Count -gt 0)
    } catch {}
    $dnInstalled = $false
    try {
        $dnDir = Join-Path $env:ProgramFiles "dotnet\shared\Microsoft.WindowsDesktop.App"
        if (Test-Path $dnDir) { $dnInstalled = (@(Get-ChildItem $dnDir -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(8|9|10)\.' }).Count -gt 0) }
    } catch {}
    $dx12 = (Test-Path "$env:SystemRoot\System32\d3d12.dll")
    $pwrName = Get-ActivePowerPlanShort
    $isUlt = ($pwrName -match "Ultimate|Nihai|High performance|Yüksek performans")

    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 🎯 Oyun Hazırlık & Güç Planı" } else { "ASTR WinUtil v34 — 🎯 Game Readiness & Power Plan" }
    $dlg.Width = 540; $dlg.SizeToContent = "Height"; $dlg.MinHeight = 360; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F8FAFC"; $dlg.ResizeMode = "NoResize"

    $rootSp = New-Object System.Windows.Controls.StackPanel; $rootSp.Margin = "16"
    $hdr = New-Object System.Windows.Controls.TextBlock
    $hdr.Text = if ($isTR) { "🎯 Oyun & Düşük Gecikme Hazırlık Denetimi" } else { "🎯 Gaming & Low-Latency Readiness Audit" }
    $hdr.FontSize = 15; $hdr.FontWeight = "Bold"; $hdr.Foreground = New-Brush "#38BDF8"; $hdr.Margin = "0,0,0,10"
    [void]$rootSp.Children.Add($hdr)

    $lblOn  = if ($isTR) { "Aktif" } else { "Enabled" }
    $lblOff = if ($isTR) { "Kapalı" } else { "Disabled" }
    $lblIns = if ($isTR) { "Kurulu" } else { "Installed" }
    $lblMis = if ($isTR) { "Eksik (Uygulama Kur'dan kurulabilir)" } else { "Missing (install via App Installer)" }
    $lblRdy = if ($isTR) { "Hazır" } else { "Ready" }
    $lblNo  = if ($isTR) { "Eksik" } else { "Missing" }

    $checks = @(
        @{ Name = $(if ($isTR) { "Donanım Hızlandırmalı GPU Zamanlama (HAGS)" } else { "Hardware-Accelerated GPU Scheduling (HAGS)" }); Ok = $hagsOn; Note = $(if ($hagsOn) { $lblOn } else { $lblOff }) }
        @{ Name = $(if ($isTR) { "Windows Oyun Modu (Game Mode)" } else { "Windows Game Mode" }); Ok = $gmOn; Note = $(if ($gmOn) { $lblOn } else { $lblOff }) }
        @{ Name = "Visual C++ 2015–2022 Redistributable"; Ok = $vcInstalled; Note = $(if ($vcInstalled) { $lblIns } else { $lblMis }) }
        @{ Name = ".NET Desktop Runtime (8 / 9)"; Ok = $dnInstalled; Note = $(if ($dnInstalled) { $lblIns } else { $lblMis }) }
        @{ Name = "DirectX 12 Runtime (d3d12.dll)"; Ok = $dx12; Note = $(if ($dx12) { $lblRdy } else { $lblNo }) }
        @{ Name = $(if ($isTR) { "Aktif Güç Planı" } else { "Active Power Plan" }); Ok = $isUlt; Note = $pwrName }
    )
    foreach ($c in $checks) {
        $rowB = New-Object System.Windows.Controls.Border
        $rowB.Background = New-Brush "#151923"; $rowB.BorderBrush = New-Brush ($(if ($c.Ok) { "#166534" } else { "#92400E" }))
        $rowB.BorderThickness = "1"; $rowB.CornerRadius = "6"; $rowB.Padding = "10,6"; $rowB.Margin = "0,0,0,6"
        $g = New-Object System.Windows.Controls.Grid
        $tb1 = New-Object System.Windows.Controls.TextBlock
        $tb1.Text = "$(if ($c.Ok) { '✓' } else { '▲' })  $($c.Name)"
        $tb1.Foreground = New-Brush ($(if ($c.Ok) { "#4ADE80" } else { "#FBBF24" }))
        $tb1.FontWeight = "SemiBold"; $tb1.FontSize = 11.5; $tb1.HorizontalAlignment = "Left"
        $tb2 = New-Object System.Windows.Controls.TextBlock
        $tb2.Text = $c.Note; $tb2.Foreground = New-Brush "#CBD5E1"; $tb2.FontSize = 11; $tb2.HorizontalAlignment = "Right"
        [void]$g.Children.Add($tb1); [void]$g.Children.Add($tb2)
        $rowB.Child = $g
        [void]$rootSp.Children.Add($rowB)
    }

    $btnRow = New-Object System.Windows.Controls.StackPanel; $btnRow.Orientation = "Horizontal"; $btnRow.Margin = "0,10,0,0"; $btnRow.HorizontalAlignment = "Right"
    $btnUlt = New-Object System.Windows.Controls.Button
    $btnUlt.Content = if ($isTR) { "⚡ Nihai Performans Planını Aç" } else { "⚡ Enable Ultimate Performance" }
    $btnUlt.Background = New-Brush "#C8102E"; $btnUlt.Foreground = New-Brush "#FFFFFF"; $btnUlt.Padding = "12,6"; $btnUlt.Margin = "0,0,8,0"; $btnUlt.Cursor = "Hand"
    $btnUlt.Add_Click({
        if (-not (Need-Admin "Power Plan")) { return }
        try {
            $dup = (powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1) -join " "
            if ($dup -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
                powercfg /setactive $matches[1] 2>&1 | Out-Null
            } else {
                powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>&1 | Out-Null
            }
            $newPwr = Get-ActivePowerPlanShort
            $TxtLivePower.Text = if ($script:Lang -eq "TR") { "⚡ Güç: $newPwr" } else { "⚡ Power: $newPwr" }
            Write-Log "Power plan activated: $newPwr" "OK"
            $dlg.Close()
        } catch {
            Write-Log "Power plan error: $($_.Exception.Message)" "WARN"
        }
    })
    $btnCls = New-Object System.Windows.Controls.Button
    $btnCls.Content = if ($isTR) { "Kapat" } else { "Close" }
    $btnCls.Background = New-Brush "#1E293B"; $btnCls.Foreground = New-Brush "#E2E8F0"; $btnCls.Padding = "12,6"; $btnCls.Cursor = "Hand"
    $btnCls.Add_Click({ $dlg.Close() })
    [void]$btnRow.Children.Add($btnUlt); [void]$btnRow.Children.Add($btnCls)
    [void]$rootSp.Children.Add($btnRow)
    $dlg.Content = $rootSp
    [void]$dlg.ShowDialog()
})

# --- 3. Akıllı Disk Temizleyici (Gerçek Boyut Önizlemeli — Async Runspace) ---
$script:DiskCleanTargets = @()
$BtnScanDiskClean.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $BtnScanDiskClean.IsEnabled = $false
    $BtnRunDiskClean.IsEnabled  = $false
    $TxtDiskCleanSummary.Text = if ($isTR) { "Önbellek boyutları hesaplanıyor, lütfen bekleyin..." } else { "Calculating cache sizes, please wait..." }
    Update-UI

    $psScan = [powershell]::Create()
    [void]$psScan.AddScript({
        param($tempDir, $localApp)
        function Get-DirBytes([string[]]$paths) {
            $sum = [long]0
            foreach ($p in $paths) {
                if ($p -and (Test-Path $p)) {
                    try {
                        $m = Get-ChildItem -Path $p -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
                        if ($m -and $m.Sum) { $sum += [long]$m.Sum }
                    } catch {}
                }
            }
            return $sum
        }
        $items = @(
            @{ Key="Temp";   LabelTR="Kullanıcı & Windows Temp"; LabelEN="User & Windows Temp"; Paths=@($tempDir, "$env:SystemRoot\Temp"); Bytes=0 }
            @{ Key="WinUpd"; LabelTR="Windows Update Önbelleği"; LabelEN="Windows Update Cache"; Paths=@("$env:SystemRoot\SoftwareDistribution\Download"); Bytes=0 }
            @{ Key="Deliv";  LabelTR="Teslim İyileştirme";       LabelEN="Delivery Optimization"; Paths=@("$env:SystemRoot\SoftwareDistribution\DeliveryOptimization"); Bytes=0 }
            @{ Key="Shader"; LabelTR="GPU Shader Önbelleği";     LabelEN="GPU Shader Cache"; Paths=@("$localApp\D3DSCache", "$localApp\NVIDIA\DXCache", "$localApp\NVIDIA\GLCache", "$localApp\AMD\DxCache", "$localApp\AMD\GLCache"); Bytes=0 }
            @{ Key="WinGet"; LabelTR="WinGet İndirme Önbelleği"; LabelEN="WinGet Download Cache"; Paths=@("$tempDir\WinGet"); Bytes=0 }
        )
        foreach ($it in $items) { $it.Bytes = Get-DirBytes $it.Paths }
        return ,$items
    }).AddArgument($env:TEMP).AddArgument($env:LOCALAPPDATA)

    try {
        $ar = $psScan.BeginInvoke()
        while (-not $ar.IsCompleted) { Update-UI; Start-Sleep -Milliseconds 40 }
        $res = @($psScan.EndInvoke($ar)[0])
        $script:DiskCleanTargets = $res
        $totBytes = [long]0
        $parts = @()
        foreach ($r in $res) {
            $totBytes += [long]$r.Bytes
            $mb = [math]::Round($r.Bytes / 1MB, 1)
            $lbl = if ($isTR) { $r.LabelTR } else { $r.LabelEN }
            $parts += "• ${lbl}: $mb MB"
        }
        $totStr = if ($totBytes -ge 1GB) { "$([math]::Round($totBytes / 1GB, 2)) GB" } else { "$([math]::Round($totBytes / 1MB, 1)) MB" }
        $hdr = if ($isTR) { "Tahmini açılacak toplam alan: $totStr" } else { "Estimated total reclaimable space: $totStr" }
        $TxtDiskCleanSummary.Text = "$hdr`r`n" + ($parts -join "   |   ")
        $BtnRunDiskClean.IsEnabled = ($totBytes -gt 0)
        Write-Log "Disk cleaner scan finished: $totStr reclaimable." "OK"
    } catch {
        $TxtDiskCleanSummary.Text = "Tarama hatası: $($_.Exception.Message)"
    } finally {
        try { $psScan.Dispose() } catch {}
        $BtnScanDiskClean.IsEnabled = $true
    }
})

$BtnRunDiskClean.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    if ($script:DiskCleanTargets.Count -eq 0) { return }
    $ask = if ($isTR) {
        "Hesaplanan geçici önbellekler (Temp, Windows Update, Teslim İyileştirme, GPU Shader, WinGet) güvenle temizlensin mi?`r`nKişisel dosyalarınıza dokunulmaz."
    } else {
        "Safely clean the scanned temporary caches (Temp, Windows Update, Delivery Optimization, GPU Shader, WinGet)?`r`nNo personal files will be touched."
    }
    if ([System.Windows.MessageBox]::Show($ask, "ASTR WinUtil v34", "YesNo", "Question") -ne "Yes") { return }

    Show-BusyOverlay -Title ($(if ($isTR) { "Önbellekler Güvenle Temizleniyor..." } else { "Safely Cleaning Caches..." })) -Detail "Temp / Windows Update / GPU Shader"
    $stoppedWu = $false; $stoppedBits = $false
    try {
        $sysDrv = $env:SystemDrive.TrimEnd(":"); $beforeFree = (Get-PSDrive $sysDrv -ErrorAction SilentlyContinue).Free
        if ($script:IsAdmin) {
            try { Stop-Service wuauserv -Force -ErrorAction SilentlyContinue; $stoppedWu = $true } catch {}
            try { Stop-Service bits -Force -ErrorAction SilentlyContinue; $stoppedBits = $true } catch {}
        }
        foreach ($t in $script:DiskCleanTargets) {
            foreach ($p in $t.Paths) {
                if ($p -and (Test-Path $p)) {
                    Get-ChildItem -Path $p -Force -ErrorAction SilentlyContinue | ForEach-Object {
                        Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
                    }
                }
            }
        }
        $afterFree = (Get-PSDrive $sysDrv -ErrorAction SilentlyContinue).Free
        $freed = [math]::Max(0, ($afterFree - $beforeFree))
        $freedStr = if ($freed -ge 1GB) { "$([math]::Round($freed / 1GB, 2)) GB" } else { "$([math]::Round($freed / 1MB, 1)) MB" }
        $TxtDiskCleanSummary.Text = if ($isTR) { "✓ Temizlik tamamlandı! Disk C:'de kazanılan gerçek alan: $freedStr" } else { "✓ Cleanup complete! Actual space freed on C:: $freedStr" }
        $BtnRunDiskClean.IsEnabled = $false
        Write-Log "Smart Disk Clean completed. Freed: $freedStr" "OK"
    } catch {
        Write-Log "Smart Disk Clean error: $($_.Exception.Message)" "WARN"
    } finally {
        # v34: Beklenmeyen hata olsa bile servisler her zaman geri baslatilir
        if ($stoppedWu) { try { Start-Service wuauserv -ErrorAction SilentlyContinue } catch {} }
        if ($stoppedBits) { try { Start-Service bits -ErrorAction SilentlyContinue } catch {} }
        Hide-BusyOverlay
    }
})

# --- 4. En Büyük 15 Klasör Avcısı (C: — Async Runspace + Tek Tıkla Klasör Aç) ---
$BtnScanBigFolders.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    Show-BusyOverlay -Title ($(if ($isTR) { "C: Sürücüsündeki En Büyük 15 Klasör Taranıyor..." } else { "Scanning Top 15 Largest Folders on C:..." })) -Detail "Program Files / Users / AppData / ProgramData"
    $psBig = [powershell]::Create()
    [void]$psBig.AddScript({
        param($userProf)
        $roots = @(
            "$env:ProgramFiles",
            "${env:ProgramFiles(x86)}",
            "$env:ProgramData",
            $userProf,
            (Join-Path $userProf "AppData\Local"),
            (Join-Path $userProf "AppData\Roaming")
        ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique
        $list = New-Object System.Collections.ArrayList
        foreach ($rt in $roots) {
            foreach ($d in @(Get-ChildItem -Path $rt -Directory -Force -ErrorAction SilentlyContinue)) {
                if ($d.Name -in @("AppData", "Application Data", "Local Settings")) { continue }
                try {
                    $m = Get-ChildItem -Path $d.FullName -File -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum
                    $sz = if ($m -and $m.Sum) { [long]$m.Sum } else { [long]0 }
                    if ($sz -ge 50MB) { [void]$list.Add([PSCustomObject]@{ Path = $d.FullName; Bytes = $sz }) }
                } catch {}
            }
        }
        return ,@($list | Sort-Object Bytes -Descending | Select-Object -First 15)
    }).AddArgument($env:USERPROFILE)

    $topDirs = @()
    try {
        $ar = $psBig.BeginInvoke()
        while (-not $ar.IsCompleted) { Update-UI; Start-Sleep -Milliseconds 50 }
        $topDirs = @($psBig.EndInvoke($ar)[0])
    } catch {
        Write-Log "Big folders scan error: $($_.Exception.Message)" "WARN"
    } finally {
        try { $psBig.Dispose() } catch {}
        Hide-BusyOverlay
    }

    if ($topDirs.Count -eq 0) { Write-Log ($(if ($isTR) { "Büyük klasör bulunamadı." } else { "No large folders found." })) "INFO"; return }
    $maxB = [double]$topDirs[0].Bytes
    if ($maxB -le 0) { $maxB = 1 }

    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 📊 C: En Büyük 15 Klasör" } else { "ASTR WinUtil v34 — 📊 Top 15 Largest Folders (C:)" }
    $dlg.Width = 680; $dlg.Height = 520; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F8FAFC"

    $sv = New-Object System.Windows.Controls.ScrollViewer; $sv.VerticalScrollBarVisibility = "Auto"; $sv.Margin = "14"
    $sp = New-Object System.Windows.Controls.StackPanel
    foreach ($item in $topDirs) {
        $gb = [math]::Round($item.Bytes / 1GB, 2)
        $pct = [math]::Min(100, [math]::Round(($item.Bytes / $maxB) * 100, 0))
        $card = New-Object System.Windows.Controls.Border
        $card.Background = New-Brush "#151923"; $card.BorderBrush = New-Brush "#262B36"; $card.BorderThickness = "1"
        $card.CornerRadius = "6"; $card.Padding = "10,7"; $card.Margin = "0,0,0,6"
        $g = New-Object System.Windows.Controls.Grid
        $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "*"
        $c2 = New-Object System.Windows.Controls.ColumnDefinition; $c2.Width = "Auto"
        [void]$g.ColumnDefinitions.Add($c1); [void]$g.ColumnDefinitions.Add($c2)

        $left = New-Object System.Windows.Controls.StackPanel
        $tp = New-Object System.Windows.Controls.TextBlock
        $tp.Text = "$($item.Path)  ($gb GB)"; $tp.Foreground = New-Brush "#F1F5F9"; $tp.FontSize = 11.5; $tp.TextTrimming = "CharacterEllipsis"
        $pb = New-Object System.Windows.Controls.ProgressBar
        $pb.Height = 5; $pb.Minimum = 0; $pb.Maximum = 100; $pb.Value = $pct; $pb.Margin = "0,4,10,0"
        $pb.Background = New-Brush "#252A36"; $pb.Foreground = New-Brush "#C8102E"; $pb.BorderThickness = "0"
        [void]$left.Children.Add($tp); [void]$left.Children.Add($pb)
        [System.Windows.Controls.Grid]::SetColumn($left, 0)

        $btnOpen = New-Object System.Windows.Controls.Button
        $btnOpen.Content = if ($isTR) { "📂 Aç" } else { "📂 Open" }
        $btnOpen.Background = New-Brush "#1E293B"; $btnOpen.Foreground = New-Brush "#7DD3FC"; $btnOpen.Padding = "9,4"; $btnOpen.Cursor = "Hand"
        $btnOpen.Tag = $item.Path
        $btnOpen.Add_Click({ try { Start-Process explorer.exe -ArgumentList "`"$($this.Tag)`"" } catch {} })
        [System.Windows.Controls.Grid]::SetColumn($btnOpen, 1)

        [void]$g.Children.Add($left); [void]$g.Children.Add($btnOpen)
        $card.Child = $g
        [void]$sp.Children.Add($card)
    }
    $sv.Content = $sp
    $dlg.Content = $sv
    [void]$dlg.ShowDialog()
})


# ==============================================================================
# V27: TIKLANABİLİR GÜÇ PLANI, GİZLİLİK DURUM ŞERİDİ & AĞ ÖZETİ / HIZLI ARAÇLAR
# ==============================================================================
$TxtLivePower.Add_MouseLeftButtonUp({
    $BtnGameReadiness.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
})

function Update-PrivacyStatusStrip {
    $isTR = ($script:Lang -eq "TR")
    $offTxt = if ($isTR) { "Kapalı ✓" } else { "Off ✓" }
    $onTxt  = if ($isTR) { "Açık ▲" } else { "On ▲" }
    try {
        $tel = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -ErrorAction SilentlyContinue).AllowTelemetry
        $telOff = ($null -ne $tel -and [int]$tel -eq 0)
        $TxtPrivTel.Text = "$(if($isTR){'Telemetri'}else{'Telemetry'}): $(if($telOff){$offTxt}else{$onTxt})"
        $TxtPrivTel.Foreground = New-Brush ($(if($telOff){"#4ADE80"}else{"#FBBF24"}))
    } catch {}
    try {
        $ads = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -ErrorAction SilentlyContinue).Enabled
        $adsOff = ($null -ne $ads -and [int]$ads -eq 0)
        $TxtPrivAds.Text = "$(if($isTR){'Reklam ID'}else{'Ad ID'}): $(if($adsOff){$offTxt}else{$onTxt})"
        $TxtPrivAds.Foreground = New-Brush ($(if($adsOff){"#4ADE80"}else{"#FBBF24"}))
    } catch {}
    try {
        $cop = (Get-ItemProperty "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -ErrorAction SilentlyContinue).TurnOffWindowsCopilot
        $copOff = ($null -ne $cop -and [int]$cop -eq 1)
        $TxtPrivCopilot.Text = "Copilot: $(if($copOff){$offTxt}else{$onTxt})"
        $TxtPrivCopilot.Foreground = New-Brush ($(if($copOff){"#4ADE80"}else{"#FBBF24"}))
    } catch {}
    try {
        $act = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -ErrorAction SilentlyContinue).EnableActivityFeed
        $actOff = ($null -ne $act -and [int]$act -eq 0)
        $TxtPrivActivity.Text = "$(if($isTR){'Etkinlik'}else{'Activity'}): $(if($actOff){$offTxt}else{$onTxt})"
        $TxtPrivActivity.Foreground = New-Brush ($(if($actOff){"#4ADE80"}else{"#FBBF24"}))
    } catch {}
}

$BtnRefreshPrivStatus.Add_Click({ Update-PrivacyStatusStrip; Write-Log "Privacy status refreshed." "OK" })
$NavPrivacy.Add_Click({ Update-PrivacyStatusStrip })

function Update-NetInfoCard {
    $isTR = ($script:Lang -eq "TR")
    try {
        $ad = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
        if (-not $ad) {
            $TxtNetInfoBody.Text = if ($isTR) { "Aktif fiziksel ağ bağdaştırıcısı bulunamadı." } else { "No active physical network adapter found." }
            return
        }
        $ipCfg = Get-NetIPConfiguration -InterfaceIndex $ad.ifIndex -ErrorAction SilentlyContinue
        $ipv4  = if ($ipCfg -and $ipCfg.IPv4Address) { ($ipCfg.IPv4Address | Select-Object -First 1).IPAddress } else { "—" }
        $gw    = if ($ipCfg -and $ipCfg.IPv4DefaultGateway) { ($ipCfg.IPv4DefaultGateway | Select-Object -First 1).NextHop } else { "—" }
        $mac   = if ($ad.MacAddress) { $ad.MacAddress } else { "—" }
        $spd   = if ($ad.LinkSpeed) { $ad.LinkSpeed } else { "—" }
        $TxtNetInfoBody.Text = if ($isTR) {
            "Adaptör  : $($ad.Name) ($spd)`r`nYerel IP : $ipv4`r`nAğ Geçidi: $gw`r`nMAC      : $mac"
        } else {
            "Adapter : $($ad.Name) ($spd)`r`nLocal IP: $ipv4`r`nGateway : $gw`r`nMAC     : $mac"
        }
    } catch {
        $TxtNetInfoBody.Text = "Ağ bilgisi okunamadı."
    }
}

$BtnRefreshNetInfo.Add_Click({ Update-NetInfoCard; Write-Log "Network summary refreshed." "OK" })
$NavConfig.Add_Click({ Update-NetInfoCard })

$BtnCopyNetInfo.Add_Click({
    try {
        if ($TxtNetInfoBody.Text) {
            [System.Windows.Clipboard]::SetText($TxtNetInfoBody.Text)
            Write-Log ($(if($script:Lang -eq "TR"){"Ağ bilgisi panoya kopyalandı."}else{"Network info copied to clipboard."})) "OK"
        }
    } catch {}
})

$BtnOpenHosts.Add_Click({
    if (-not (Need-Admin "Hosts")) { return }
    $hostsPath = "$env:SystemRoot\System32\drivers\etc\hosts"
    try {
        Start-Process notepad.exe -ArgumentList "`"$hostsPath`"" -Verb RunAs
        Write-Log "Opened hosts file in Notepad." "INFO"
    } catch { Write-Log "Hosts open error: $($_.Exception.Message)" "WARN" }
})

$BtnShowPorts.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    try {
        $out = (& netstat.exe -ano 2>$null | Select-String "LISTENING|D.NLEN.YOR" | Select-Object -First 45 | ForEach-Object { $_.Line.Trim() }) -join "`r`n"
        if (-not $out) { $out = if ($isTR) { "Dinlenen aktif port bulunamadı." } else { "No listening ports found." } }
        $w = New-Object System.Windows.Window
        $w.Title = if ($isTR) { "ASTR WinUtil v34 — 🔌 Dinlenen Açık Portlar (netstat -ano)" } else { "ASTR WinUtil v34 — 🔌 Listening Ports (netstat -ano)" }
        $w.Width = 620; $w.Height = 460; $w.WindowStartupLocation = "CenterOwner"; $w.Owner = $window
        $w.Background = New-Brush "#0F1117"; $w.Foreground = New-Brush "#F8FAFC"
        $tb = New-Object System.Windows.Controls.TextBox
        $tb.IsReadOnly = $true; $tb.FontFamily = "Consolas"; $tb.FontSize = 11; $tb.Margin = "12"
        $tb.Background = New-Brush "#0A0C10"; $tb.Foreground = New-Brush "#86EFAC"; $tb.BorderBrush = New-Brush "#262B36"
        $tb.VerticalScrollBarVisibility = "Auto"; $tb.HorizontalScrollBarVisibility = "Auto"; $tb.Text = $out
        $w.Content = $tb
        [void]$w.ShowDialog()
    } catch { Write-Log "netstat error: $($_.Exception.Message)" "WARN" }
})

$window.Add_ContentRendered({
    # Anlik acilis: donanim ozeti arka plan Runspace ile akar, GitHub guncelleme arka planda sessizce bakar,
    # WinGet taramasi sadece Uygulama Kur sekmesine tiklandiginda paralel olarak calisir.
    Check-GitHubUpdate
    Invoke-LoadSystemSummary
    $pwrInit = Get-ActivePowerPlanShort
    $TxtLivePower.Text = if ($script:Lang -eq "TR") { "⚡ Güç: $pwrInit" } else { "⚡ Power: $pwrInit" }
    Update-LiveMetrics
    $script:LiveTimer.Start()
})
Write-Log "ASTR WinUtil v34 (by Ahmet Seval) hazır."

# ==============================================================================
# V30: MERKEZİ DEĞİŞİKLİK GEÇMİŞİ & TEK TEK GERİ ALMA MOTORU
# ==============================================================================
$script:AppliedTweaksPath = Join-Path $env:APPDATA "ASTR_WinUtil\applied_tweaks.json"

function Get-AppliedTweakHistory {
    $map = @{}
    try {
        if (Test-Path $script:AppliedTweaksPath) {
            $raw = Get-Content $script:AppliedTweaksPath -Raw -Encoding UTF8 -ErrorAction Stop
            if ($raw -and $raw.Trim().StartsWith("{")) {
                $obj = $raw | ConvertFrom-Json -ErrorAction Stop
                foreach ($p in $obj.PSObject.Properties) { $map[$p.Name] = "$($p.Value)" }
            }
        }
    } catch {}
    return $map
}

function Save-AppliedTweakHistory {
    param([string[]]$AddKeys = @(), [string[]]$RemoveKeys = @())
    try {
        $dir = Split-Path $script:AppliedTweaksPath -Parent
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $map = Get-AppliedTweakHistory
        $nowStr = (Get-Date).ToString("dd.MM HH:mm")
        foreach ($k in @($AddKeys)) { if ($k) { $map[$k] = $nowStr } }
        foreach ($k in @($RemoveKeys)) { if ($k -and $map.ContainsKey($k)) { $map.Remove($k) } }
        $null = Save-TextFileNoBom -Path $script:AppliedTweaksPath -Text ($map | ConvertTo-Json -Depth 3)
    } catch {}
}

function Get-ReversibleTweakCatalog {
    return @(
        @{ Key="TwEndTaskRightClick";   CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Görev Çubuğuna 'Görevi Sonlandır' Ekle";          EN="Add 'End Task' to Taskbar Right-Click";     Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings"; Name="TaskbarEndTask"; Val="1" }
        @{ Key="TwFolderDiscovery";     CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Klasörlerin Yavaş Açılmasını Düzelt";             EN="Fix Slow Folder Opening";                   Type="Reg"; Path="HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell"; Name="FolderType"; Val="NotSpecified" }
        @{ Key="DbExplorerHome";        CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Dosya Gezgini 'Bu Bilgisayar' ile Açılsın";       EN="Open File Explorer to 'This PC'";           Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"; Name="LaunchTo"; Val="1" }
        @{ Key="TwClassicRightClick";   CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Klasik Tam Sağ Tık Menüsü (Win 10 Tarzı)";        EN="Classic Full Right-Click Menu (Win 10)";    Type="KeyExists"; Path="HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" }
        @{ Key="TwPowerThrottling";     CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="İşlemci Güç Kısıtlamasını Kaldır";                EN="Disable CPU Power Throttling";              Type="Reg"; Path="HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling"; Name="PowerThrottlingOff"; Val="1" }
        @{ Key="TwUsbPciePower";        CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Ekran Kartı & USB Uyku Kesintisini Kapat";        EN="Disable PCIe & USB Power Saving";           Type="HistoryOnly" }
        @{ Key="TwPrioritySep";         CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Açık Oyuna / Uygulamaya İşlemci Önceliği Ver";    EN="Prioritize Active Game / Foreground App";   Type="Reg"; Path="HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"; Name="Win32PrioritySeparation"; Val="38" }
        @{ Key="TwGameDvrOff";          CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Arka Planda Gizli Oyun Kaydını Kapat";            EN="Disable Background Game DVR Capture";       Type="Reg"; Path="HKCU:\System\GameConfigStore"; Name="GameDVR_Enabled"; Val="0" }
        @{ Key="TwMenuDelay";           CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Anında Açılan Menüler & Yapışkan Tuş Kapat";      EN="Instant Menus & Disable Sticky Keys";       Type="Reg"; Path="HKCU:\Control Panel\Desktop"; Name="MenuShowDelay"; Val="0" }
        @{ Key="TwNagleOff";            CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Çevrimiçi Oyunlarda Paket Gecikmesini Azalt";     EN="Reduce Online Game Packet Latency (Nagle)"; Type="Nagle" }
        @{ Key="TwHiberOff";            CatTR="Hız & Oyun";       CatEN="Speed & Gaming";   TR="Hazırda Bekletmeyi Kapat (15–20 GB Yer Açar)";    EN="Disable Hibernation (Frees 15–20 GB)";      Type="Reg"; Path="HKLM:\SYSTEM\CurrentControlSet\Control\Power"; Name="HibernateEnabled"; Val="0" }
        @{ Key="PrefDarkTheme";         CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Windows Koyu Tema (Göz Dostu)";                   EN="Windows Dark Mode";                         Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"; Name="AppsUseLightTheme"; Val="0" }
        @{ Key="PrefFileExt";           CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Dosya Uzantılarını Göster (.exe, .zip)";          EN="Show File Extensions (.exe, .zip)";         Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="HideFileExt"; Val="0" }
        @{ Key="PrefHiddenFiles";       CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Gizli Dosya ve Klasörleri Göster";                EN="Show Hidden Files & Folders";               Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="Hidden"; Val="1" }
        @{ Key="PrefGameMode";          CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Windows Oyun Modu Açık";                          EN="Windows Game Mode ON";                      Type="Reg"; Path="HKCU:\Software\Microsoft\GameBar"; Name="AutoGameModeEnabled"; Val="1" }
        @{ Key="PrefLockScreenDisable"; CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Açılış Kilit Ekranını Kapat";                     EN="Disable Lock Screen";                       Type="Reg"; Path="HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization"; Name="NoLockScreen"; Val="1" }
        @{ Key="PrefMouseAccel";        CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Fare İvmesini Kapat (1:1 Net Nişan)";             EN="Disable Mouse Acceleration (1:1 Aim)";      Type="Reg"; Path="HKCU:\Control Panel\Mouse"; Name="MouseSpeed"; Val="0" }
        @{ Key="PrefNumLock";           CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Bilgisayar Açılınca Num Lock Açık Olsun";         EN="Num Lock ON at Startup";                    Type="Reg"; Path="HKCU:\Control Panel\Keyboard"; Name="InitialKeyboardIndicators"; Val="2" }
        @{ Key="PrefScrollbarsVisible"; CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Kaydırma Çubukları Gizlenmesin";                  EN="Always Show Scrollbars";                    Type="Reg"; Path="HKCU:\Control Panel\Accessibility"; Name="DynamicScrollbars"; Val="0" }
        @{ Key="PrefTaskbarCentered";   CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Görev Çubuğu Simgeleri Ortada";                   EN="Center Taskbar Icons";                      Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="TaskbarAl"; Val="1" }
        @{ Key="PrefTaskbarSearchIcon"; CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Görev Çubuğunda Arama Simgesi";                   EN="Taskbar Search Icon";                       Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"; Name="SearchboxTaskbarMode"; Val="1" }
        @{ Key="PrefTaskbarTaskView";   CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Görev Görünümü (Masaüstü) Düğmesi";               EN="Task View Button Visible";                  Type="Reg"; Path="HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name="ShowTaskViewButton"; Val="1" }
        @{ Key="PrefWindowSnapping";    CatTR="Görünüm & Konfor"; CatEN="UI & Comfort";     TR="Pencereleri Kenara Yapıştır (Snap)";              EN="Window Snapping Enabled";                   Type="Reg"; Path="HKCU:\Control Panel\Desktop"; Name="WindowArrangementActive"; Val="1" }
        @{ Key="SvcDiagTrack";          CatTR="Servis";           CatEN="Service";          TR="Telemetri & Veri Toplamayı Kapat (DiagTrack)";    EN="Disable Telemetry (DiagTrack)";             Type="Svc"; Svc="DiagTrack" }
        @{ Key="SvcWapPush";            CatTR="Servis";           CatEN="Service";          TR="Telemetri İletişim Servisini Kapat (WAP)";        EN="Disable WAP Push Service";                  Type="Svc"; Svc="dmwappushservice" }
        @{ Key="SvcSysMain";            CatTR="Servis";           CatEN="Service";          TR="SysMain'i Kapat (Hızlı NVMe SSD İçin)";           EN="Disable SysMain (NVMe SSD)";                Type="Svc"; Svc="SysMain" }
        @{ Key="TwSearchIndexing";      CatTR="Servis";           CatEN="Service";          TR="Sürekli Disk İndekslemeyi Kapat (WSearch)";       EN="Disable Search Indexing (WSearch)";         Type="Svc"; Svc="WSearch" }
        @{ Key="SvcWerSvc";             CatTR="Servis";           CatEN="Service";          TR="Microsoft Hata Raporlamayı Kapat (WerSvc)";       EN="Disable Windows Error Reporting";           Type="Svc"; Svc="WerSvc" }
        @{ Key="SvcMapsBroker";         CatTR="Servis";           CatEN="Service";          TR="Çevrimdışı Harita Servisini Kapat (MapsBroker)";  EN="Disable Offline Maps Service";              Type="Svc"; Svc="MapsBroker" }
        @{ Key="SvcRetailDemo";         CatTR="Servis";           CatEN="Service";          TR="Mağaza Tanıtım (Demo) Modunu Kapat";              EN="Disable Retail Demo Service";               Type="Svc"; Svc="RetailDemo" }
        @{ Key="SvcRemoteRegistry";     CatTR="Servis";           CatEN="Service";          TR="Uzaktan Kayıt Defteri Erişimini Kapat";           EN="Disable Remote Registry";                   Type="Svc"; Svc="RemoteRegistry" }
        @{ Key="SvcLfsvc";              CatTR="Servis";           CatEN="Service";          TR="Konum Takibi Servisini Kapat (lfsvc)";            EN="Disable Geolocation Service (lfsvc)";       Type="Svc"; Svc="lfsvc" }
        @{ Key="SvcSpooler";            CatTR="Servis";           CatEN="Service";          TR="Yazıcı Servisini Kapat (Spooler)";                EN="Disable Print Spooler";                     Type="Svc"; Svc="Spooler" }
        @{ Key="SvcWbioSrvc";           CatTR="Servis";           CatEN="Service";          TR="Parmak İzi / Yüz Tanımayı Kapat (WbioSrvc)";      EN="Disable Biometrics (WbioSrvc)";             Type="Svc"; Svc="WbioSrvc" }
    )
}

function Test-ReversibleTweakActive {
    param([hashtable]$Def, [hashtable]$History)
    try {
        switch ($Def.Type) {
            "Reg" {
                $v = (Get-ItemProperty -Path $Def.Path -Name $Def.Name -ErrorAction Stop).($Def.Name)
                return ("$v" -eq $Def.Val)
            }
            "KeyExists" {
                return (Test-Path $Def.Path)
            }
            "Svc" {
                $sv = Get-Service -Name $Def.Svc -ErrorAction Stop
                if ($sv.PSObject.Properties.Name -contains "StartType") { return ($sv.StartType -eq "Disabled") }
                # v34: Windows 10 / eski .NET'te ServiceController.StartType yok -> kayit defterinden oku (Start=4 Disabled)
                $regStart = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($Def.Svc)" -Name "Start" -ErrorAction Stop).Start
                return ([int]$regStart -eq 4)
            }
            "Nagle" {
                foreach ($iface in @(Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue)) {
                    $p = Get-ItemProperty -Path $iface.PSPath -ErrorAction SilentlyContinue
                    if ($p -and "$($p.TCPNoDelay)" -eq "1" -and "$($p.TcpAckFrequency)" -eq "1") { return $true }
                }
                return $false
            }
            "HistoryOnly" {
                return ($History -and $History.ContainsKey($Def.Key))
            }
        }
    } catch {}
    return $false
}

function Invoke-UndoSingleTweak {
    param([string]$Key)
    $isTR = ($script:Lang -eq "TR")
    $isWin11 = ([System.Environment]::OSVersion.Version.Build -ge 22000)
    $defAlign = if ($isWin11) { 1 } else { 0 }
    $cat = Get-ReversibleTweakCatalog
    $def = $cat | Where-Object { $_.Key -eq $Key } | Select-Object -First 1
    if (-not $def) { return $null }
    $label = if ($isTR) { $def.TR } else { $def.EN }
    $done = $false

    switch ($Key) {
        "TwEndTaskRightClick"   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" "TaskbarEndTask" 0; $done = $true }
        "TwFolderDiscovery"     { Remove-RegValue "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" "FolderType"; $done = $true }
        "DbExplorerHome"        { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" "LaunchTo" 2; $done = $true }
        "TwClassicRightClick"   { if (Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}") { Remove-Item "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue }; $done = $true }
        "TwSearchIndexing"      { if (Need-Admin "WSearch") { Set-Service WSearch -StartupType Automatic -ErrorAction SilentlyContinue; Start-Service WSearch -ErrorAction SilentlyContinue; $done = $true } }
        "TwPowerThrottling"     { if (Need-Admin "PowerThrottling") { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff" 0; $done = $true } }
        "TwUsbPciePower"        { if (Need-Admin "PCIe/USB") { try { powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 2>&1|Out-Null; powercfg /setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 1 2>&1|Out-Null; powercfg /S SCHEME_CURRENT 2>&1|Out-Null } catch {}; $done = $true } }
        "TwNagleOff"            { if (Need-Admin "Nagle") { Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue | ForEach-Object { Remove-RegValue $_.PSPath "TcpAckFrequency"; Remove-RegValue $_.PSPath "TCPNoDelay" }; $done = $true } }
        "TwPrioritySep"         { if (Need-Admin "Win32PrioritySeparation") { Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 2; $done = $true } }
        "TwGameDvrOff"          { Set-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 1; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 1; $done = $true }
        "TwMenuDelay"           { Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "400" "String"; Set-Reg "HKCU:\Control Panel\Accessibility\StickyKeys" "Flags" "510" "String"; $done = $true }
        "TwHiberOff"            { if (Need-Admin "Hibernation") { try { powercfg -h on 2>&1 | Out-Null } catch {}; $done = $true } }
        "PrefDarkTheme"         { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 1; Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 1; $done = $true }
        "PrefFileExt"           { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 1; $done = $true }
        "PrefHiddenFiles"       { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 2; $done = $true }
        "PrefTaskbarCentered"   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAl" $defAlign; $done = $true }
        "PrefTaskbarSearchIcon" { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" 2; $done = $true }
        "PrefTaskbarTaskView"   { Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowTaskViewButton" 1; $done = $true }
        "PrefWindowSnapping"    { Set-Reg "HKCU:\Control Panel\Desktop" "WindowArrangementActive" "1" "String"; $done = $true }
        "PrefMouseAccel"        { Set-Reg "HKCU:\Control Panel\Mouse" "MouseSpeed" "1" "String"; Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold1" "6" "String"; Set-Reg "HKCU:\Control Panel\Mouse" "MouseThreshold2" "10" "String"; $done = $true }
        "PrefGameMode"          { Set-Reg "HKCU:\Software\Microsoft\GameBar" "AutoGameModeEnabled" 1; $done = $true }
        "PrefLockScreenDisable" { Remove-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization" "NoLockScreen"; $done = $true }
        "PrefNumLock"           { Set-Reg "HKCU:\Control Panel\Keyboard" "InitialKeyboardIndicators" "0" "String"; $done = $true }
        "PrefScrollbarsVisible" { Set-Reg "HKCU:\Control Panel\Accessibility" "DynamicScrollbars" 1; $done = $true }
        default {
            if ($def.Type -eq "Svc" -and (Need-Admin $def.Svc)) {
                $svcDefaults = Get-ServiceDefaultStartType
                $defStart = if ($svcDefaults.ContainsKey($def.Svc)) { $svcDefaults[$def.Svc] } else { "Manual" }
                Set-Service $def.Svc -StartupType $defStart -ErrorAction SilentlyContinue
                if ($defStart -eq "Automatic") { try { Start-Service $def.Svc -ErrorAction SilentlyContinue } catch {} }
                $done = $true
            }
        }
    }
    if ($done) {
        Save-AppliedTweakHistory -RemoveKeys @($Key)
        return $label
    }
    return $null
}

$BtnAppliedChanges.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 📋 Uygulanan Değişiklikler & Tek Tek Geri Al" } else { "ASTR WinUtil v34 — 📋 Applied Changes & Individual Undo" }
    $dlg.Width = 760; $dlg.Height = 590; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F1F5F9"
    $dlg.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $root = New-Object System.Windows.Controls.Grid; $root.Margin = "14"
    $r0 = New-Object System.Windows.Controls.RowDefinition; $r0.Height = "Auto"
    $r1 = New-Object System.Windows.Controls.RowDefinition; $r1.Height = "*"
    $r2 = New-Object System.Windows.Controls.RowDefinition; $r2.Height = "Auto"
    $r3 = New-Object System.Windows.Controls.RowDefinition; $r3.Height = "Auto"
    [void]$root.RowDefinitions.Add($r0); [void]$root.RowDefinitions.Add($r1); [void]$root.RowDefinitions.Add($r2); [void]$root.RowDefinitions.Add($r3)

    # Üst çubuk: Başlık + Filtre + Ara + Yenile
    $topDock = New-Object System.Windows.Controls.DockPanel; $topDock.Margin = "0,0,0,10"
    $lblHdr = New-Object System.Windows.Controls.TextBlock
    $lblHdr.FontSize = 14; $lblHdr.FontWeight = "Bold"; $lblHdr.Foreground = New-Brush "#FDE68A"; $lblHdr.VerticalAlignment = "Center"
    [System.Windows.Controls.DockPanel]::SetDock($lblHdr, "Left")

    $topRight = New-Object System.Windows.Controls.StackPanel; $topRight.Orientation = "Horizontal"; $topRight.HorizontalAlignment = "Right"
    $chkOnlyAstr = New-Object System.Windows.Controls.CheckBox
    $chkOnlyAstr.Content = if ($isTR) { "Sadece ASTR ile yapılanlar" } else { "Only ASTR-applied" }
    $chkOnlyAstr.Foreground = New-Brush "#CBD5E1"; $chkOnlyAstr.FontSize = 11; $chkOnlyAstr.VerticalAlignment = "Center"; $chkOnlyAstr.Margin = "0,0,10,0"
    $txtSearch = New-Object System.Windows.Controls.TextBox
    $txtSearch.Width = 170; $txtSearch.Background = New-Brush "#1A1E28"; $txtSearch.Foreground = New-Brush "#FFFFFF"
    $txtSearch.BorderBrush = New-Brush "#3F4654"; $txtSearch.Padding = "7,4"; $txtSearch.FontSize = 11.5; $txtSearch.Margin = "0,0,6,0"
    $btnRef = New-Object System.Windows.Controls.Button
    $btnRef.Content = if ($isTR) { "↻ Yenile" } else { "↻ Refresh" }
    $btnRef.Background = New-Brush "#1E222B"; $btnRef.Foreground = New-Brush "#F1F5F9"; $btnRef.BorderBrush = New-Brush "#3F4654"
    $btnRef.Padding = "10,4"; $btnRef.Cursor = "Hand"
    [void]$topRight.Children.Add($chkOnlyAstr); [void]$topRight.Children.Add($txtSearch); [void]$topRight.Children.Add($btnRef)
    [System.Windows.Controls.DockPanel]::SetDock($topRight, "Right")
    [void]$topDock.Children.Add($lblHdr); [void]$topDock.Children.Add($topRight)
    [System.Windows.Controls.Grid]::SetRow($topDock, 0); [void]$root.Children.Add($topDock)

    # Orta: Aktif değişiklikler listesi
    $sv = New-Object System.Windows.Controls.ScrollViewer; $sv.VerticalScrollBarVisibility = "Auto"
    $listSp = New-Object System.Windows.Controls.StackPanel
    $sv.Content = $listSp
    [System.Windows.Controls.Grid]::SetRow($sv, 1); [void]$root.Children.Add($sv)

    # Alt bilgi: Bu oturumda geri alınanlar şeridi
    $revBanner = New-Object System.Windows.Controls.Border
    $revBanner.Background = New-Brush "#161B26"; $revBanner.BorderBrush = New-Brush "#334155"; $revBanner.BorderThickness = "1"
    $revBanner.CornerRadius = "6"; $revBanner.Padding = "10,6"; $revBanner.Margin = "0,8,0,0"
    $txtRevBanner = New-Object System.Windows.Controls.TextBlock
    $txtRevBanner.Text = if ($isTR) { "İpucu: Her satırdaki '↩ Geri Al' butonu yalnızca o ayarı Windows varsayılanına döndürür." } else { "Tip: Clicking '↩ Undo' on any row reverts only that single setting to Windows defaults." }
    $txtRevBanner.Foreground = New-Brush "#94A3B8"; $txtRevBanner.FontSize = 11; $txtRevBanner.TextWrapping = "Wrap"
    $revBanner.Child = $txtRevBanner
    [System.Windows.Controls.Grid]::SetRow($revBanner, 2); [void]$root.Children.Add($revBanner)

    # En alt butonlar
    $foot = New-Object System.Windows.Controls.DockPanel; $foot.Margin = "0,10,0,0"
    $btnUndoAllListed = New-Object System.Windows.Controls.Button
    $btnUndoAllListed.Content = if ($isTR) { "↩ Listelenen Tümünü Geri Al" } else { "↩ Revert All Listed" }
    $btnUndoAllListed.Background = New-Brush "#78350F"; $btnUndoAllListed.Foreground = New-Brush "#FEF3C7"; $btnUndoAllListed.BorderBrush = New-Brush "#F59E0B"
    $btnUndoAllListed.Padding = "12,5"; $btnUndoAllListed.FontSize = 11.5; $btnUndoAllListed.Cursor = "Hand"
    [System.Windows.Controls.DockPanel]::SetDock($btnUndoAllListed, "Left")
    $btnClose = New-Object System.Windows.Controls.Button
    $btnClose.Content = if ($isTR) { "Kapat" } else { "Close" }
    $btnClose.Background = New-Brush "#1E293B"; $btnClose.Foreground = New-Brush "#F8FAFC"; $btnClose.BorderBrush = New-Brush "#475569"
    $btnClose.Padding = "14,5"; $btnClose.FontSize = 11.5; $btnClose.Cursor = "Hand"
    [System.Windows.Controls.DockPanel]::SetDock($btnClose, "Right")
    [void]$foot.Children.Add($btnUndoAllListed); [void]$foot.Children.Add($btnClose)
    [System.Windows.Controls.Grid]::SetRow($foot, 3); [void]$root.Children.Add($foot)
    $dlg.Content = $root

    $sessionReverted = New-Object System.Collections.Generic.List[string]
    $visibleKeys = New-Object System.Collections.Generic.List[string]

    $renderList = {
        $listSp.Children.Clear()
        $visibleKeys.Clear()
        $hist = Get-AppliedTweakHistory
        $q = $txtSearch.Text.Trim().ToLowerInvariant()
        $onlyA = [bool]$chkOnlyAstr.IsChecked
        $activeItems = @()
        foreach ($d in (Get-ReversibleTweakCatalog)) {
            $isAct = Test-ReversibleTweakActive -Def $d -History $hist
            if (-not $isAct) { continue }
            $ts = if ($hist.ContainsKey($d.Key)) { $hist[$d.Key] } else { "" }
            if ($onlyA -and -not $ts) { continue }
            $nm = if ($isTR) { $d.TR } else { $d.EN }
            $ct = if ($isTR) { $d.CatTR } else { $d.CatEN }
            if ($q -and -not (($nm + " " + $ct).ToLowerInvariant().Contains($q))) { continue }
            $activeItems += @{ Def = $d; Name = $nm; Cat = $ct; Ts = $ts }
        }
        $lblHdr.Text = if ($isTR) { "📋 Şu An Aktif Değişiklikler ($($activeItems.Count))" } else { "📋 Currently Active Changes ($($activeItems.Count))" }
        if ($activeItems.Count -eq 0) {
            $emp = New-Object System.Windows.Controls.TextBlock
            $emp.Text = if ($isTR) { "Bu filtrede aktif değişiklik bulunamadı — tüm ayarlar Windows varsayılanında görünüyor." } else { "No active changes match this filter — settings appear to be at Windows defaults." }
            $emp.Foreground = New-Brush "#94A3B8"; $emp.FontSize = 12; $emp.Margin = "6,18,6,6"
            [void]$listSp.Children.Add($emp)
            return
        }
        foreach ($item in $activeItems) {
            [void]$visibleKeys.Add($item.Def.Key)
            $card = New-Object System.Windows.Controls.Border
            $card.Background = New-Brush "#151923"; $card.BorderBrush = New-Brush "#262B36"; $card.BorderThickness = "1"
            $card.CornerRadius = "7"; $card.Padding = "10,7"; $card.Margin = "0,0,4,6"
            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = "*"
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "Auto"
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1)

            $info = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $t1.Text = "✓  $($item.Name)"
            $t1.FontSize = 12; $t1.FontWeight = "SemiBold"; $t1.Foreground = New-Brush "#F8FAFC"
            $subStr = if ($item.Ts) {
                if ($isTR) { "$($item.Cat) • Windows'ta Aktif • ASTR ile uygulandı ($($item.Ts))" } else { "$($item.Cat) • Active in Windows • Applied via ASTR ($($item.Ts))" }
            } else {
                if ($isTR) { "$($item.Cat) • Windows'ta Aktif" } else { "$($item.Cat) • Active in Windows" }
            }
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = $subStr; $t2.FontSize = 10.5; $t2.Foreground = New-Brush ($(if ($item.Ts) { "#38BDF8" } else { "#94A3B8" })); $t2.Margin = "16,2,0,0"
            [void]$info.Children.Add($t1); [void]$info.Children.Add($t2)
            [System.Windows.Controls.Grid]::SetColumn($info, 0); [void]$g.Children.Add($info)

            $btnRev = New-Object System.Windows.Controls.Button
            $btnRev.Content = if ($isTR) { "↩ Geri Al" } else { "↩ Undo" }
            $btnRev.Background = New-Brush "#78350F"; $btnRev.Foreground = New-Brush "#FEF3C7"; $btnRev.BorderBrush = New-Brush "#F59E0B"
            $btnRev.Padding = "11,4"; $btnRev.FontSize = 11; $btnRev.FontWeight = "SemiBold"; $btnRev.VerticalAlignment = "Center"; $btnRev.Cursor = "Hand"
            $keyVal = $item.Def.Key
            $btnRev.Tag = $keyVal
            $btnRev.Add_Click({
                $rev = Invoke-UndoSingleTweak -Key $keyVal
                if ($rev) {
                    [void]$sessionReverted.Add($rev)
                    Write-Log ($(if ($isTR) { "↩ Tekil geri alındı: $rev" } else { "↩ Individually reverted: $rev" })) "OK"
                    $revBanner.BorderBrush = New-Brush "#22C55E"
                    $txtRevBanner.Foreground = New-Brush "#86EFAC"
                    $txtRevBanner.Text = if ($isTR) { "✓ Geri alındı ($($sessionReverted.Count)): $($sessionReverted -join ', ')" } else { "✓ Reverted ($($sessionReverted.Count)): $($sessionReverted -join ', ')" }
                    & $renderList
                }
            }.GetNewClosure())
            [System.Windows.Controls.Grid]::SetColumn($btnRev, 1); [void]$g.Children.Add($btnRev)
            $card.Child = $g
            [void]$listSp.Children.Add($card)
        }
    }

    $txtSearch.Add_TextChanged({ & $renderList }.GetNewClosure())
    $chkOnlyAstr.Add_Checked({ & $renderList }.GetNewClosure())
    $chkOnlyAstr.Add_Unchecked({ & $renderList }.GetNewClosure())
    $btnRef.Add_Click({ & $renderList }.GetNewClosure())
    $btnUndoAllListed.Add_Click({
        if ($visibleKeys.Count -eq 0) { return }
        $qMsg = if ($isTR) { "Listelenen $($visibleKeys.Count) aktif değişikliğin tamamı Windows varsayılanına geri alınsın mı?" } else { "Revert all $($visibleKeys.Count) listed active change(s) to Windows defaults?" }
        if ([System.Windows.MessageBox]::Show($qMsg, "ASTR WinUtil v34", "YesNo", "Warning") -ne "Yes") { return }
        $keysCopy = @($visibleKeys)
        foreach ($k in $keysCopy) {
            $rev = Invoke-UndoSingleTweak -Key $k
            if ($rev) {
                [void]$sessionReverted.Add($rev)
                Write-Log ($(if ($isTR) { "↩ Geri alındı: $rev" } else { "↩ Reverted: $rev" })) "OK"
            }
        }
        $revBanner.BorderBrush = New-Brush "#22C55E"
        $txtRevBanner.Foreground = New-Brush "#86EFAC"
        $txtRevBanner.Text = if ($isTR) { "✓ Toplu geri alındı ($($sessionReverted.Count)): $($sessionReverted -join ', ')" } else { "✓ Batch reverted ($($sessionReverted.Count)): $($sessionReverted -join ', ')" }
        & $renderList
    }.GetNewClosure())
    $btnClose.Add_Click({ $dlg.Close() }.GetNewClosure())

    & $renderList
    [void]$dlg.ShowDialog()

    if ($sessionReverted.Count -gt 0) {
        $BtnScanTweakStatus.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        Update-UndoCountLabel
        $preview = if ($sessionReverted.Count -le 4) { $sessionReverted -join ", " } else { (($sessionReverted[0..3]) -join ", ") + $(if ($isTR) { " (+$($sessionReverted.Count - 4) diğer)" } else { " (+$($sessionReverted.Count - 4) more)" }) }
        $ProfileInfoBorder.BorderBrush = New-Brush "#F59E0B"
        $LblTweakHint.Text = if ($isTR) { "↩ Geri alındı ($($sessionReverted.Count)): $preview" } else { "↩ Reverted ($($sessionReverted.Count)): $preview" }
    }
})


# ==============================================================================
# V31: DRY-RUN ÖNİZLEME, ZAMANLANMIŞ GÖREV TEMİZLEYİCİ & FORMAT SİHİRBAZI
# ==============================================================================

function Get-TweakRiskLevel {
    param([string]$Key)
    if ($Key -in @("TwHiberOff","SvcSpooler","SvcWbioSrvc","TwSearchIndexing")) { return "ADVANCED" }
    if ($Key -in @("TwRestorePoint","TwTempFiles","TwDiskCleanup")) { return "SAFE" }
    return "REVERSIBLE"
}

function Get-TweakCurrentValueText {
    param([hashtable]$Def, [bool]$IsTR)
    try {
        switch ($Def.Type) {
            "Reg" {
                $v = (Get-ItemProperty -Path $Def.Path -Name $Def.Name -ErrorAction Stop).($Def.Name)
                return "$v"
            }
            "KeyExists" {
                if (Test-Path $Def.Path) { return $(if ($IsTR) { "Mevcut" } else { "Present" }) }
                return $(if ($IsTR) { "Yok (Win11 Varsayılan)" } else { "Absent (Win11 Default)" })
            }
            "Svc" {
                $sv = Get-Service -Name $Def.Svc -ErrorAction Stop
                return "$($sv.StartType) ($($sv.Status))"
            }
            "Nagle" {
                foreach ($iface in @(Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" -ErrorAction SilentlyContinue)) {
                    $p = Get-ItemProperty -Path $iface.PSPath -ErrorAction SilentlyContinue
                    if ($p -and "$($p.TCPNoDelay)" -eq "1") { return "TCPNoDelay=1" }
                }
                return $(if ($IsTR) { "Varsayılan (Nagle Açık)" } else { "Default (Nagle ON)" })
            }
            "HistoryOnly" {
                return "powercfg (AC)"
            }
        }
    } catch {}
    return $(if ($IsTR) { "Tanımsız / Varsayılan" } else { "Unset / Default" })
}

$BtnDryRunTweaks.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $checkedBoxes = @(Get-LogicalCheckBoxes $TabTweaks | Where-Object { $_.IsChecked -and $_.Name })
    if ($checkedBoxes.Count -eq 0) {
        $ProfileInfoBorder.BorderBrush = New-Brush "#F59E0B"
        $LblTweakHint.Text = if ($isTR) { "⚠ Önizlemek (Dry-Run) için önce en az bir ayar veya üstten bir Hazır Plan seçin." } else { "⚠ Select at least one tweak or a preset plan above to preview (Dry-Run)." }
        return
    }

    $cat = Get-ReversibleTweakCatalog
    $hist = Get-AppliedTweakHistory
    $oneTimeMeta = @{
        "TwRestorePoint" = @{ TR="İşlem Öncesi Güvenli Yedek Noktası Al"; EN="Create System Restore Point"; Target="Checkpoint-Computer (WMI SystemRestore)" }
        "TwTempFiles"    = @{ TR="Eski Çöp & Geçici Dosyaları Temizle"; EN="Clean Old Temp Files (>24h)"; Target="$env:TEMP (LastWriteTime < -1d)" }
        "TwDiskCleanup"  = @{ TR="Windows Disk Temizleyiciyi Aç"; EN="Launch Windows Disk Cleanup"; Target="cleanmgr.exe" }
    }

    $rows = @()
    $willChangeCnt = 0
    $alreadyCnt = 0
    foreach ($cb in $checkedBoxes) {
        $k = $cb.Name
        $risk = Get-TweakRiskLevel -Key $k
        $def = $cat | Where-Object { $_.Key -eq $k } | Select-Object -First 1
        if ($def) {
            $isAct = Test-ReversibleTweakActive -Def $def -History $hist
            if ($isAct) { $alreadyCnt++ } else { $willChangeCnt++ }
            $curVal = Get-TweakCurrentValueText -Def $def -IsTR $isTR
            $tgtDesc = switch ($def.Type) {
                "Reg"       { "$($def.Path) -> $($def.Name) = $($def.Val)" }
                "KeyExists" { "$($def.Path) -> (Default) = ''" }
                "Svc"       { "Service: $($def.Svc) -> StartupType = Disabled" }
                "Nagle"     { "Tcpip\Interfaces\* -> TCPNoDelay=1, TcpAckFrequency=1" }
                default     { "powercfg /setacvalueindex (PCIe/USB Power Saving OFF)" }
            }
            $rows += @{ Name = $(if ($isTR) { $def.TR } else { $def.EN }); Risk = $risk; Cur = $curVal; Target = $tgtDesc; Active = $isAct }
        } elseif ($oneTimeMeta.ContainsKey($k)) {
            $m = $oneTimeMeta[$k]
            $willChangeCnt++
            $rows += @{ Name = $(if ($isTR) { $m.TR } else { $m.EN }); Risk = "SAFE"; Cur = $(if ($isTR) { "Tek Seferlik İşlem" } else { "One-Time Action" }); Target = $m.Target; Active = $false }
        }
    }

    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 👁 Dry-Run Önizleme (0 Sistem Değişikliği)" } else { "ASTR WinUtil v34 — 👁 Dry-Run Preview (0 Changes Made)" }
    $dlg.Width = 780; $dlg.Height = 560; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F1F5F9"
    $dlg.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $root = New-Object System.Windows.Controls.Grid; $root.Margin = "14"
    $r0 = New-Object System.Windows.Controls.RowDefinition; $r0.Height = "Auto"
    $r1 = New-Object System.Windows.Controls.RowDefinition; $r1.Height = "*"
    $r2 = New-Object System.Windows.Controls.RowDefinition; $r2.Height = "Auto"
    [void]$root.RowDefinitions.Add($r0); [void]$root.RowDefinitions.Add($r1); [void]$root.RowDefinitions.Add($r2)

    $hdrBorder = New-Object System.Windows.Controls.Border
    $hdrBorder.Background = New-Brush "#151923"; $hdrBorder.BorderBrush = New-Brush "#38BDF8"; $hdrBorder.BorderThickness = "1"
    $hdrBorder.CornerRadius = "7"; $hdrBorder.Padding = "12,8"; $hdrBorder.Margin = "0,0,0,10"
    $hdrSp = New-Object System.Windows.Controls.StackPanel
    $tH1 = New-Object System.Windows.Controls.TextBlock
    $tH1.Text = if ($isTR) { "👁 Dry-Run Önizleme — Henüz Hiçbir Değişiklik Yapılmadı" } else { "👁 Dry-Run Preview — Zero Changes Applied Yet" }
    $tH1.FontSize = 13.5; $tH1.FontWeight = "Bold"; $tH1.Foreground = New-Brush "#7DD3FC"
    $tH2 = New-Object System.Windows.Controls.TextBlock
    $tH2.Text = if ($isTR) { "Seçili: $($rows.Count) işlem • Değişecek: $willChangeCnt • Zaten aktif: $alreadyCnt" } else { "Selected: $($rows.Count) item(s) • Will change: $willChangeCnt • Already active: $alreadyCnt" }
    $tH2.FontSize = 11.5; $tH2.Foreground = New-Brush "#CBD5E1"; $tH2.Margin = "0,3,0,0"
    [void]$hdrSp.Children.Add($tH1); [void]$hdrSp.Children.Add($tH2)
    $hdrBorder.Child = $hdrSp
    [System.Windows.Controls.Grid]::SetRow($hdrBorder, 0); [void]$root.Children.Add($hdrBorder)

    $sv = New-Object System.Windows.Controls.ScrollViewer; $sv.VerticalScrollBarVisibility = "Auto"
    $sp = New-Object System.Windows.Controls.StackPanel
    foreach ($rw in $rows) {
        $b = New-Object System.Windows.Controls.Border
        $b.Background = New-Brush "#151923"; $b.BorderBrush = New-Brush ($(if ($rw.Active) { "#166534" } elseif ($rw.Risk -eq "ADVANCED") { "#92400E" } else { "#262B36" }))
        $b.BorderThickness = "1"; $b.CornerRadius = "6"; $b.Padding = "10,7"; $b.Margin = "0,0,4,6"
        $st = New-Object System.Windows.Controls.StackPanel

        $topLine = New-Object System.Windows.Controls.DockPanel
        $nmTb = New-Object System.Windows.Controls.TextBlock
        $nmTb.Text = $rw.Name; $nmTb.FontSize = 12; $nmTb.FontWeight = "SemiBold"; $nmTb.Foreground = New-Brush "#F8FAFC"
        [System.Windows.Controls.DockPanel]::SetDock($nmTb, "Left")

        $badgeBg = switch ($rw.Risk) { "SAFE" { "#052E16" } "ADVANCED" { "#451A03" } default { "#0C2D48" } }
        $badgeFg = switch ($rw.Risk) { "SAFE" { "#4ADE80" } "ADVANCED" { "#FBBF24" } default { "#38BDF8" } }
        $badgeTxt = if ($rw.Active) { $(if ($isTR) { "✓ Zaten Aktif" } else { "✓ Already Active" }) } else { $rw.Risk }
        $pill = New-Object System.Windows.Controls.Border
        $pill.Background = New-Brush $badgeBg; $pill.BorderBrush = New-Brush $badgeFg; $pill.BorderThickness = "1"
        $pill.CornerRadius = "4"; $pill.Padding = "6,1"
        $pillTb = New-Object System.Windows.Controls.TextBlock
        $pillTb.Text = $badgeTxt; $pillTb.FontSize = 10; $pillTb.FontWeight = "Bold"; $pillTb.Foreground = New-Brush $badgeFg
        $pill.Child = $pillTb
        [System.Windows.Controls.DockPanel]::SetDock($pill, "Right")
        [void]$topLine.Children.Add($pill); [void]$topLine.Children.Add($nmTb)

        $tDet = New-Object System.Windows.Controls.TextBlock
        $tDet.Text = if ($isTR) { "Mevcut: $($rw.Cur)  →  Hedef: $($rw.Target)" } else { "Current: $($rw.Cur)  →  Target: $($rw.Target)" }
        $tDet.FontSize = 10.5; $tDet.FontFamily = New-Object System.Windows.Media.FontFamily("Consolas")
        $tDet.Foreground = New-Brush "#94A3B8"; $tDet.TextWrapping = "Wrap"; $tDet.Margin = "0,4,0,0"

        [void]$st.Children.Add($topLine); [void]$st.Children.Add($tDet)
        $b.Child = $st; [void]$sp.Children.Add($b)
    }
    $sv.Content = $sp
    [System.Windows.Controls.Grid]::SetRow($sv, 1); [void]$root.Children.Add($sv)

    $script:DryRunProceed = $false
    $foot = New-Object System.Windows.Controls.StackPanel; $foot.Orientation = "Horizontal"; $foot.HorizontalAlignment = "Right"; $foot.Margin = "0,10,0,0"
    $btnApplyNow = New-Object System.Windows.Controls.Button
    $btnApplyNow.Content = if ($isTR) { "✓ Onayla ve Şimdi Uygula ($($rows.Count))" } else { "✓ Confirm & Apply Now ($($rows.Count))" }
    $btnApplyNow.Background = New-Brush "#C8102E"; $btnApplyNow.Foreground = New-Brush "#FFFFFF"; $btnApplyNow.BorderBrush = New-Brush "#E11D48"
    $btnApplyNow.Padding = "14,6"; $btnApplyNow.FontSize = 11.5; $btnApplyNow.FontWeight = "SemiBold"; $btnApplyNow.Margin = "0,0,8,0"; $btnApplyNow.Cursor = "Hand"
    $btnApplyNow.Add_Click({ $script:DryRunProceed = $true; $dlg.Close() }.GetNewClosure())
    $btnCls = New-Object System.Windows.Controls.Button
    $btnCls.Content = if ($isTR) { "Kapat (Değişiklik Yapma)" } else { "Close (No Changes)" }
    $btnCls.Background = New-Brush "#1E293B"; $btnCls.Foreground = New-Brush "#F8FAFC"; $btnCls.BorderBrush = New-Brush "#475569"
    $btnCls.Padding = "12,6"; $btnCls.FontSize = 11.5; $btnCls.Cursor = "Hand"
    $btnCls.Add_Click({ $dlg.Close() }.GetNewClosure())
    [void]$foot.Children.Add($btnApplyNow); [void]$foot.Children.Add($btnCls)
    [System.Windows.Controls.Grid]::SetRow($foot, 2); [void]$root.Children.Add($foot)

    $dlg.Content = $root
    [void]$dlg.ShowDialog()
    if ($script:DryRunProceed) {
        $BtnRunTweaks.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    }
})

function Get-CuratedScheduledTasks {
    $defs = @(
        @{ Path="\Microsoft\Windows\Application Experience\"; Name="Microsoft Compatibility Appraiser"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Uyumluluk telemetrisi tarayıcısı (Disk/CPU kullanabilir)"; EN="Compatibility telemetry scanner (can spike Disk/CPU)" }
        @{ Path="\Microsoft\Windows\Application Experience\"; Name="ProgramDataUpdater"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Program kullanım verisi toplayıcı"; EN="Application usage telemetry collector" }
        @{ Path="\Microsoft\Windows\Autochk\"; Name="Proxy"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Otomatik disk tarama telemetri raporu"; EN="Autochk telemetry reporting task" }
        @{ Path="\Microsoft\Windows\Customer Experience Improvement Program\"; Name="Consolidator"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="CEIP müşteri deneyimi telemetri birleştirici"; EN="CEIP customer experience telemetry consolidator" }
        @{ Path="\Microsoft\Windows\Customer Experience Improvement Program\"; Name="UsbCeip"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="USB cihaz kullanım istatistikleri toplayıcı"; EN="USB device usage telemetry collector" }
        @{ Path="\Microsoft\Windows\DiskDiagnostic\"; Name="Microsoft-Windows-DiskDiagnosticDataCollector"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Disk tanılama veri gönderici"; EN="Disk diagnostic data collector" }
        @{ Path="\Microsoft\Windows\Feedback\Siuf\"; Name="DmClient"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Windows Geri Bildirim istemcisi"; EN="Windows Feedback SIUF client" }
        @{ Path="\Microsoft\Windows\Maps\"; Name="MapsToastTask"; CatTR="Windows Arka Plan"; CatEN="Windows Background"; TR="Çevrimdışı Harita bildirim görevi"; EN="Offline Maps notification task" }
        @{ Path="\Microsoft\Windows\Maps\"; Name="MapsUpdateTask"; CatTR="Windows Arka Plan"; CatEN="Windows Background"; TR="Çevrimdışı Harita otomatik güncelleme"; EN="Offline Maps automatic update task" }
        @{ Path="\Microsoft\Windows\Windows Error Reporting\"; Name="QueueReporting"; CatTR="Windows Telemetri"; CatEN="Windows Telemetry"; TR="Hata raporu kuyruğu gönderici"; EN="Windows Error Reporting queue uploader" }
    )
    $found = @()
    foreach ($d in $defs) {
        try {
            $t = Get-ScheduledTask -TaskPath $d.Path -TaskName $d.Name -ErrorAction Stop
            if ($t) { $found += @{ Task = $t; Path = $d.Path; Name = $d.Name; CatTR = $d.CatTR; CatEN = $d.CatEN; TR = $d.TR; EN = $d.EN } }
        } catch {}
    }
    # 3. parti arka plan güncelleyici / telemetri görevleri (dinamik ve güvenli tarama)
    try {
        $thirdParty = @(Get-ScheduledTask -TaskPath "\" -ErrorAction SilentlyContinue | Where-Object {
            $_.TaskName -match '^(GoogleUpdateTaskMachine|MicrosoftEdgeUpdateTaskMachine|Adobe Acrobat Update Task|NvTmRep|NvTmMon)'
        })
        foreach ($tp in $thirdParty) {
            $found += @{ Task = $tp; Path = $tp.TaskPath; Name = $tp.TaskName; CatTR = "3. Parti Güncelleyici"; CatEN = "3rd-Party Updater"; TR = "Arka plan otomatik güncelleyici / telemetri görevi"; EN = "Background auto-updater / telemetry task" }
        }
    } catch {}
    return $found
}

$BtnTaskCleaner.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — ⏱ Zamanlanmış Görev & Telemetri Temizleyici" } else { "ASTR WinUtil v34 — ⏱ Scheduled Task & Telemetry Cleaner" }
    $dlg.Width = 780; $dlg.Height = 570; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F1F5F9"
    $dlg.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $root = New-Object System.Windows.Controls.Grid; $root.Margin = "14"
    $r0 = New-Object System.Windows.Controls.RowDefinition; $r0.Height = "Auto"
    $r1 = New-Object System.Windows.Controls.RowDefinition; $r1.Height = "*"
    $r2 = New-Object System.Windows.Controls.RowDefinition; $r2.Height = "Auto"
    [void]$root.RowDefinitions.Add($r0); [void]$root.RowDefinitions.Add($r1); [void]$root.RowDefinitions.Add($r2)

    $topDock = New-Object System.Windows.Controls.DockPanel; $topDock.Margin = "0,0,0,10"
    $lblHdr = New-Object System.Windows.Controls.TextBlock
    $lblHdr.FontSize = 13.5; $lblHdr.FontWeight = "Bold"; $lblHdr.Foreground = New-Brush "#D8B4FE"; $lblHdr.VerticalAlignment = "Center"
    [System.Windows.Controls.DockPanel]::SetDock($lblHdr, "Left")
    $btnRef = New-Object System.Windows.Controls.Button
    $btnRef.Content = if ($isTR) { "↻ Yenile" } else { "↻ Refresh" }
    $btnRef.Background = New-Brush "#1E222B"; $btnRef.Foreground = New-Brush "#F1F5F9"; $btnRef.BorderBrush = New-Brush "#3F4654"
    $btnRef.Padding = "10,4"; $btnRef.Cursor = "Hand"
    [System.Windows.Controls.DockPanel]::SetDock($btnRef, "Right")
    [void]$topDock.Children.Add($btnRef); [void]$topDock.Children.Add($lblHdr)
    [System.Windows.Controls.Grid]::SetRow($topDock, 0); [void]$root.Children.Add($topDock)

    $sv = New-Object System.Windows.Controls.ScrollViewer; $sv.VerticalScrollBarVisibility = "Auto"
    $listSp = New-Object System.Windows.Controls.StackPanel
    $sv.Content = $listSp
    [System.Windows.Controls.Grid]::SetRow($sv, 1); [void]$root.Children.Add($sv)

    $foot = New-Object System.Windows.Controls.DockPanel; $foot.Margin = "0,10,0,0"
    $leftBtns = New-Object System.Windows.Controls.StackPanel; $leftBtns.Orientation = "Horizontal"
    $btnDisAll = New-Object System.Windows.Controls.Button
    $btnDisAll.Content = if ($isTR) { "⏸ Tümünü Güvenle Kapat" } else { "⏸ Disable All Safely" }
    $btnDisAll.Background = New-Brush "#581C87"; $btnDisAll.Foreground = New-Brush "#F3E8FF"; $btnDisAll.BorderBrush = New-Brush "#A855F7"
    $btnDisAll.Padding = "12,5"; $btnDisAll.FontSize = 11; $btnDisAll.Margin = "0,0,6,0"; $btnDisAll.Cursor = "Hand"
    $btnEnAll = New-Object System.Windows.Controls.Button
    $btnEnAll.Content = if ($isTR) { "▶ Tümünü Geri Aç" } else { "▶ Re-enable All" }
    $btnEnAll.Background = New-Brush "#1E222B"; $btnEnAll.Foreground = New-Brush "#86EFAC"; $btnEnAll.BorderBrush = New-Brush "#22C55E"
    $btnEnAll.Padding = "12,5"; $btnEnAll.FontSize = 11; $btnEnAll.Cursor = "Hand"
    [void]$leftBtns.Children.Add($btnDisAll); [void]$leftBtns.Children.Add($btnEnAll)
    [System.Windows.Controls.DockPanel]::SetDock($leftBtns, "Left")

    $btnClose = New-Object System.Windows.Controls.Button
    $btnClose.Content = if ($isTR) { "Kapat" } else { "Close" }
    $btnClose.Background = New-Brush "#1E293B"; $btnClose.Foreground = New-Brush "#F8FAFC"; $btnClose.BorderBrush = New-Brush "#475569"
    $btnClose.Padding = "14,5"; $btnClose.FontSize = 11; $btnClose.Cursor = "Hand"
    [System.Windows.Controls.DockPanel]::SetDock($btnClose, "Right")
    [void]$foot.Children.Add($leftBtns); [void]$foot.Children.Add($btnClose)
    [System.Windows.Controls.Grid]::SetRow($foot, 2); [void]$root.Children.Add($foot)
    $dlg.Content = $root

    $script:CurTasksCache = @()
    $renderTasks = {
        $listSp.Children.Clear()
        $script:CurTasksCache = @(Get-CuratedScheduledTasks)
        $activeCnt = @($script:CurTasksCache | Where-Object { $_.Task.State -ne "Disabled" }).Count
        $lblHdr.Text = if ($isTR) { "⏱ Güvenle Yönetilebilen Görevler: $($script:CurTasksCache.Count) (Aktif: $activeCnt • Kapalı: $($script:CurTasksCache.Count - $activeCnt))" } else { "⏱ Safe Managed Tasks: $($script:CurTasksCache.Count) (Active: $activeCnt • Disabled: $($script:CurTasksCache.Count - $activeCnt))" }
        if ($script:CurTasksCache.Count -eq 0) {
            $emp = New-Object System.Windows.Controls.TextBlock
            $emp.Text = if ($isTR) { "Bu bilgisayarda temizlenecek telemetri/güncelleyici zamanlanmış görevi bulunamadı." } else { "No telemetry or updater scheduled tasks found on this PC." }
            $emp.Foreground = New-Brush "#94A3B8"; $emp.FontSize = 12; $emp.Margin = "6,16,6,6"
            [void]$listSp.Children.Add($emp)
            return
        }
        foreach ($item in $script:CurTasksCache) {
            $isDis = ($item.Task.State -eq "Disabled")
            $card = New-Object System.Windows.Controls.Border
            $card.Background = New-Brush "#151923"; $card.BorderBrush = New-Brush ($(if ($isDis) { "#166534" } else { "#262B36" }))
            $card.BorderThickness = "1"; $card.CornerRadius = "6"; $card.Padding = "10,7"; $card.Margin = "0,0,4,6"
            $g = New-Object System.Windows.Controls.Grid
            $c0 = New-Object System.Windows.Controls.ColumnDefinition; $c0.Width = "*"
            $c1 = New-Object System.Windows.Controls.ColumnDefinition; $c1.Width = "Auto"
            [void]$g.ColumnDefinitions.Add($c0); [void]$g.ColumnDefinitions.Add($c1)

            $info = New-Object System.Windows.Controls.StackPanel
            $t1 = New-Object System.Windows.Controls.TextBlock
            $stLbl = if ($isDis) { $(if ($isTR) { "○ Kapalı" } else { "○ Disabled" }) } else { $(if ($isTR) { "● Aktif" } else { "● Active" }) }
            $t1.Text = "$stLbl  |  $($item.Name)"
            $t1.FontSize = 12; $t1.FontWeight = "SemiBold"; $t1.Foreground = New-Brush ($(if ($isDis) { "#86EFAC" } else { "#F8FAFC" }))
            $catStr = if ($isTR) { $item.CatTR } else { $item.CatEN }
            $descStr = if ($isTR) { $item.TR } else { $item.EN }
            $t2 = New-Object System.Windows.Controls.TextBlock
            $t2.Text = "$catStr • $descStr"; $t2.FontSize = 10.5; $t2.Foreground = New-Brush "#94A3B8"; $t2.Margin = "0,2,0,0"
            [void]$info.Children.Add($t1); [void]$info.Children.Add($t2)
            [System.Windows.Controls.Grid]::SetColumn($info, 0); [void]$g.Children.Add($info)

            $tPathVal = $item.Path
            $tNameVal = $item.Name
            $tIsDisVal = $isDis
            $btnTog = New-Object System.Windows.Controls.Button
            $btnTog.Content = if ($tIsDisVal) { $(if ($isTR) { "▶ Geri Aç" } else { "▶ Enable" }) } else { $(if ($isTR) { "⏸ Kapat" } else { "⏸ Disable" }) }
            $btnTog.Background = New-Brush ($(if ($tIsDisVal) { "#052E16" } else { "#581C87" }))
            $btnTog.Foreground = New-Brush ($(if ($tIsDisVal) { "#86EFAC" } else { "#F3E8FF" }))
            $btnTog.BorderBrush = New-Brush ($(if ($tIsDisVal) { "#22C55E" } else { "#A855F7" }))
            $btnTog.Padding = "11,4"; $btnTog.FontSize = 11; $btnTog.VerticalAlignment = "Center"; $btnTog.Cursor = "Hand"
            $btnTog.Add_Click({
                if (-not (Need-Admin "Scheduled Tasks")) { return }
                try {
                    if ($tIsDisVal) {
                        Enable-ScheduledTask -TaskPath $tPathVal -TaskName $tNameVal -ErrorAction Stop | Out-Null
                        Write-Log ($(if ($isTR) { "▶ Görev geri açıldı: $tNameVal" } else { "▶ Task enabled: $tNameVal" })) "OK"
                    } else {
                        Disable-ScheduledTask -TaskPath $tPathVal -TaskName $tNameVal -ErrorAction Stop | Out-Null
                        Write-Log ($(if ($isTR) { "⏸ Görev kapatıldı: $tNameVal" } else { "⏸ Task disabled: $tNameVal" })) "OK"
                    }
                    & $renderTasks
                } catch {
                    Write-Log "Task toggle error ($tNameVal): $($_.Exception.Message)" "WARN"
                }
            }.GetNewClosure())
            [System.Windows.Controls.Grid]::SetColumn($btnTog, 1); [void]$g.Children.Add($btnTog)
            $card.Child = $g; [void]$listSp.Children.Add($card)
        }
    }

    $btnRef.Add_Click({ & $renderTasks }.GetNewClosure())
    $btnDisAll.Add_Click({
        if (-not (Need-Admin "Scheduled Tasks")) { return }
        $qAll = if ($isTR) { "Listedeki telemetri / güncelleyici zamanlanmış görevlerinin tamamı kapatılsın mı?`r`n`r`nBu işlem geri alınabilir ('▶ Tümünü Geri Aç'), ancak Windows güncelleme/telemetri görevleri durur." } else { "Disable all listed telemetry / updater scheduled tasks?`r`n`r`nThis is reversible ('▶ Re-enable All'), but it stops Windows update/telemetry tasks." }
        if ([System.Windows.MessageBox]::Show($qAll, "ASTR WinUtil v34", "YesNo", "Question") -ne "Yes") { return }
        $cnt = 0
        foreach ($it in @($script:CurTasksCache)) {
            if ($it.Task.State -ne "Disabled") {
                try { Disable-ScheduledTask -TaskPath $it.Path -TaskName $it.Name -ErrorAction Stop | Out-Null; $cnt++ } catch {}
            }
        }
        Write-Log ($(if ($isTR) { "⏸ $cnt arka plan telemetri/güncelleyici görevi güvenle kapatıldı." } else { "⏸ Safely disabled $cnt telemetry/updater task(s)." })) "DONE"
        & $renderTasks
    }.GetNewClosure())
    $btnEnAll.Add_Click({
        if (-not (Need-Admin "Scheduled Tasks")) { return }
        $qEn = if ($isTR) { "Kapalı durumdaki tüm zamanlanmış görevler geri açılsın mı?" } else { "Re-enable all disabled scheduled tasks in the list?" }
        if ([System.Windows.MessageBox]::Show($qEn, "ASTR WinUtil v34", "YesNo", "Question") -ne "Yes") { return }
        $cnt = 0
        foreach ($it in @($script:CurTasksCache)) {
            if ($it.Task.State -eq "Disabled") {
                try { Enable-ScheduledTask -TaskPath $it.Path -TaskName $it.Name -ErrorAction Stop | Out-Null; $cnt++ } catch {}
            }
        }
        Write-Log ($(if ($isTR) { "▶ $cnt zamanlanmış görev geri açıldı." } else { "▶ Re-enabled $cnt scheduled task(s)." })) "DONE"
        & $renderTasks
    }.GetNewClosure())
    $btnClose.Add_Click({ $dlg.Close() }.GetNewClosure())

    & $renderTasks
    [void]$dlg.ShowDialog()
})

$BtnFormatWizard.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 🚀 Format Sonrası Kurulum Sihirbazı" } else { "ASTR WinUtil v34 — 🚀 Post-Format Setup Wizard" }
    $dlg.Width = 580; $dlg.SizeToContent = "Height"; $dlg.MinHeight = 460; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F1F5F9"; $dlg.ResizeMode = "NoResize"
    $dlg.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = "16"
    $h1 = New-Object System.Windows.Controls.TextBlock
    $h1.Text = if ($isTR) { "🚀 Format Sonrası 3 Adımlı Hızlı Kurulum" } else { "🚀 Guided 3-Step Post-Format Setup" }
    $h1.FontSize = 15; $h1.FontWeight = "Bold"; $h1.Foreground = New-Brush "#F8FAFC"
    $h2 = New-Object System.Windows.Controls.TextBlock
    $h2.Text = if ($isTR) { "Bilgisayarının kullanım profilini seç; ASTR WinUtil önce yedek noktası alıp güvenli ayarları, hızlı DNS'i ve temel uygulamaları sırayla hazırlasın." } else { "Pick your usage profile; ASTR WinUtil creates a restore point, applies safe tweaks & fast DNS, and queues essential apps in one guided flow." }
    $h2.FontSize = 11.5; $h2.Foreground = New-Brush "#94A3B8"; $h2.TextWrapping = "Wrap"; $h2.Margin = "0,4,0,12"
    [void]$sp.Children.Add($h1); [void]$sp.Children.Add($h2)

    $lblStep1 = New-Object System.Windows.Controls.TextBlock
    $lblStep1.Text = if ($isTR) { "1. Kullanım Profilini Seç:" } else { "1. Choose Usage Profile:" }
    $lblStep1.FontSize = 12; $lblStep1.FontWeight = "Bold"; $lblStep1.Foreground = New-Brush "#38BDF8"; $lblStep1.Margin = "0,0,0,6"
    [void]$sp.Children.Add($lblStep1)

    $rbGame = New-Object System.Windows.Controls.RadioButton
    $rbGame.Content = if ($isTR) { "🎮 Oyuncu PC — Oyun ayarları (1:1 fare, Game DVR/Nagle/CPU kısıtlama kapalı) + Steam, Discord, Brave, 7-Zip, VC++, .NET" } else { "🎮 Gaming PC — Low-latency tweaks (1:1 aim, Game DVR/Nagle OFF) + Steam, Discord, Brave, 7-Zip, VC++, .NET" }
    $rbGame.Foreground = New-Brush "#F1F5F9"; $rbGame.FontSize = 11.5; $rbGame.IsChecked = $true; $rbGame.Margin = "4,0,0,6"
    $rbOffice = New-Object System.Windows.Controls.RadioButton
    $rbOffice.Content = if ($isTR) { "💼 İş & Günlük — Önerilen güvenli ayarlar (pil & yazıcı dostu) + Brave, 7-Zip, VLC, Everything, PowerToys, PDF24" } else { "💼 Work & Daily — Safe recommended tweaks (battery & printer friendly) + Brave, 7-Zip, VLC, Everything, PowerToys, PDF24" }
    $rbOffice.Foreground = New-Brush "#F1F5F9"; $rbOffice.FontSize = 11.5; $rbOffice.Margin = "4,0,0,6"
    $rbMin = New-Object System.Windows.Controls.RadioButton
    $rbMin.Content = if ($isTR) { "✦ Minimal & Saf — Sadece güvenli temel Windows ayarları + 7-Zip, Everything, VC++ Runtime" } else { "✦ Minimal & Clean — Essential safe tweaks only + 7-Zip, Everything, VC++ Runtime" }
    $rbMin.Foreground = New-Brush "#F1F5F9"; $rbMin.FontSize = 11.5; $rbMin.Margin = "4,0,0,12"
    [void]$sp.Children.Add($rbGame); [void]$sp.Children.Add($rbOffice); [void]$sp.Children.Add($rbMin)

    $lblStep2 = New-Object System.Windows.Controls.TextBlock
    $lblStep2.Text = if ($isTR) { "2. Uygulanacak Adımlar (İstemediğini Kapatabilirsin):" } else { "2. Steps to Run (Uncheck Anything to Skip):" }
    $lblStep2.FontSize = 12; $lblStep2.FontWeight = "Bold"; $lblStep2.Foreground = New-Brush "#4ADE80"; $lblStep2.Margin = "0,0,0,6"
    [void]$sp.Children.Add($lblStep2)

    $chkWizRp = New-Object System.Windows.Controls.CheckBox
    $chkWizRp.Content = if ($isTR) { "🛡 Önce Güvenli Sistem Geri Yükleme Noktası Oluştur (Önerilen)" } else { "🛡 Create a System Restore Point First (Recommended)" }
    $chkWizRp.Foreground = New-Brush "#E2E8F0"; $chkWizRp.FontSize = 11.5; $chkWizRp.IsChecked = $true; $chkWizRp.Margin = "4,0,0,5"
    $chkWizTw = New-Object System.Windows.Controls.CheckBox
    $chkWizTw.Content = if ($isTR) { "⚡ Profilin Windows 11 Ayar & Servislerini Uygula (Geri Alınabilir)" } else { "⚡ Apply Profile Windows Tweaks & Services (Reversible)" }
    $chkWizTw.Foreground = New-Brush "#E2E8F0"; $chkWizTw.FontSize = 11.5; $chkWizTw.IsChecked = $true; $chkWizTw.Margin = "4,0,0,5"
    $chkWizDns = New-Object System.Windows.Controls.CheckBox
    $chkWizDns.Content = if ($isTR) { "🌐 Hızlı & Güvenli DNS Uygula (Cloudflare 1.1.1.1 / 1.0.0.1)" } else { "🌐 Apply Fast & Secure DNS (Cloudflare 1.1.1.1 / 1.0.0.1)" }
    $chkWizDns.Foreground = New-Brush "#E2E8F0"; $chkWizDns.FontSize = 11.5; $chkWizDns.IsChecked = $true; $chkWizDns.Margin = "4,0,0,5"
    $chkWizApps = New-Object System.Windows.Controls.CheckBox
    $chkWizApps.Content = if ($isTR) { "📦 Profilin Temel Uygulamalarını Seç ve Kurulum Sekmesine Geç" } else { "📦 Pre-select Profile Essential Apps & Switch to Installer Tab" }
    $chkWizApps.Foreground = New-Brush "#E2E8F0"; $chkWizApps.FontSize = 11.5; $chkWizApps.IsChecked = $true; $chkWizApps.Margin = "4,0,0,12"
    [void]$sp.Children.Add($chkWizRp); [void]$sp.Children.Add($chkWizTw); [void]$sp.Children.Add($chkWizDns); [void]$sp.Children.Add($chkWizApps)

    $script:WizRun = $false
    $btnRow = New-Object System.Windows.Controls.StackPanel; $btnRow.Orientation = "Horizontal"; $btnRow.HorizontalAlignment = "Right"
    $btnGo = New-Object System.Windows.Controls.Button
    $btnGo.Content = if ($isTR) { "🚀 Sihirbazı Başlat" } else { "🚀 Start Wizard" }
    $btnGo.Background = New-Brush "#C8102E"; $btnGo.Foreground = New-Brush "#FFFFFF"; $btnGo.BorderBrush = New-Brush "#E11D48"
    $btnGo.Padding = "16,7"; $btnGo.FontSize = 12; $btnGo.FontWeight = "Bold"; $btnGo.Margin = "0,0,8,0"; $btnGo.Cursor = "Hand"
    $btnGo.Add_Click({ $script:WizRun = $true; $dlg.Close() }.GetNewClosure())
    $btnCancel = New-Object System.Windows.Controls.Button
    $btnCancel.Content = if ($isTR) { "Vazgeç" } else { "Cancel" }
    $btnCancel.Background = New-Brush "#1E293B"; $btnCancel.Foreground = New-Brush "#E2E8F0"; $btnCancel.BorderBrush = New-Brush "#475569"
    $btnCancel.Padding = "12,7"; $btnCancel.FontSize = 11.5; $btnCancel.Cursor = "Hand"
    $btnCancel.Add_Click({ $dlg.Close() }.GetNewClosure())
    [void]$btnRow.Children.Add($btnGo); [void]$btnRow.Children.Add($btnCancel)
    [void]$sp.Children.Add($btnRow)
    $dlg.Content = $sp
    [void]$dlg.ShowDialog()

    if (-not $script:WizRun) { return }

    $profileMode = if ($rbGame.IsChecked) { "Game" } elseif ($rbOffice.IsChecked) { "Office" } else { "Minimal" }
    Write-Log ($(if ($isTR) { "🚀 Format Sonrası Sihirbazı başlatıldı ($profileMode)..." } else { "🚀 Starting Post-Format Wizard ($profileMode)..." })) "INFO"

    if ($chkWizRp.IsChecked -and (Need-Admin "Restore Point")) {
        Invoke-CreateSafeRestorePoint "ASTR WinUtil v34 (Format Sihirbazi)"
    }
    if ($chkWizTw.IsChecked) {
        if ($profileMode -eq "Game") {
            $BtnPlanGaming.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        } elseif ($profileMode -eq "Office") {
            $BtnPlanOffice.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        } else {
            $BtnPlanRecommended.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        }
        $TwRestorePoint.IsChecked = $false
        $BtnRunTweaks.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    }
    if ($chkWizDns.IsChecked) {
        Set-QuickDns "Cloudflare (1.1.1.1)" @("1.1.1.1","1.0.0.1")
    }
    if ($chkWizApps.IsChecked) {
        $appIds = switch ($profileMode) {
            "Game"   { @("7zip.7zip","Brave.Brave","Valve.Steam","Discord.Discord","abbodi1406.vcredist","Microsoft.DotNet.DesktopRuntime.8","voidtools.Everything") }
            "Office" { @("7zip.7zip","Brave.Brave","VideoLAN.VLC","voidtools.Everything","Microsoft.PowerToys","geeksoftwareGmbH.PDF24Creator") }
            default  { @("7zip.7zip","voidtools.Everything","abbodi1406.vcredist") }
        }
        $NavApps.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
        $selCnt = 0
        foreach ($e in $script:AppCheckBoxes) {
            $pick = ($appIds -contains $e.App.Id) -and (-not $e.Installed -or $e.Outdated)
            $e.Box.IsChecked = $pick
            if ($pick) { $selCnt++ }
        }
        Update-SelectedCount
        Write-Log ($(if ($isTR) { "🚀 Sihirbaz tamamlandı: $selCnt temel uygulama kurulum için seçildi — 'Seçilenleri Kur / Güncelle' ile başlatabilirsin." } else { "🚀 Wizard complete: $selCnt essential app(s) queued — click 'Install / Upgrade Selected' to start." })) "DONE"
    } else {
        Write-Log ($(if ($isTR) { "🚀 Format Sonrası Sihirbazı tamamlandı!" } else { "🚀 Post-Format Wizard completed!" })) "DONE"
    }
})


# ==============================================================================
# V33: PC'DEN PC'YE UYGULAMA AKTARMA (WINGET EXPORT / IMPORT)
# ==============================================================================
$BtnExportImportApps.Add_Click({
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Window
    $dlg.Title = if ($isTR) { "ASTR WinUtil v34 — 📤 PC'den PC'ye Uygulama Aktarma" } else { "ASTR WinUtil v34 — 📤 PC-to-PC App Transfer" }
    $dlg.Width = 520; $dlg.SizeToContent = "Height"; $dlg.MinHeight = 260; $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#0F1117"; $dlg.Foreground = New-Brush "#F1F5F9"; $dlg.ResizeMode = "NoResize"
    $dlg.FontFamily = New-Object System.Windows.Media.FontFamily("Segoe UI")

    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = "16"
    $t1 = New-Object System.Windows.Controls.TextBlock
    $t1.Text = if ($isTR) { "📤 Kurulu Uygulamaları Yedekle / Başka PC'ye Aktar" } else { "📤 Export Installed Apps / Import on Another PC" }
    $t1.FontSize = 14.5; $t1.FontWeight = "Bold"; $t1.Foreground = New-Brush "#7DD3FC"
    $t2 = New-Object System.Windows.Controls.TextBlock
    $t2.Text = if ($isTR) { "Resmi WinGet Export/Import motorunu kullanarak bu bilgisayardaki tüm uygulamaların listesini tek JSON dosyasına kaydedebilir veya format sonrası başka bir PC'de tek tıkla geri kurabilirsin." } else { "Uses official WinGet Export/Import to save every installed app on this PC into a single JSON file, or batch-install them on a fresh PC in one click." }
    $t2.FontSize = 11.5; $t2.Foreground = New-Brush "#94A3B8"; $t2.TextWrapping = "Wrap"; $t2.Margin = "0,6,0,14"
    [void]$sp.Children.Add($t1); [void]$sp.Children.Add($t2)

    $btnExp = New-Object System.Windows.Controls.Button
    $btnExp.Content = if ($isTR) { "📤 Bu PC'deki Tüm Uygulamaları Dışa Aktar (winget export)" } else { "📤 Export All Installed Apps on This PC (winget export)" }
    $btnExp.Background = New-Brush "#052E16"; $btnExp.Foreground = New-Brush "#86EFAC"; $btnExp.BorderBrush = New-Brush "#22C55E"
    $btnExp.Padding = "12,9"; $btnExp.FontSize = 12; $btnExp.FontWeight = "SemiBold"; $btnExp.Margin = "0,0,0,8"; $btnExp.Cursor = "Hand"
    $btnExp.Add_Click({
        $wgExe = Ensure-WinGetReady
        if (-not $wgExe) { return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = "WinGet JSON (*.json)|*.json"
        $sfd.FileName = "ASTR_PC_Uygulamalar_$(Get-Date -Format 'yyyyMMdd').json"
        if ($sfd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $outFile = $sfd.FileName
        Write-Log ($(if ($isTR) { "WinGet uygulama listesi dışa aktarılıyor: $outFile..." } else { "Exporting WinGet app list to: $outFile..." })) "INFO"
        $res = Invoke-WinGetNonBlocking -ArgList @("export","-o",$outFile,"--accept-source-agreements")
        if ((Test-Path $outFile) -and (Get-Item $outFile).Length -gt 20) {
            Write-Log ($(if ($isTR) { "✓ Uygulama listesi kaydedildi: $outFile" } else { "✓ App list exported: $outFile" })) "DONE"
            [void][System.Windows.MessageBox]::Show($(if ($isTR) { "Uygulama listeniz başarıyla dışa aktarıldı:`r`n$outFile`r`n`r`nFormat sonrası veya yeni bilgisayarda 'İçe Aktar' ile hepsini tek tıkla kurabilirsiniz." } else { "Your app list was exported successfully:`r`n$outFile`r`n`r`nUse 'Import' on any fresh PC to reinstall them in one click." }), "ASTR WinUtil v34", "OK", "Information")
            $dlg.Close()
        } else {
            Write-Log "WinGet export code: $($res.ExitCode)" "WARN"
        }
    }.GetNewClosure())

    $btnImp = New-Object System.Windows.Controls.Button
    $btnImp.Content = if ($isTR) { "📥 Yedek Dosyasından Uygulamaları Geri Kur (winget import)" } else { "📥 Import & Reinstall Apps from JSON (winget import)" }
    $btnImp.Background = New-Brush "#C8102E"; $btnImp.Foreground = New-Brush "#FFFFFF"; $btnImp.BorderBrush = New-Brush "#E11D48"
    $btnImp.Padding = "12,9"; $btnImp.FontSize = 12; $btnImp.FontWeight = "SemiBold"; $btnImp.Margin = "0,0,0,12"; $btnImp.Cursor = "Hand"
    $btnImp.Add_Click({
        $wgExe = Ensure-WinGetReady
        if (-not $wgExe) { return }
        $ofd = New-Object System.Windows.Forms.OpenFileDialog
        $ofd.Filter = "WinGet JSON (*.json)|*.json"
        if ($ofd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $inFile = $ofd.FileName
        # v34: Ice aktarma onizlemesi - JSON'daki paket listesi onaylanmadan kurulum baslamaz (winget export formati: Sources[].Packages[].PackageIdentifier)
        try {
            $impJson = Get-Content -LiteralPath $inFile -Raw -Encoding UTF8 | ConvertFrom-Json -ErrorAction Stop
            $impIds = @()
            if ($impJson.Sources) {
                foreach ($src in @($impJson.Sources)) {
                    if ($src.Packages) { $impIds += @($src.Packages | ForEach-Object { if ($_.PackageIdentifier) { $_.PackageIdentifier } elseif ($_.Id) { $_.Id } }) }
                }
            } elseif ($impJson.Packages) {
                $impIds += @($impJson.Packages | ForEach-Object { if ($_.PackageIdentifier) { $_.PackageIdentifier } elseif ($_.Id) { $_.Id } elseif ($_.Name) { $_.Name } })
            }
            $impIds = @($impIds | Where-Object { $_ })
            if ($impIds.Count -eq 0) {
                Write-Log ($(if ($isTR) { "Seçilen JSON dosyasında kurulacak paket bulunamadı." } else { "No packages found in the selected JSON file." })) "WARN"
                return
            }
            $impPrev = ((@($impIds | Select-Object -First 12) | ForEach-Object { "• $_" }) -join "`r`n")
            $impMore = if ($impIds.Count -gt 12) { if ($isTR) { "`r`n… ve $($impIds.Count - 12) uygulama daha" } else { "`r`n… and $($impIds.Count - 12) more" } } else { "" }
            $impAsk = if ($isTR) { "JSON dosyasındaki $($impIds.Count) uygulama kurulacak (kaynakta bulunamayanlar atlanır):`r`n`r`n$impPrev$impMore`r`n`r`nDevam edilsin mi?" } else { "$($impIds.Count) app(s) from the JSON file will be installed (unavailable ones are skipped):`r`n`r`n$impPrev$impMore`r`n`r`nProceed?" }
            if ([System.Windows.MessageBox]::Show($impAsk, "ASTR WinUtil v34 — WinGet Import", "YesNo", "Question") -ne "Yes") { return }
        } catch {
            Write-Log ($(if ($isTR) { "İçe aktarma dosyası okunamadı (geçersiz JSON): $($_.Exception.Message)" } else { "Could not read import file (invalid JSON): $($_.Exception.Message)" })) "WARN"
            return
        }
        Write-Log ($(if ($isTR) { "WinGet toplu içe aktarma başlatılıyor: $inFile..." } else { "Starting WinGet batch import: $inFile..." })) "INFO"
        # v34: Yol tek tirnak icerirse komutu bozmasin diye PowerShell tek-tirnak kacisi ('' ) uygulanir
        $safeWg = "$wgExe".Replace("'", "''")
        $safeIn = "$inFile".Replace("'", "''")
        Start-Process powershell.exe -ArgumentList "-NoExit -Command `"Write-Host 'ASTR WinUtil v34: Uygulamalar JSON yedeginden kuruluyor...' -ForegroundColor Cyan; & '$safeWg' import -i '$safeIn' --accept-package-agreements --accept-source-agreements --ignore-unavailable`""
        $dlg.Close()
    }.GetNewClosure())

    $btnCls = New-Object System.Windows.Controls.Button
    $btnCls.Content = if ($isTR) { "Kapat" } else { "Close" }
    $btnCls.Background = New-Brush "#1E293B"; $btnCls.Foreground = New-Brush "#E2E8F0"; $btnCls.BorderBrush = New-Brush "#475569"
    $btnCls.Padding = "14,5"; $btnCls.HorizontalAlignment = "Right"; $btnCls.Cursor = "Hand"
    $btnCls.Add_Click({ $dlg.Close() }.GetNewClosure())

    [void]$sp.Children.Add($btnExp); [void]$sp.Children.Add($btnImp); [void]$sp.Children.Add($btnCls)
    $dlg.Content = $sp
    [void]$dlg.ShowDialog()
})

$window.ShowDialog() | Out-Null
