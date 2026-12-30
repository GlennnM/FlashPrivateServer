@echo off
powershell -NoLogo -NoProfile -Command "Get-Content -Raw '%~f0' | ForEach-Object {($_ -split ':PS\r?\n',2)[1] | Invoke-Expression}" %*
exit /b
goto :EOF
:PS


$VERSION = "5.5.1"
$SIZE = 102048071
$win_steam =${env:ProgramFiles(x86)}+"\Steam\steamapps\common\Ninja Kiwi Archive\resources"
$win_standalone1=${env:LocalAppData}+"\Programs\Ninja Kiwi Archive\resources"
$win_standalone2=${env:ProgramFiles}+"\Ninja Kiwi\Ninja Kiwi Archive\resources"
$mac_steam=$HOME +"/Library/Application Support/Steam/steamapps/common/Ninja Kiwi Archive/resources"
$mac_standalone="/Applications/Ninja Kiwi Archive*.app/Contents/Resources"
$linux_steam = $HOME + "/.steam/steam/steamapps/common/Ninja Kiwi Archive/resources"
$linux_steam2 = $HOME + "/.local/share/Steam/steamapps/common/Ninja Kiwi Archive/resources"
$linux_proton = $HOME + "/.steam/steam/steamapps/compatdata/1275350/pfx/drive_c/Program Files (x86)/Steam/steamapps/common/Ninja Kiwi Archive/resources"
$URL="https://github.com/GlennnM/FlashPrivateServer/releases/download/v" + $VERSION +"/app.zip"
$filename="app.asar"
$global:count_=0
[int]$MB = $SIZE / 0.1MB
$MB_FLOAT = $MB / 10
function DownloadThenExtract([string]$cache,[string]$zippath,[string]$downloadpath,[int]$FULL_SIZE){
	[int]$FULL_MB = $FULL_SIZE / 0.1MB
	$FULL_MB_FLOAT = $FULL_MB / 10
	$N = (New-Object Net.WebClient)
	try {
		Write-Host -NoNewline "Downloading $filename ... "
		$E = $N.DownloadFileTaskAsync($zippath,$downloadpath)
		while (!($E.IsCompleted)) {
			Start-Sleep -Seconds 1
                if(Test-Path -Path $downloadpath){
				    $size = (Get-Item -Path $downloadpath).Length
				    if ($size -eq 0) {
					    continue
				    }
				    [int]$percent = ($size / $FULL_SIZE * 1000)
				    [int]$mb = $size / 0.1MB
				    $percent_float = $percent / 10
				    $mb_float = $mb / 10
				    #Write-Progress -Activity "Downloading app.asar:" -Status "$percent_float% complete.." -PercentComplete $percent_float
				    Write-Host -NoNewline "`rDownloading $filename ... $percent_float% ($mb_float MB/$FULL_MB_FLOAT MB)    "
                
                }
			
		}
		if ($size -ne $FULL_SIZE) {
			"`n"
			throw
		}
		if(Test-Path -Path $cache'/install.zip'){
		}else{
			"`nDownload failed. You might need to run as an admin, or check your internet connection."
			return
		}
		Write-Host -NoNewline "`rDownloading $filename complete!                        "
        if(Test-Path -Path $cache'/app.asar'){
        	if(Test-Path -Path $cache'/appv.asar'){
                Remove-Item -Path $cache'/appv.asar' -ErrorAction Stop
			}
            try{
		    	Rename-Item -Path $cache'/app.asar' -NewName "appv.asar" -ErrorAction Stop
            }catch{
                "`nArchive was probably not closed, or you don't have permissions. Installation failed."
                return
            }
        }
        try{
	    	Remove-Item -Path $cache'/app.asar.sig' -ErrorAction Stop
        }catch{
            
        }
		"`nExtracting..."
		try {
			"Attempting unzip method 1(powershell 5+)..."
			Expand-Archive -Path "$cache/install.zip" -DestinationPath "$cache/"

		} catch {
			try {
				"Attempting unzip method 2(.NET)..."
				Add-Type -AssemblyName System.IO.Compression.FileSystem
				function Unzip
				{
					param([string]$zipfile,[string]$outpath)

					[System.IO.Compression.ZipFile]::ExtractToDirectory($zipfile,$outpath)
				}

				Unzip "$cache/install.zip" "$cache/"
			} catch {
				try {
					"Attempting unzip method 3(tar -xvf)"
					Start-Process tar -Wait -NoNewWindow -ArgumentList -WorkingDirectory "$cache" @("-xvf","install.zip")

				} catch {
					if ($IsWindows -or $ENV:OS) {
						"Attempting unzip method 4(7zip)"
						Start-Process -Wait -FilePath "C:\Program Files\7-Zip\7z.exe" -NoNewWindow -WorkingDirectory "$cache" -ArgumentList @("e","install.zip")
					} else {
						"Attempting unzip method 4(unzip)"
						Start-Process Unzip -Wait -NoNewWindow -WorkingDirectory "$cache" -ArgumentList @("install.zip")
					}
				}

			}
		}
		Remove-Item "$cache/install.zip" -ErrorAction Stop

		if (Test-Path -Path $cache'/app.asar') {
            $global:count_++

			"Mod installation for NK Archive at "+$cache+" probably succeeded!!"
		} else {
			"Mod installation failed."
		}
	} catch {
		"One or more files failed to download"
	} finally {
		try {
			$N.CancelAsync();
		} catch {

		}
		$N.Dispose();
	}
}
"Flash Private Server Installer by glenn m"
	"The following mods will be installed:"
	"Flash Private Server"
    "(BTD5, Battles, BMC, SAS3, SAS4, Countersnipe)"
    "Enable hidden+extra archive games"
	"Approx data size: $MB_FLOAT MB"
	"==============================="
