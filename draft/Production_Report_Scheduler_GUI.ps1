Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------- Configuration ----------
$LogFile = "$env:USERPROFILE\Documents\production_report_organizer_gui.log"

# ---------- Logging Function ----------
function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -Append -FilePath $LogFile
}

# ---------- File Moving Function ----------
function Move-Files {
    param(
        [Parameter(Mandatory=$true)][string]$Source,
        [Parameter(Mandatory=$true)][string]$Destination,
        [Parameter(Mandatory=$true)][datetime]$StartDate,
        [datetime]$EndDate = $(Get-Date)
    )

    if (-not (Test-Path $Source)) {
        [System.Windows.Forms.MessageBox]::Show("Source folder does not exist!","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    if (-not (Test-Path $Destination)) {
        New-Item -ItemType Directory -Path $Destination | Out-Null
    }

    $files = Get-ChildItem -Path $Source -File | Where-Object { $_.LastWriteTime -ge $StartDate -and $_.LastWriteTime -le $EndDate }
    $total = $files.Count
    if ($total -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("No files found in the selected date range.","Info",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }

    $ProgressForm = New-Object System.Windows.Forms.Form
    $ProgressForm.Text = "Moving Files..."
    $ProgressForm.Size = New-Object System.Drawing.Size(400,100)
    $ProgressForm.StartPosition = "CenterScreen"

    $ProgressBar = New-Object System.Windows.Forms.ProgressBar
    $ProgressBar.Minimum = 0
    $ProgressBar.Maximum = $total
    $ProgressBar.Value = 0
    $ProgressBar.Dock = 'Fill'
    $ProgressForm.Controls.Add($ProgressBar)
    $ProgressForm.Show()
    $ProgressForm.Refresh()

    $count = 0
    foreach ($file in $files) {
        try {
            Move-Item -Path $file.FullName -Destination (Join-Path $Destination $file.Name) -Force
            Write-Log "Moved: $($file.Name)"
        } catch {
            Write-Log "Failed: $($file.Name) - $($_.Exception.Message)"
        }
        $count++
        $ProgressBar.Value = $count
        $ProgressForm.Refresh()
    }

    $ProgressForm.Close()
    [System.Windows.Forms.MessageBox]::Show("Completed! Moved $count files.","Done",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Information)
    Write-Log "File move completed. Total moved: $count"
}

# ---------- GUI ----------
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Production Report Organizer"
$Form.Size = New-Object System.Drawing.Size(600,300)
$Form.StartPosition = "CenterScreen"

# Source folder
$LabelSource = New-Object System.Windows.Forms.Label
$LabelSource.Text = "Source Folder:"
$LabelSource.Location = New-Object System.Drawing.Point(10,20)
$LabelSource.AutoSize = $true
$Form.Controls.Add($LabelSource)

$TextBoxSource = New-Object System.Windows.Forms.TextBox
$TextBoxSource.Location = New-Object System.Drawing.Point(120,18)
$TextBoxSource.Size = New-Object System.Drawing.Size(350,20)
$Form.Controls.Add($TextBoxSource)

$ButtonBrowseSource = New-Object System.Windows.Forms.Button
$ButtonBrowseSource.Text = "Browse"
$ButtonBrowseSource.Location = New-Object System.Drawing.Point(480,16)
$ButtonBrowseSource.Add_Click({
    $folder = (New-Object System.Windows.Forms.FolderBrowserDialog)
    if ($folder.ShowDialog() -eq "OK") { $TextBoxSource.Text = $folder.SelectedPath }
})
$Form.Controls.Add($ButtonBrowseSource)

# Destination folder
$LabelDest = New-Object System.Windows.Forms.Label
$LabelDest.Text = "Destination Folder:"
$LabelDest.Location = New-Object System.Drawing.Point(10,60)
$LabelDest.AutoSize = $true
$Form.Controls.Add($LabelDest)

$TextBoxDest = New-Object System.Windows.Forms.TextBox
$TextBoxDest.Location = New-Object System.Drawing.Point(120,58)
$TextBoxDest.Size = New-Object System.Drawing.Size(350,20)
$Form.Controls.Add($TextBoxDest)

$ButtonBrowseDest = New-Object System.Windows.Forms.Button
$ButtonBrowseDest.Text = "Browse"
$ButtonBrowseDest.Location = New-Object System.Drawing.Point(480,56)
$ButtonBrowseDest.Add_Click({
    $folder = (New-Object System.Windows.Forms.FolderBrowserDialog)
    if ($folder.ShowDialog() -eq "OK") { $TextBoxDest.Text = $folder.SelectedPath }
})
$Form.Controls.Add($ButtonBrowseDest)

# Start Date
$LabelStart = New-Object System.Windows.Forms.Label
$LabelStart.Text = "Start Date:"
$LabelStart.Location = New-Object System.Drawing.Point(10,100)
$LabelStart.AutoSize = $true
$Form.Controls.Add($LabelStart)

$DatePickerStart = New-Object System.Windows.Forms.DateTimePicker
$DatePickerStart.Location = New-Object System.Drawing.Point(120,98)
$DatePickerStart.Format = 'Short'
$DatePickerStart.Value = Get-Date
$Form.Controls.Add($DatePickerStart)

# End Date
$LabelEnd = New-Object System.Windows.Forms.Label
$LabelEnd.Text = "End Date:"
$LabelEnd.Location = New-Object System.Drawing.Point(10,140)
$LabelEnd.AutoSize = $true
$Form.Controls.Add($LabelEnd)

$DatePickerEnd = New-Object System.Windows.Forms.DateTimePicker
$DatePickerEnd.Location = New-Object System.Drawing.Point(120,138)
$DatePickerEnd.Format = 'Short'
$DatePickerEnd.Value = Get-Date
$Form.Controls.Add($DatePickerEnd)

# Run Now Button
$ButtonRun = New-Object System.Windows.Forms.Button
$ButtonRun.Text = "Run Now"
$ButtonRun.Location = New-Object System.Drawing.Point(250,200)
$ButtonRun.Size = New-Object System.Drawing.Size(100,40)
$ButtonRun.Add_Click({
    if (-not $TextBoxSource.Text -or -not $TextBoxDest.Text) {
        [System.Windows.Forms.MessageBox]::Show("Please select Source and Destination folders.","Error",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    Move-Files -Source $TextBoxSource.Text -Destination $TextBoxDest.Text -StartDate $DatePickerStart.Value -EndDate $DatePickerEnd.Value
})
$Form.Controls.Add($ButtonRun)

# Show Form
$Form.Add_Shown({$Form.Activate()})
[void]$Form.ShowDialog()
