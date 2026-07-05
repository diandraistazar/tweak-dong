# Tweak Dong script for windows by using powershell
# I'm tired to be always tweaking each windows instalation
# So that I made this script to simply my work
# I need to just click, click, wait and done

Clear-Host

$Title = "TWEAK DONG - v0.0.1"
$host.UI.RawUI.WindowTitle = $Title
$WindowSize = $host.UI.RawUI.WindowSize # Get current powershell window size

$ComputerInfo = [ordered]@{}

# Changed status
$IsChanged = $false
$ChangedStrings = @{
    $true = "Changes occur"
    $false = "No changes"
}

# Tweaking information (You can modify as you need!)
$Tweaks = [ordered]@{
    "Install Softwares" = [ordered]@{
        "Install WinGet (latest version from https://github.com/microsoft/winget-cli" = $Null
        "Install Windows Terminal (need WinGet)" = $Null
    }
    "Ordinary Windows Tweaks" = [ordered]@{
        "Personalize" = [ordered]@{
            "Change Desktop Wallpaper" = $Null
            "Change Desktop Color" = $Null
        }
    }
    "Advanced Windows Tweaks" = [ordered]@{
        "Windows Update" = $Null
    }
}
$TweakCount = 1

function ToggleChangedStatus {
    $IsChanged = ! $IsChanged
}

function GetTweakingCountString {
    return "$TweakCount tweaks available"
}

function PrintNewLine {
    param (
        [int]$Count
    )

    for ($i = 0; $i -lt $Count; $i += 1) {
        Write-Host
    }
}

function PrintLineWithTitle {
    param (
        [string]$Title,
        [string]$LineChar
    )

    $HalfOfTitleLength = [Math]::Floor($WindowSize.Width / 2 - ($Title.Length / 2))

    Write-Host (($LineChar * $HalfOfTitleLength) + $Title + ($LineChar * $HalfOfTitleLength))
}

function PrintLine {
    param (
        [string]$LineChar
    )

    Write-Host ($LineChar * $WindowSize.Width)
}

function GetComputerInfo {
    $ComputerInfoTemp = Get-ComputerInfo

    $ComputerInfo["User"] = $ComputerInfoTemp.WindowsRegisteredOwner
    $ComputerInfo["Computer-name"] = $ComputerInfoTemp.CsName
    $ComputerInfo["Computer"] = $ComputerInfoTemp.CsModel
    $ComputerInfo["Timezone"] = $ComputerInfoTemp.TimeZone
    $ComputerInfo["OS"] = $ComputerInfoTemp.WindowsProductName
    $ComputerInfo["Version"] = $ComputerInfoTemp.OsVersion
    $ComputerInfo["Arch"] = $ComputerInfoTemp.OsArchitecture
}

function PrintList {
    param (
        [array]$List,
        [int]$CountFrom
    )

    for ($i = 1; $i -le $List.Length; $i++) {
        Write-Host -ForegroundColor White "[$($i+$CountFrom)] $($List[$i-1])"
    }
}

function PrintHeader {
    $LongestLengthKey = ([array]$ComputerInfo.Keys | Measure-Object -Maximum -Property Length).Maximum
    $LongestLengthValue = ([array]$ComputerInfo.Values | Measure-Object -Maximum -Property Length).Maximum
    $CenterValue = [Math]::Floor(($LongestLengthKey + $LongestLengthValue + 3) / 2) # 3 means " : "
    $StatusLength = (GetTweakingCountString).Length + $ChangedStrings[$IsChanged].Length + 2 # +2 for whitespace

    PrintLineWithTitle -Title $Title -LineChar "-"

    PrintNewLine -Count 1

    # Printing numbers of computer information
    $ComputerInfo.GetEnumerator() | ForEach-Object {
        $Output = "{0, -$LongestLengthKey} : {1}" -f $_.Key, $_.Value

        Write-Host (
            " " * ($WindowSize.Width / 2 - $CenterValue) + $Output
        )
    }

    PrintNewLine -Count 1
    
    Write-Host -NoNewLine (" " * [Math]::Floor(($WindowSize.Width / 2 - ($StatusLength / 2)))) # Padding first for status
    Write-Host -NoNewLine -ForegroundColor White -BackgroundColor Blue (GetTweakingCountString)
    Write-Host -NoNewLine " " # Whitespace
    if ($IsChanged -eq $true) {
        Write-Host -NoNewline -ForegroundColor White -BackgroundColor Red $ChangedStrings[$true]
    } else {
        Write-Host -NoNewline -ForegroundColor White -BackgroundColor Green $ChangedStrings[$false]
    }

    PrintNewLine -Count 1
}

function PrintSelectionList {
    param (
        $DictionaryList
    )

    $CountList = 0

    foreach ($key in $DictionaryList.Keys) {
        $Selections = [array]$DictionaryList[$key].Keys

        PrintLineWithTitle -Title $key -LineChar "-"

        PrintList -List $Selections -CountFrom $CountList
        $CountList += $Selections.Length
    }
}

Write-Host -ForegroundColor Cyan "Welcome buddy!"

Write-Host -ForegroundColor White "Obtaining this computer informations.."
GetComputerInfo

$PrevContext = $Null
$Context = $Tweaks
[int]$UserChoice = $Null
$ActualSelection = $Null

while ($true) {
    Clear-Host

    if ($Context -eq $Tweaks) {
        PrintHeader
        PrintNewLine -Count 1
    }

    PrintSelectionList -DictionaryList $Context # Print tweaks list
    
    try {
        PrintNewLine -Count 1
        Write-Host -NoNewline -Foreground White "Your choice: "
        $UserChoice = Read-Host
    }
    catch {
        Write-Host "Mm, you just input non-integer right? i know it"
        Start-Sleep -Seconds 1
        continue
    }

    $Count = 0

    foreach ($selection in $Context.Keys) {
        $SelectionCount = $Context[$selection].Count

        if ($UserChoice -le ($SelectionCount + $Count)) {
            Write-Host "Pasti $($Context[$selection][$UserChoice-$Count])"
            $ActualSelection = $Context[$selection][$UserChoice-$Count]
            break
        }

        $Count += $SelectionCount
    }

    exit

    $PrevContext = $Context
    $Context = $ActualSelection
}