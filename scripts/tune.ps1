param([string]$Out)
$log = @()
foreach ($n in 'MSI_VoiceControl_Service', 'SymSilent') {
  try { Set-Service $n -StartupType Manual -EA Stop; Stop-Service $n -Force -EA SilentlyContinue; $log += "service $n -> Manual: " + (Get-Service $n).Status } catch { $log += "service $n FAIL: $($_.Exception.Message)" }
}
try { Get-ScheduledTask -TaskPath '\Ubisoft\' -EA Stop | Disable-ScheduledTask | Out-Null; $log += 'task Ubisoft update -> disabled' } catch { $log += "task FAIL: $($_.Exception.Message)" }
foreach ($p in 'C:\Windows\Temp', 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive', 'C:\ProgramData\Microsoft\Windows\WER\ReportQueue') {
  if (Test-Path $p) { Get-ChildItem $p -Force -EA SilentlyContinue | Remove-Item -Recurse -Force -EA SilentlyContinue; $log += "cleaned $p" }
}
$log | Out-File -Encoding utf8 $Out
