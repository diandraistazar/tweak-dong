# Regarding console script

$PrevTitle = $Null

function Set-Title {
	param (
		[parameter(Mandatory = $True)][string]$Title
	)
	
	$PrevTitle = $host.UI.RawUI.WindowTitle
	$host.UI.RawUI.WindowTitle = $Title
}

function Set-PrevTitle {
	$host.UI.RawUI.WindowTitle = $PrevTitle
}

function Get-WindowSize {
	return $host.UI.RawUI.WindowSize
}
