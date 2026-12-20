# Registers the "WAT-Claude-Sync" scheduled task for the current user:
# every hour + at logon. Runs only while the user is logged on (no stored password).
# -OffsetMinutes staggers machines so they don't push at the same time (note5 = 5, dcs4 = 35).
param([int]$OffsetMinutes = 5)
$script = Join-Path $env:USERPROFILE '.claude\wat-sync.ps1'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$t1 = New-ScheduledTaskTrigger -Once -At (Get-Date).Date.AddMinutes($OffsetMinutes) -RepetitionInterval (New-TimeSpan -Hours 1)
$t2 = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'WAT-Claude-Sync' -Action $action -Trigger $t1,$t2 -Principal $principal -Settings $settings -Description 'Sync ~/.claude with github.com/thomas-barrios/WAT-Wolf-AI-Tools' -Force | Out-Null
Get-ScheduledTask -TaskName 'WAT-Claude-Sync' | Select-Object TaskName, State
