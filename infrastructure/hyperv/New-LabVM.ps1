$ErrorActionPreference = "Stop"

# Configuration

$vmName = "devops-server-01"
$cpuCount = 4
$memory = 4GB
$diskSize = 80GB
$generation = 2
$vmPath = "D:\DevOps\VMs"
$isoPath = "D:\DevOps\ISO\ubuntu-24.04.5-live-server-amd64.iso"
$switchName = "DevOps-External"
$vhdPath = Join-Path $vmPath "$vmName.vhdx"

# Prerequisites validation

if (-not (Test-Path -Path $isoPath -PathType Leaf))
{
    throw "ISO file not found: $isoPath"
}

if (-not (Test-Path -Path $vmPath -PathType Container))
{
    Write-Host "Creating directory: $vmPath"
	New-Item -ItemType Directory -Path $vmPath | Out-Null
}

if (Get-VM -Name $vmName -ErrorAction SilentlyContinue)
{
    throw "Virtual machine '$vmName' already exists."
}

if (-not (Get-VMSwitch -Name $switchName -ErrorAction SilentlyContinue))
{
    throw "Virtual switch '$switchName' not found."
}

if (Test-Path $vhdPath)
{
    throw "Virtual disk '$vhdPath' already exists."
}


# Create the VM

try
{
    New-VM `
    	-Name $vmName `
    	-MemoryStartupBytes $memory `
    	-Generation $generation `
		-Path $vmPath `
    	-NewVHDPath $vhdPath `
    	-NewVHDSizeBytes $diskSize `
    	-SwitchName $switchName

	Set-VMProcessor -VMName $vmName -Count $cpuCount
	Add-VMDvdDrive -VMName $vmName -Path $isoPath
	Set-VMFirmware `
		-VMName $vmName `
		-EnableSecureBoot On `
		-SecureBootTemplate "MicrosoftUEFICertificateAuthority"	
	$dvd = Get-VMDvdDrive -VMName $vmName
	Set-VMFirmware -VMName $vmName -FirstBootDevice $dvd
	Start-VM -Name $vmName
}
catch
{
	Write-Host "Failed to provision VM '$vmName': $_" -ForegroundColor Red
    throw
}