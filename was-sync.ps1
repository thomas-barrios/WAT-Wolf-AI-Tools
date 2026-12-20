# Compatibility stub: WAS was renamed WAT (2026-12-20). Old "WAS-*" scheduled tasks still call this file.
# On first run it re-registers every WAS-* task as WAT-* (same definition, was- paths -> wat-), drops the old one,
# then runs wat-sync.ps1. Delete this file once no machine has a WAS-* task left.
foreach ($t in Get-ScheduledTask -TaskName 'WAS-*' -ErrorAction SilentlyContinue) {
    $new = $t.TaskName -replace '^WAS-', 'WAT-'
    if (-not (Get-ScheduledTask -TaskName $new -ErrorAction SilentlyContinue)) {
        $xml = (Export-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath) -replace 'was-(sync|install-task|restart|lanes|launch)\.ps1', 'wat-$1.ps1' -replace 'WAS-Wolf-AI-Setup', 'WAT-Wolf-AI-Tools'
        Register-ScheduledTask -TaskName $new -Xml $xml | Out-Null
    }
    Unregister-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -Confirm:$false
}
& (Join-Path $PSScriptRoot 'wat-sync.ps1')
