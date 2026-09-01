# Tweak Dong script for windows by using powershell
# I'm tired to be always tweaking each windows instalation
# So that I made this script to simply my work
# I need to just click, click, wait and done

# Importing needed modules
Import-Module -Name $PSScriptRoot\modules\Console -Force
Import-Module -Name $PSScriptRoot\modules\Machine -Force
Import-Module -Name $PSScriptRoot\modules\PrettyOutput -Force

# Tweak modules
Import-Module -Name $PSScriptRoot\modules\Tweaks\DesktopLooks -Force

# Global variabels
$Title = "TWEAK DONG - v0.0.1"
$ComputerInfo = $Null
$TweakCount = 4
$Tweaks = [ordered]@{
    "Install Softwares" = [ordered]@{
        "Install WinGet (latest version from https://github.com/microsoft/winget-cli" = $Null
        "Install Windows Terminal (need WinGet)" = $Null
    }
    "Ordinary Windows Tweaks" = [ordered]@{
        "Personalize" = [ordered]@{
            "Desktop looks" = [ordered]@{
				"Wallpaper Path" = { Set-Wallpaper }
			}
        }
    }
    "Advanced Windows Tweaks" = [ordered]@{
        "Windows Update" = $Null
    }
}

################################
# Main logic
################################

$Context = $Tweaks
$Contexts = [System.Collections.ArrayList]@($Context)
[int]$UserChoice = -1
$Looping = $True

Clear-Host
Set-Title -Title $Title

Write-Script -ForegroundColor White -String ' /$$$$$$$$ /$$      /$$ /$$$$$$$$  /$$$$$$  /$$   /$$       /$$$$$$$   /$$$$$$  /$$   /$$  /$$$$$$'
Write-Script -ForegroundColor White -String '|__  $$__/| $$  /$ | $$| $$_____/ /$$__  $$| $$  /$$/      | $$__  $$ /$$__  $$| $$$ | $$ /$$__  $$'
Write-Script -ForegroundColor White -String '   | $$   | $$ /$$$| $$| $$      | $$  \ $$| $$ /$$/       | $$  \ $$| $$  \ $$| $$$$| $$| $$  \__/'
Write-Script -ForegroundColor White -String '   | $$   | $$/$$ $$ $$| $$$$$   | $$$$$$$$| $$$$$/        | $$  | $$| $$  | $$| $$ $$ $$| $$ /$$$$'
Write-Script -ForegroundColor White -String '   | $$   | $$$$_  $$$$| $$__/   | $$__  $$| $$  $$        | $$  | $$| $$  | $$| $$  $$$$| $$|_  $$'
Write-Script -ForegroundColor White -String '   | $$   | $$$/ \  $$$| $$      | $$  | $$| $$\  $$       | $$  | $$| $$  | $$| $$\  $$$| $$  \ $$'
Write-Script -ForegroundColor White -String '   | $$   | $$/   \  $$| $$$$$$$$| $$  | $$| $$ \  $$      | $$$$$$$/|  $$$$$$/| $$ \  $$|  $$$$$$/'
Write-Script -ForegroundColor White -String '   |__/   |__/     \__/|________/|__/  |__/|__/  \__/      |_______/  \______/ |__/  \__/ \______/ '
Write-NewLine -Count 1
Write-Script -ForegroundColor White -String " $($Title) - Created by: Diandra :3"
Write-NewLine -Count 1

$ComputerInfo = Get-MachineInfo
Write-Script -Level Success -String "This machine info obtained"

Write-Script -NoNewLine -Level Info -String "Entering the main menu of this script"
Start-Sleep -Seconds 1
while ($Looping) {
    Clear-Host

	if ($Context -eq $Tweaks) {
        Write-ScriptHeader -ComputerInfo $ComputerInfo -TweakCount $TweakCount
        Write-NewLine -Count 1
    }

    Write-SelectionList -DictionaryList $Context # Print tweaks list
    
    try {
        Write-NewLine -Count 1
		if ($Contexts.Count -le 1) {
			Write-Script -ForegroundColor White -String "[0] Exit"
		}
		else {
			Write-Script -ForegroundColor White -String "[0] Back"
		}
        Write-NewLine -Count 1

		Write-Script -NoNewLine -ForegroundColor Yellow -String "Select> "
        $UserChoice = Read-Host
    }
    catch {
		Write-NewLine -Count 1
        
		Write-Script -Level Error -String "Mm, you just input non-integer right? i know it"
        Start-Sleep -Seconds 1
        continue
    }

	if ($UserChoice -gt 0) {
		$ActualSelection = $Null
		$Count = 0

		foreach ($Selection in $Context.GetEnumerator()) {
			$Name = $Selection.Name
			$Value = $Selection.Value

			if (($UserChoice-$Count) -le $Value.Count) {
				$ActualSelection = $Value[$UserChoice-1-$Count]	
				break
			}
		
			$Count += $Value.Count
		}
		
		if ($ActualSelection) {
			$SelectionType = $ActualSelection.GetType().Name

			if ($SelectionType -eq "OrderedDictionary") {
				$Contexts.Add($ActualSelection)
				$Context = $Contexts[-1]
			}
			elseif ($SelectionType -eq "ScriptBlock") {
				Clear-Host
				Invoke-Command -ScriptBlock $ActualSelection
			}
		}
		else {
			Write-NewLine -Count 1

			Write-Script -Level Error -String "Either it doesn''t exists or out of list range"
			Start-Sleep -Seconds 2
		}
	}
	else {
		$Contexts.RemoveAt($Contexts.Count-1)

		if ($Contexts.Count -gt 0) {
			$Context = $Contexts[-1]
		}
		else {
			break
		}
	}
}

Clear-Host
Set-PrevTitle
Write-Script -Level Success -String "Cleanup finished"

Write-NewLine -Count 1
Write-Script -ForegroundColor White -String "Thank you for using our script!"
