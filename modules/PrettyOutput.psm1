# Write with pretty output and its helpers

Import-Module -Name $PSScriptRoot\Console -Force

$Levels = @{
	# level = {color, string}
	"Info" = @("White", "[INFO]")
	"Success" = @("Green", "[SUCC]")
	"Warning" = @("Yellow", "[WARN]")
	"Error" = @("Red", "[ERRO]")
}

function Write-Script {
	param (
		[string]$ForegroundColor = $Null,
		[string]$BackgroundColor = $Null,
		[switch]$NoNewLine,
		[ValidateSet("Info", "Success", "Warning", "Error")][string]$Level,
		$String
	)

	$LevelSelected = $Null
	
	if ($Level) {
		$LevelSelected = $Levels[$Level]
		
		Write-Host -NoNewLine -ForegroundColor $LevelSelected[0] $($LevelSelected[1] + " ")
	}

	$StringExpression = "Write-Host"

	if ($ForegroundColor) {
		$StringExpression += " -ForegroundColor " + $ForegroundColor
	}
	elseif ($LevelSelected) {
		$StringExpression += " -ForegroundColor " + $LevelSelected[0]
	}

	if ($BackgroundColor) {
		$StringExpression += " -BackgroundColor " + $BackgroundColor
	}

	if ($NoNewLine) {
		$StringExpression += " -NoNewLine"
	}

	$StringExpression += " '" + $String + "'"
	Invoke-Expression $StringExpression
}

function Write-NewLine {
    param (
        [int]$Count
    )

    for ($i = 0; $i -lt $Count; $i += 1) {
		Write-Script -String ""
    }
}

function Write-Line {
    param (
        [string]$LineChar
    )

	$WindowSize = Get-WindowSize
    Write-Script -ForegroundColor White -String ($LineChar * $WindowSize.Width)
}

function Write-LineWithTitle {
    param (
        [string]$Title,
        [string]$LineChar
    )
	
	$WindowSize = Get-WindowSize
    $HalfOfTitleLength = [Math]::Floor($WindowSize.Width / 2 - ($Title.Length / 2))

    Write-Script -ForegroundColor White -String (($LineChar * $HalfOfTitleLength) + $Title + ($LineChar * $HalfOfTitleLength))
}

function Write-SelectionList {
    param (
        $DictionaryList
    )

	if ($DictionaryList.Count -lt 1) {
		Write-Script -ForegroundColor White -String "Nothing :3..."
		return
	}

    $CountList = 0
    foreach ($Key in $DictionaryList.Keys) {
        $Keys = [array]$DictionaryList[$Key].Keys
		
        Write-LineWithTitle -Title $Key -LineChar "-"
		if ($Keys.Count -gt 0) {
        	Write-List -List $Keys -CountFrom $CountList
		}
		else {
			Write-Script -ForegroundColor White -String "Nothing :3..."
		}
        
		$CountList += $Keys.Length
    }
	Write-Line -LineChar "-"
}

function Write-List {
    param (
        [array]$List,
        [int]$CountFrom
    )

    for ($i = 1; $i -le $List.Length; $i++) {
        Write-Script -ForegroundColor White -String "[$($i+$CountFrom)] $($List[$i-1])"
    }
}

function Write-ScriptHeader {
	param (
		[int]$TweakCount,
		$ComputerInfo
	)
	
	$WindowSize = Get-WindowSize
	$TweakCountString = "$($TweakCount) tweaks available"
    $LongestLengthKey = ([array]$ComputerInfo.Keys | Measure-Object -Maximum -Property Length).Maximum
    $LongestLengthValue = ([array]$ComputerInfo.Values | Measure-Object -Maximum -Property Length).Maximum
    $CenterValue = [Math]::Floor(($LongestLengthKey + $LongestLengthValue + 3) / 2) # 3 means " : "
    $StatusLength = $TweakCountString.Length

    Write-LineWithTitle -Title $Title -LineChar "-"

    Write-NewLine -Count 1

    # Printing numbers of computer information
    $ComputerInfo.GetEnumerator() | ForEach-Object {
        $Output = "{0, -$LongestLengthKey} : {1}" -f $_.Key, $_.Value

        Write-Script -String $(
            " " * ($WindowSize.Width / 2 - $CenterValue) + $Output
        )
    }

    Write-NewLine -Count 1
    
    Write-Script -NoNewLine -String $(" " * [Math]::Floor(($WindowSize.Width / 2 - ($StatusLength / 2)))) # Padding first for status
    Write-Script -NoNewLine -ForegroundColor White -BackgroundColor Blue -String $TweakCountString
    Write-Script -NoNewLine -String " " # Whitespace

    Write-NewLine -Count 1
}
