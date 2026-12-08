# Выключает энергосбережение активной кабельной сетевой карты и раздачу обновлений Windows другим ПК.
# Запуск от администратора: powershell -File net.ps1 -Out C:\путь\net.log [-Adapter 'Ethernet']
param([string]$Out = "$PSScriptRoot\net.log", [string]$Adapter)
$log = @()
if (-not $Adapter) {
  $Adapter = (Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.PhysicalMediaType -match '802.3' } | Select-Object -First 1).Name
}
if (-not $Adapter) { $log += 'нет активной кабельной сетевой карты, пропускаю' }
else {
  $log += "adapter: $Adapter"
  Get-NetAdapterAdvancedProperty -Name $Adapter | ForEach-Object { $log += "  before: $($_.DisplayName) = $($_.DisplayValue)" }
  foreach ($p in 'Energy-Efficient Ethernet', 'Green Ethernet', 'Power Saving Mode', 'Interrupt Moderation') {
    try { Set-NetAdapterAdvancedProperty -Name $Adapter -DisplayName $p -DisplayValue 'Disabled' -NoRestart -EA Stop; $log += "set $p = Disabled" } catch { $log += "skip $p : $($_.Exception.Message)" }
  }
  try { Disable-NetAdapterPowerManagement -Name $Adapter -NoRestart -EA Stop; $log += 'power management off' } catch { $log += "pm skip: $($_.Exception.Message)" }
  Restart-NetAdapter -Name $Adapter
}
# Delivery Optimization: обновления только с серверов Microsoft, не раздавать другим ПК
$k = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization'
New-Item $k -Force | Out-Null
Set-ItemProperty $k DODownloadMode 0 -Type DWord
$log += 'DeliveryOptimization DODownloadMode=0'
$log += "откат: Set-NetAdapterAdvancedProperty -DisplayValue Enabled; Remove-ItemProperty $k DODownloadMode"
$log | Out-File -Encoding utf8 $Out
