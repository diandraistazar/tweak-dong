# Obtain number of information regarding this machine

function Get-MachineInfo {
	$ComputerInfo = [ordered]@{}

	$ComputerInfo["User"] = $Env:USERNAME
	$ComputerInfo["Computer-name"] = $Env:COMPUTERNAME
	$ComputerInfo["Timezone"] = $(Get-TimeZone).DisplayName
	$ComputerInfo["OS"] = $(Get-WmiObject win32_operatingsystem).Name.Split("|")[0]
	$ComputerInfo["Version"] = $(Get-WmiObject win32_operatingsystem).Version
	$ComputerInfo["Arch"] = $Env:PROCESSOR_ARCHITECTURE

	return $ComputerInfo
}
