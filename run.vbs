Set objShell = CreateObject("WScript.Shell")
objShell.Run "powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""C:\Users\Packing\Documents\ProductionOrganizer\Production_Report_Scheduler_GUI_v2.ps1""", 0, False
