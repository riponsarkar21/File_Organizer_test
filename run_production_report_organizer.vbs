' ===========================
' VBScript to run Python GUI script silently
' ===========================

Dim objShell
Set objShell = CreateObject("WScript.Shell")

' Full path to your Python executable
pythonExe = "C:\Users\Packing\AppData\Local\Programs\Python\Python313\python.exe"

' Full path to your Python script
pythonScript = "C:\Users\Packing\Documents\ProductionOrganizer\production_report_organizer.py"

' Run the script silently (0 = hidden window, False = don't wait)
objShell.Run """" & pythonExe & """ """ & pythonScript & """", 0, False