"Checking version..."
$N = (New-Object Net.WebClient)
try{
	$temp = $env:TEMP
	Invoke-WebRequest -Uri "https://raw.githubusercontent.com/GlennnM/FlashPrivateServer/refs/heads/main/version.txt" -OutFile "test.txt"
	$V = (Get-Content 'test.txt' -Raw)
	Remove-Item 'test.txt' -ErrorAction Stop
	if ($null -eq $V){
		"ERROR(1): script is not up to date, or you don't have an internet connection. Please update it at https://github.com/GlennnM/FlashPrivateServer"
		$Q = Read-Host "Press enter to exit..."
		exit
	}
	if ($V -ne $VERSION) {
		"ERROR: script is not up to date. Please update it at https://github.com/GlennnM/FlashPrivateServer"
		$Q = Read-Host "Press enter to exit..."
		exit
	}
}catch{
	"ERROR(2): script is not up to date, or you don't have an internet connection. Please update it at https://github.com/GlennnM/FlashPrivateServer"
	$Q = Read-Host "Press enter to exit..."
	exit
}
finally{
	try {
		$N.CancelAsync();
	} catch {

	}
	$N.Dispose();
}
    "If you have a non-Steam installation, make sure to run this as an admin!!"
	$X = Read-Host "Please ensure all Ninja Kiwi Archive windows(INCLUDING THE LAUNCHER!!!) are closed, then press ENTER to begin installation..."

if ($IsWindows -or $ENV:OS) {
    if (Test-Path -Path $win_steam) {
        "Located windows/steam installation(probably)"
        DownloadThenExtract -cache $win_steam -zippath $URL -downloadpath $win_steam'/install.zip' -FULL_SIZE $SIZE
    }
    if (Test-Path -Path $win_standalone1) {
        "Located windows/standalone installation(probably)"
        DownloadThenExtract -cache $win_standalone1 -zippath $URL -downloadpath $win_standalone1'/install.zip' -FULL_SIZE $SIZE
    }
    if (Test-Path -Path $win_standalone2) {
        "Located windows/standalone(All Users) installation(probably)"
        "If this fails, try running powershell as admin"
        "(or, if one of the previous steps succeeded, just use that archive instead)"
        try{
        DownloadThenExtract -cache $win_standalone2 -zippath $URL -downloadpath $win_standalone2'/install.zip' -FULL_SIZE $SIZE
        }catch{

        }
    }
}else{
    if(Test-Path -Path $mac_steam){
        "Located mac/steam installation(probably)"
        
        DownloadThenExtract -cache $mac_steam -zippath $URL -downloadpath $mac_steam'/install.zip' -FULL_SIZE $SIZE

    }if(Test-Path -Path $mac_standalone){
        "Located mac/standalone installation(probably)"
		$single = Get-ChildItem -Path $mac_standalone | Select-Object -First 1
        DownloadThenExtract -cache $single -zippath $URL -downloadpath $single'/install.zip' -FULL_SIZE $SIZE

    }
    if(Test-Path -Path $linux_steam){
        "Located linux/steam installation(probably)"
        
        DownloadThenExtract -cache $linux_steam -zippath $URL -downloadpath $linux_steam'/install.zip' -FULL_SIZE $SIZE

    }if(Test-Path -Path $linux_steam2){
        "Located linux/steam installation(probably)"
        DownloadThenExtract -cache $linux_steam2 -zippath $URL -downloadpath $linux_steam2'/install.zip' -FULL_SIZE $SIZE

    }if(Test-Path -Path $linux_proton){
        "Located linux/proton installation(probably)"
        DownloadThenExtract -cache $linux_proton -zippath $URL -downloadpath $linux_proton'/install.zip' -FULL_SIZE $SIZE

    }
}
"Successful installations: "+$global:count_
if($global:count_ -gt 0){
    "=========================="
    "You can now play multiplayer on the NK Archive! If some installations failed, scroll up to see which ones succeeded."
	"If you were already logged in to the Archive before installing, you may need to **log out and in again** for save syncing to work!"
	"Also keep in mind NK Archive does not use the same accounts as other NK Steam/Mobile games."
}else{
    "Make sure you have the Ninja Kiwi Archive installed."
	"If you do, this might be due to a non-default Steam folder or other drive used for storage. Try installing manually: https://github.com/GlennnM/FlashPrivateServer#second-method---all-platforms-manual-installation"
}
$X = Read-Host "Press enter to exit..."