If SetSystemTrue
	StartRun()
	UnSetsysproxy(Alltrim(Runstart))
	EndActLog()
EndIf
Try
	Use in proxyvpn
Catch
EndTry	
ClosedAll()
On Shutdown 
Release all
Clear events
