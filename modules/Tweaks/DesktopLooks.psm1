# Tweaks for desktop looks

Import-Module -Name $PSScriptRoot\..\PrettyOutput -Force

function Restart-Explorer {
	Stop-Process -Name explorer -Force
}

function Set-Wallpaper {
	$SystemKeyParent = "HKCU:SOFTWARE\Microsoft\Windows\CurrentVersion\Policies"
	$SystemKey = $SystemKeyParent + "\" + "System"

	New-Item -Path $SystemKeyParent -Name "System" 2>$Null | Out-Null
	Write-Script -Level Success -String "''$($SystemKey)'' key created"

	New-ItemProperty -Path $SystemKey -Name "Wallpaper" -PropertyType String 2>$Null | Out-Null
	Write-Script -Level Success -String "''Wallpaper'' property created at ''$($SystemKey)''"

	[string]$WallpaperPath = $Null
	
	while ($True) {	
		Write-Script -Level Success -String "Obtained updated ''Wallpaper'' property value"
		$WallpaperValue = Get-ItemPropertyValue -Path $SystemKey -Name "Wallpaper"
		Write-NewLine -Count 1
	
		Write-Script -ForegroundColor White -String "Notes:"
		Write-Script -ForegroundColor White -String "	The path of wallpaper must be fullpath such as C:\Users\user\Pictures\Wallpaper.png"
		Write-Script -ForegroundColor White -String "	After applying the specified wallpaper, it''s highly recommended to re-login"
		Write-NewLine -Count 1

		Write-Script -NoNewLine -ForegroundColor White -String "Current Wallpaper: "
		if ($WallpaperValue.Length -lt 1) {
			Write-Script -ForegroundColor Red -String "Nothing"
		}
		else {
			Write-Script -ForegroundColor Yellow -String $WallpaperValue
		}
		
		Write-NewLine -Count 1
		Write-Script -ForegroundColor White -String "[0] exit	[1] delete"
		Write-Script -NoNewLine -ForegroundColor Yellow -String "Path> "

		$WallpaperPath = Read-Host
		
		Write-NewLine -Count 1
		if ($WallpaperPath -eq "0") {
			return
		}
		elseif ($WallpaperPath -eq "1") {
			Remove-ItemProperty -Path $SystemKey -Name "Wallpaper"
			Restart-Explorer
			
			Write-Script -Level Success -String "''Wallpaper'' property at ''$($SystemKey)'' deleted"
			Start-Sleep -Seconds 1
			return
		}
		elseif (-not $(Test-Path "$($WallpaperPath)" -PathType Leaf)) {
			Write-Script -ForegroundColor Red -Level Error -String "Either the specified path doesn''t exists or non-file"
			Start-Sleep -Seconds 1
			Clear-Host
			continue
		}

		Set-ItemProperty -Path $SystemKey -Name "Wallpaper" -Value "$($WallpaperPath)"
		Restart-Explorer
		
		Write-Script -Level Success -String "''Wallpaper'' property value updated to ''$($WallpaperPath)''"
		Start-Sleep -Seconds 1
		return
	}
}
