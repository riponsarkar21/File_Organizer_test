Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ------------------------------------------
# CONFIG
# ------------------------------------------
$LogFile = "$env:USERPROFILE\Documents\Production_Report_Scheduler.log"

# Helper: log message
function Write-Log {
    param([string]$Message)
    $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "$time - $Message"
    Add-Content -Path $LogFile -Value $line
    # Update log viewer in GUI if exists
    if ($Global:LogBox) { $Global:LogBox.AppendText("$line`r`n") }
}

# ------------------------------------------
# FUNCTION: Move Files
# ------------------------------------------
function Move-Files {
    param(
        [string]$Source,
        [string]$Destination,
        [string]$BackupFolder,
        [string]$Filter = "*.*",
        [datetime]$StartDate = $null,
        [datetime]$EndDate = $null
    )

    if (-not (Test-Path $Source)) {
        Write-Log "Source folder does not exist: $Source"
        [System.Windows.Forms.MessageBox]::Show("Source folder does not exist!","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }

    if (-not (Test-Path $Destination)) { New-Item -ItemType Directory -Path $Destination | Out-Null }
    if ($BackupFolder -and -not (Test-Path $BackupFolder)) { New-Item -ItemType Directory -Path $BackupFolder | Out-Null }

    $files = Get-ChildItem -Path $Source -File -Filter $Filter
    $total = $files.Count
    $counter = 0

    foreach ($file in $files) {
        # Date filter
        if ($StartDate -and $file.LastWriteTime -lt $StartDate) { continue }
        if ($EndDate -and $file.LastWriteTime -gt $EndDate) { continue }

        # Create month-year folder
        $monthYear = $file.LastWriteTime.ToString("MMM yyyy")
        $targetFolder = Join-Path $Destination $monthYear
        if (-not (Test-Path $targetFolder)) { New-Item -ItemType Directory -Path $targetFolder | Out-Null }

        # Backup if set
        if ($BackupFolder) {
            Copy-Item -Path $file.FullName -Destination $BackupFolder -Force
        }

        # Move file
        try {
            Move-Item -Path $file.FullName -Destination $targetFolder -Force
            Write-Log "Moved: $($file.Name) → $monthYear"
        } catch {
            Write-Log "Error moving $($file.Name): $_"
        }

        # Update progress bar
        $counter++
        $progress = [int](($counter / $total) * 100)
        $Global:ProgressBar.Value = $progress
    }

    Write-Log "File organization complete. Total files processed: $total"
    [System.Windows.Forms.MessageBox]::Show("File organization complete!","Done",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information)
}

# ------------------------------------------
# FUNCTION: Set Scheduled Task
# ------------------------------------------
function Set-Schedule {
    param(
        [string]$ScriptPath,
        [string]$Frequency, # Daily, Weekly, Monthly
        [string]$Time
    )

    $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$ScriptPath`" -RunNow"
    switch ($Frequency) {
        "Daily"   { $Trigger = New-ScheduledTaskTrigger -Daily -At $Time }
        "Weekly"  { $Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At $Time } # default Mon
        "Monthly" { $Trigger = New-ScheduledTaskTrigger -Monthly -DaysOfMonth 1 -At $Time } # 1st day
    }
    $Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -StartWhenAvailable
    $Principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
    try {
        Register-ScheduledTask -TaskName "Production Report Organizer" -Action $Action -Trigger $Trigger -Settings $Settings -Principal $Principal -Force
        Write-Log "Scheduled task set: $Frequency at $Time"
        [System.Windows.Forms.MessageBox]::Show("Scheduled task set successfully!","Schedule",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information)
    } catch {
        Write-Log "Error setting schedule: $_"
        [System.Windows.Forms.MessageBox]::Show("Failed to set schedule.","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error)
    }
}

# ------------------------------------------
# GUI
# ------------------------------------------
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Production Report Organizer"
$Form.Size = New-Object System.Drawing.Size(800,600)
$Form.StartPosition = "CenterScreen"

# Source Folder
$LabelSource = New-Object System.Windows.Forms.Label
$LabelSource.Text = "Source Folder:"
$LabelSource.Location = New-Object System.Drawing.Point(10,20)
$LabelSource.Size = New-Object System.Drawing.Size(100,20)
$Form.Controls.Add($LabelSource)

$TextBoxSource = New-Object System.Windows.Forms.TextBox
$TextBoxSource.Location = New-Object System.Drawing.Point(120,20)
$TextBoxSource.Size = New-Object System.Drawing.Size(500,20)
$Form.Controls.Add($TextBoxSource)

$BtnBrowseSource = New-Object System.Windows.Forms.Button
$BtnBrowseSource.Text = "Browse"
$BtnBrowseSource.Location = New-Object System.Drawing.Point(630,18)
$BtnBrowseSource.Add_Click({
    $f = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($f.ShowDialog() -eq "OK") { $TextBoxSource.Text = $f.SelectedPath }
})
$Form.Controls.Add($BtnBrowseSource)

# Destination Folder
$LabelDest = New-Object System.Windows.Forms.Label
$LabelDest.Text = "Destination Folder:"
$LabelDest.Location = New-Object System.Drawing.Point(10,60)
$LabelDest.Size = New-Object System.Drawing.Size(120,20)
$Form.Controls.Add($LabelDest)

$TextBoxDest = New-Object System.Windows.Forms.TextBox
$TextBoxDest.Location = New-Object System.Drawing.Point(140,60)
$TextBoxDest.Size = New-Object System.Drawing.Size(480,20)
$Form.Controls.Add($TextBoxDest)

$BtnBrowseDest = New-Object System.Windows.Forms.Button
$BtnBrowseDest.Text = "Browse"
$BtnBrowseDest.Location = New-Object System.Drawing.Point(630,58)
$BtnBrowseDest.Add_Click({
    $f = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($f.ShowDialog() -eq "OK") { $TextBoxDest.Text = $f.SelectedPath }
})
$Form.Controls.Add($BtnBrowseDest)

# Backup Folder
$LabelBackup = New-Object System.Windows.Forms.Label
$LabelBackup.Text = "Backup Folder (Optional):"
$LabelBackup.Location = New-Object System.Drawing.Point(10,100)
$LabelBackup.Size = New-Object System.Drawing.Size(150,20)
$Form.Controls.Add($LabelBackup)

$TextBoxBackup = New-Object System.Windows.Forms.TextBox
$TextBoxBackup.Location = New-Object System.Drawing.Point(170,100)
$TextBoxBackup.Size = New-Object System.Drawing.Size(450,20)
$Form.Controls.Add($TextBoxBackup)

$BtnBrowseBackup = New-Object System.Windows.Forms.Button
$BtnBrowseBackup.Text = "Browse"
$BtnBrowseBackup.Location = New-Object System.Drawing.Point(630,98)
$BtnBrowseBackup.Add_Click({
    $f = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($f.ShowDialog() -eq "OK") { $TextBoxBackup.Text = $f.SelectedPath }
})
$Form.Controls.Add($BtnBrowseBackup)

# Progress Bar
$Global:ProgressBar = New-Object System.Windows.Forms.ProgressBar
$Global:ProgressBar.Location = New-Object System.Drawing.Point(10,140)
$Global:ProgressBar.Size = New-Object System.Drawing.Size(760,20)
$Global:ProgressBar.Minimum = 0
$Global:ProgressBar.Maximum = 100
$Form.Controls.Add($Global:ProgressBar)

# Run Now Button
$BtnRunNow = New-Object System.Windows.Forms.Button
$BtnRunNow.Text = "Run Now"
$BtnRunNow.Location = New-Object System.Drawing.Point(10,180)
$BtnRunNow.Size = New-Object System.Drawing.Size(100,30)
$BtnRunNow.Add_Click({
    Move-Files -Source $TextBoxSource.Text -Destination $TextBoxDest.Text -BackupFolder $TextBoxBackup.Text
})
$Form.Controls.Add($BtnRunNow)

# Schedule Controls
$LabelSchedule = New-Object System.Windows.Forms.Label
$LabelSchedule.Text = "Schedule Frequency:"
$LabelSchedule.Location = New-Object System.Drawing.Point(10,230)
$LabelSchedule.Size = New-Object System.Drawing.Size(130,20)
$Form.Controls.Add($LabelSchedule)

$ComboSchedule = New-Object System.Windows.Forms.ComboBox
$ComboSchedule.Location = New-Object System.Drawing.Point(150,230)
$ComboSchedule.Size = New-Object System.Drawing.Size(100,20)
$ComboSchedule.Items.AddRange(@("Daily","Weekly","Monthly"))
$ComboSchedule.SelectedIndex = 0
$Form.Controls.Add($ComboSchedule)

$LabelTime = New-Object System.Windows.Forms.Label
$LabelTime.Text = "Time (HH:mm):"
$LabelTime.Location = New-Object System.Drawing.Point(270,230)
$LabelTime.Size = New-Object System.Drawing.Size(80,20)
$Form.Controls.Add($LabelTime)

$TextBoxTime = New-Object System.Windows.Forms.TextBox
$TextBoxTime.Location = New-Object System.Drawing.Point(360,230)
$TextBoxTime.Size = New-Object System.Drawing.Size(60,20)
$TextBoxTime.Text = "08:00"
$Form.Controls.Add($TextBoxTime)

$BtnSetSchedule = New-Object System.Windows.Forms.Button
$BtnSetSchedule.Text = "Set Schedule"
$BtnSetSchedule.Location = New-Object System.Drawing.Point(440,225)
$BtnSetSchedule.Size = New-Object System.Drawing.Size(100,30)
$BtnSetSchedule.Add_Click({
    $scriptPath = $MyInvocation.MyCommand.Definition
    Set-Schedule -ScriptPath $scriptPath -Frequency $ComboSchedule.Text -Time $TextBoxTime.Text
})
$Form.Controls.Add($BtnSetSchedule)

# Log Viewer
$Global:LogBox = New-Object System.Windows.Forms.TextBox
$Global:LogBox.Location = New-Object System.Drawing.Point(10,280)
$Global:LogBox.Size = New-Object System.Drawing.Size(760,270)
$Global:LogBox.Multiline = $true
$Global:LogBox.ScrollBars = "Vertical"
$Global:LogBox.ReadOnly = $true
$Form.Controls.Add($Global:LogBox)

# Load existing log
if (Test-Path $LogFile) {
    $Global:LogBox.Text = Get-Content $LogFile -Raw
}

# Run the GUI
[void]$Form.ShowDialog()
