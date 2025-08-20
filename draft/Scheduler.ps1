# Production Report Organizer PowerShell Scheduler
# Run this script as Administrator to set up daily automation

param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$RunNow
)

$TaskName = "Production Report Organizer"
$ScriptPath = Join-Path $PSScriptRoot "production_report_organizer.py"
$LogPath = "$env:USERPROFILE\Documents\production_report_organizer.log"

function Install-Task {
    Write-Host "Installing Production Report Organizer Task..." -ForegroundColor Green
    
    # Check if Python is installed
    try {
        $pythonVersion = python --version 2>&1
        Write-Host "✓ Python found: $pythonVersion" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ Python not found. Please install Python first." -ForegroundColor Red
        return
    }
    
    # Check if script exists
    if (-not (Test-Path $ScriptPath)) {
        Write-Host "✗ Python script not found at: $ScriptPath" -ForegroundColor Red
        Write-Host "Please ensure 'production_report_organizer.py' is in the same folder as this script." -ForegroundColor Yellow
        return
    }
    
    try {
        # Create the scheduled task action
        $Action = New-ScheduledTaskAction -Execute "python" -Argument "`"$ScriptPath`"" -WorkingDirectory $PSScriptRoot
        
        # Create the trigger (daily at 8:00 AM)
        $Trigger = New-ScheduledTaskTrigger -Daily -At 8:00AM
        
        # Create task settings
        $Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        
        # Create the principal (run with highest privileges)
        $Principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
        
        # Register the task
        Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Settings $Settings -Principal $Principal -Force | Out-Null
        
        Write-Host "✓ Task '$TaskName' created successfully!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Task Details:" -ForegroundColor Cyan
        Write-Host "- Runs daily at 8:00 AM" -ForegroundColor White
        Write-Host "- Script: $ScriptPath" -ForegroundColor White
        Write-Host "- Log file: $LogPath" -ForegroundColor White
        Write-Host ""
        Write-Host "Management Commands:" -ForegroundColor Cyan
        Write-Host "- View status: .\scheduler.ps1 -Status" -ForegroundColor White
        Write-Host "- Run now: .\scheduler.ps1 -RunNow" -ForegroundColor White
        Write-Host "- Uninstall: .\scheduler.ps1 -Uninstall" -ForegroundColor White
        
    }
    catch {
        Write-Host "✗ Failed to create scheduled task: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Uninstall-Task {
    Write-Host "Uninstalling Production Report Organizer Task..." -ForegroundColor Yellow
    
    try {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        Write-Host "✓ Task '$TaskName' removed successfully!" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ Failed to remove task: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Get-TaskStatus {
    try {
        $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction Stop
        $taskInfo = Get-ScheduledTaskInfo -TaskName $TaskName
        
        Write-Host "Task Status for '$TaskName':" -ForegroundColor Cyan
        Write-Host "- State: $($task.State)" -ForegroundColor White
        Write-Host "- Last Run: $($taskInfo.LastRunTime)" -ForegroundColor White
        Write-Host "- Last Result: $($taskInfo.LastTaskResult)" -ForegroundColor White
        Write-Host "- Next Run: $($taskInfo.NextRunTime)" -ForegroundColor White
        
        if (Test-Path $LogPath) {
            Write-Host ""
            Write-Host "Recent Log Entries:" -ForegroundColor Cyan
            Get-Content $LogPath -Tail 10 | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
        }
    }
    catch {
        Write-Host "✗ Task '$TaskName' not found or error occurred: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Start-TaskNow {
    Write-Host "Running Production Report Organizer now..." -ForegroundColor Green
    
    try {
        Start-ScheduledTask -TaskName $TaskName
        Write-Host "✓ Task started successfully!" -ForegroundColor Green
        Write-Host "Check the log file for results: $LogPath" -ForegroundColor Yellow
    }
    catch {
        Write-Host "✗ Failed to start task: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Show-Help {
    Write-Host ""
    Write-Host "Production Report Organizer Scheduler" -ForegroundColor Cyan
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor Green
    Write-Host "  .\scheduler.ps1 -Install      # Install the daily task"
    Write-Host "  .\scheduler.ps1 -Uninstall    # Remove the task"
    Write-Host "  .\scheduler.ps1 -Status       # Check task status"
    Write-Host "  .\scheduler.ps1 -RunNow       # Run the organizer immediately"
    Write-Host ""
    Write-Host "Note: Run as Administrator for best results" -ForegroundColor Yellow
}

# Main execution
if ($Install) {
    Install-Task
}
elseif ($Uninstall) {
    Uninstall-Task
}
elseif ($Status) {
    Get-TaskStatus
}
elseif ($RunNow) {
    Start-TaskNow
}
else {
    Show-Help
}