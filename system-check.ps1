Write-Host "=== System Check ==="
Write-Host ""
# Basic system information
$computername = $env:COMPUTERNAME
Write-Host "Computer Name: $computername"

$os = Get-CimInstance Win32_OperatingSystem
Write-Host "Windows Version: $($os.Caption)"

$uptime = (Get-Date) - $os.LastBootUpTime
Write-Host "UpTime: $($uptime.Days) days, $($uptime.Hours) hours"

Write-Host ""
Write-Host "--- Hardware ---"
# Hardware information
$computersystem = Get-CimInstance Win32_ComputerSystem
$totalRAM = [math]::Round($computersystem.TotalPhysicalMemory / 1GB, 2)
Write-Host "Total RAM: $totalRAM GB"
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$totalDisk = [math]::Round($disk.Size / 1GB, 2)
$freeDisk = [math]::Round($disk.Freespace / 1GB, 2)
Write-Host "Disk C: $freeDisk GB free of $totalDisk GB"
$cpu = Get-CimInstance Win32_Processor
Write-Host "CPU: $($cpu.name)"

Write-Host ""
Write-Host "--- Network ---"
# Network information and connectivity test
$ip = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike "169.254*" -and $_.InterfaceAlias -notlike "*Loopback*" } |
    Select-Object -First 1
Write-Host "IPv4 Address: $($ip.IPAddress)"
$gateway = (Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -ne $null } |
    Select-Object -First 1).IPv4DefaultGateway.Nexthop
Write-Host "Default Gateway: $gateway"
$dnsServers = Get-DnsClientServerAddress -AddressFamily IPv4 |
    Where-Object { $_.ServerAddresses.count -gt 0 } |
    Select-Object -ExpandProperty ServerAddresses -Unique
Write-Host "DNS Servers: $($dnsServers -join ', ')"
$internetTest = Test-Connection 8.8.8.8 -Count 1 -Quiet

if ($internetTest) {
    Write-Host "Internet Connectivity: OK"
}
else {
    Write-Host "Internet Connectivity: Failed"
}

Write-Host ""
Write-Host "=== Check Complete ==="