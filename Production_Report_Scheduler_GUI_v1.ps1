# Production_Report_Scheduler_GUI.ps1
# A GUI tool to schedule moving production reports

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# =======================
# Global Variables
# =======================
$global:SourceFolder = ""
$global:DestinationFolder = ""
$global:ScheduledTime = $null
$global:Timer = $null

# =======================
# Functions
# =======================

function Select-Folder {
    param([string]$Target)

    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($dialog.ShowDialog() -eq "OK") {
        if ($Target -eq "Source") {
            $global:SourceFolder = $dialog.SelectedPath
            $txtSource.Text = $global:SourceFolder
        } else {
            $global:DestinationFolder = $dialog.SelectedPath
            $txtDestination.Text = $global:DestinationFolder
        }
    }
}

function Start-Schedule {
    if (-not $global:SourceFolder -or -not $global:DestinationFolder) {
        [System.Windows.Forms.MessageBox]::Show("Please select both source and destination folders.")
        return
    }

    try {
        $time = [DateTime]::ParseExact($txtTime.Text, "HH:mm", $null)
        $global:ScheduledTime = $time
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Invalid time format. Please use HH:mm (24-hour).")
        return
    }

    if ($global:Timer) {
        $global:Timer.Stop()
        $global:Timer.Dispose()
    }

    $global:Timer = New-Object System.Windows.Forms.Timer
    $global:Timer.Interval = 60000  # Check every 1 minute
    $global:Timer.Add_Tick({
        $now = Get-Date
        if ($now.Hour -eq $global:ScheduledTime.Hour -and $now.Minute -eq $global:ScheduledTime.Minute) {
            Move-Reports
        }
    })
    $global:Timer.Start()

    [System.Windows.Forms.MessageBox]::Show("Schedule set for $($global:ScheduledTime.ToShortTimeString()).")
}

function Move-Reports {
    try {
        $files = Get-ChildItem -Path $global:SourceFolder -File
        foreach ($file in $files) {
            $destPath = Join-Path $global:DestinationFolder $file.Name
            Move-Item -Path $file.FullName -Destination $destPath -Force
        }
        [System.Windows.Forms.MessageBox]::Show("Reports moved successfully.")
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Error moving files: $_")
    }
}

# =======================
# GUI Design
# =======================
$form = New-Object System.Windows.Forms.Form
$form.Text = "Production Report Scheduler"
$form.Size = New-Object System.Drawing.Size(500,300)
$form.StartPosition = "CenterScreen"

# Source Folder
$lblSource = New-Object System.Windows.Forms.Label
$lblSource.Text = "Source Folder:"
$lblSource.Location = New-Object System.Drawing.Point(20,20)
$form.Controls.Add($lblSource)

$txtSource = New-Object System.Windows.Forms.TextBox
$txtSource.Location = New-Object System.Drawing.Point(120,20)
$txtSource.Width = 250
$form.Controls.Add($txtSource)

$btnSource = New-Object System.Windows.Forms.Button
$btnSource.Text = "Browse"
$btnSource.Location = New-Object System.Drawing.Point(380,20)
$btnSource.Add_Click({ Select-Folder -Target "Source" })
$form.Controls.Add($btnSource)

# Destination Folder
$lblDestination = New-Object System.Windows.Forms.Label
$lblDestination.Text = "Destination Folder:"
$lblDestination.Location = New-Object System.Drawing.Point(20,70)
$form.Controls.Add($lblDestination)

$txtDestination = New-Object System.Windows.Forms.TextBox
$txtDestination.Location = New-Object System.Drawing.Point(120,70)
$txtDestination.Width = 250
$form.Controls.Add($txtDestination)

$btnDestination = New-Object System.Windows.Forms.Button
$btnDestination.Text = "Browse"
$btnDestination.Location = New-Object System.Drawing.Point(380,70)
$btnDestination.Add_Click({ Select-Folder -Target "Destination" })
$form.Controls.Add($btnDestination)

# Schedule Time
$lblTime = New-Object System.Windows.Forms.Label
$lblTime.Text = "Schedule Time (HH:mm):"
$lblTime.Location = New-Object System.Drawing.Point(20,120)
$form.Controls.Add($lblTime)

$txtTime = New-Object System.Windows.Forms.TextBox
$txtTime.Location = New-Object System.Drawing.Point(180,120)
$txtTime.Width = 100
$form.Controls.Add($txtTime)

# Start Button
$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = "Set Schedule"
$btnStart.Location = New-Object System.Drawing.Point(200,170)
$btnStart.Add_Click({ Start-Schedule })
$form.Controls.Add($btnStart)

# Run GUI
[void]$form.ShowDialog()
