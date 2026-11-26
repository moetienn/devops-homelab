$ErrorActionPreference = "Stop"

# Configuration

$switchName = "DevOps-External"
$adapterName = "Ethernet"

$switch = Get-VMSwitch -Name $switchName -ErrorAction SilentlyContinue
$adapter = Get-NetAdapter -Name $adapterName -ErrorAction SilentlyContinue

# validate physical adapter exists

if (-not $adapter)
{
	throw "Physical network adapter '$adapterName' not found."
}

# validate existing switch

if ($switch)
{
    if ($switch.SwitchType -ne "External" -or
        $switch.NetAdapterInterfaceDescription -ne $adapter.InterfaceDescription -or
        $switch.AllowManagementOS -ne $true)
    {
        throw "A virtual switch named '$switchName' already exists but is not configured correctly."
    }
    else
    {
        Write-Host "Virtual switch '$switchName' already exists and is configured correctly."
        return
    }
}

# Create the virtual switch

try 
{
	New-VMSwitch `
		-Name $switchName `
		-NetAdapterName $adapterName `
		-AllowManagementOS $true
}
catch
{
    Write-Host "Failed to provision switch '$switchName': $_" -ForegroundColor Red
    throw
}