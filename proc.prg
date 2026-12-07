*proc
FUNCTION mListApp  
	Lparameters NameApp
	Declare Integer CreateToolhelp32Snapshot In WIN32API Integer dwFlags, Integer th32ProcessID
	Declare Integer Process32First In WIN32API Integer lhSnapshot, String lppe
	Declare Integer Process32Next  In WIN32API Integer lhSnapshot, String lppe
	Declare Integer CloseHandle    In Kernel32 Integer hObject
	Local lnRetCode, lppe, lhSnapshot, Kol1, lppee1
	Kol1=0
	NameApp=Upper(NameApp)
	lppe=Chr(44)+Chr(1)+Replicate(Chr(0),298)
	lhSnapshot=CreateToolhelp32Snapshot(2,0)
	lnRetCode=Process32First(lhSnapshot,@lppe)
	Do While lnRetCode<>0
		lppee1=Upper(Substr(lppe,37,256))
		If At(NameApp,lppee1)>0
			Kol1=Kol1+1
		Endif
		lnRetCode=Process32Next(lhSnapshot,@lppe)
	Enddo
	CloseHandle(lhSnapshot)
	Clear Dlls
	Return Kol1
EndFunc
****************************************
Procedure ClosedExe
	Lparameters pFile
	 oWMI = Getobject('winmgmts://')
	 cQuery = "select * from win32_process where name='"+pFile+"'"
	 oResult = oWMI.ExecQuery(cQuery)
	 For Each oProcess In oResult
	 	oProcess.Terminate(0)
	 Next
	 Release oResult,oWMI
EndProc
****************************************
Procedure ClosedAllExe
Lparameters lexename
	li=0
	Do while mListApp(m->lexename)>0 .and. li<10
		If li#0
			Wait WINDOW "" timeout 1
			If mListApp(m->lexename)>0
				ClosedExe(m->lexename)
			EndIf	
		Else
			ClosedExe(m->lexename)
		EndIf	
		li=li+1
	EndDo
EndProc
****************************************
Procedure ClosedAll
	ClosedAllExe(PNameOpera)
	ClosedAllExe(PNameHola)
	ClosedAllExe(PNameUsque)
	ClosedAllExe(PNameUltraSurf)
	ClosedAllExe(PNameTor)
EndProc
****************************************
Function httping
Lparameters lexename
Local lpf,lcPing,lfile
	lfile=[https://www.google.com/images/branding/googlelogo/1x/googlelogo_color_272x92dp.png]
	lpf=k_drive+"wping.txt"
	SafeDel(lpf)
	If lexename=m->PNameTor .or. (lexename=m->PNameUsque .and. UsquePortType#"1")
		px.Run([curl --socks5-hostname ]+m->Socks5Adr+[ -L -o wping.txt ]+lfile,DebugMode,1)
	Else
		px.Run([curl -x ]+m->HttpAdr+[ -L -o wping.txt ]+lfile,DebugMode,1)
	EndIf
	llping=FileSize(lpf)>0
	SafeDel(lpf)
	Return llPing
EndFunc
****************************************
Function WaitExe
	Lparameters lexename
	Local li
	li=0
	Do while li<6
		stray.TipText="(*) Proxy poll (waiting "+Alltrim(Str(li+1))+" from 5)..."
		WriteActLog(stray.TipText)
		If mListApp(lexename)=0 
			Wait WINDOW "" TIMEOUT 1
		Else			
			stray.TipText="(*) Proxy pinging (1 from 3)..."
			WriteActLog(stray.TipText)
			Wait WINDOW "" TIMEOUT 1
			If httping(lexename)
				Exit
			Else
				stray.TipText="(*) Proxy pinging (2 from 3)..."
				WriteActLog(stray.TipText)
				Wait WINDOW "" TIMEOUT 3
				If httping(lexename)
					Exit
				Else
					stray.TipText="(*) Proxy pinging (3 from 3)..."
					WriteActLog(stray.TipText)
					Wait WINDOW "" TIMEOUT 5 
					If httping(lexename)
						Exit
					Else
						li=5
					EndIf
				EndIf
			EndIf 	
		EndIf
		li=li+1 
	EndDo	
	Return li
EndFunc
****************************************
Procedure NotRsp
	Lparameters lmsg
	stray.TipText="(-) "+lmsg+" is not responding..."
	WriteActLog(stray.TipText+Chr(13)+Chr(10))
	Wait WINDOW "" TIMEOUT 2
EndProc
****************************************
Function FromCache
	Lparameters ltproxy,ltcountry
	Local lret,lfound
	Store .f. to lret,lfound
	If ltproxy$"O,H,U"
		Select proxyvpn
		Locate for tp=ltproxy .and. Alltrim(country)==Alltrim(ltcountry)
		If Found()
			lret=.t.
			If tdupdate=Date()
				stray.TipText = Alltrim(tstr)
		  		WriteActLog(stray.TipText+Chr(13)+Chr(10))
		  		Wait WINDOW "" TIMEOUT 2
		  		lfound=.t.
			EndIf
		EndIf
	EndIf
	If !lfound
		GetInfo(ltproxy,ltcountry)
	EndIf	
	Return lret	
EndFunc 
****************************************
Procedure StartSet
	If Type("switchset")#"O" .or. (Type("switchset")="O" .and. IsNull(switchset))
		Release switchset
		Public switchset
		Do form switchset name "switchset"
	EndIf
EndProc
****************************************
Procedure StartActLog
	If Type("actlog")#"O" .or. (Type("actlog")="O" .and. IsNull(actlog))
		Release actlog
		Public actlog
		Do form actlog name "actlog"
	EndIf
EndProc
Procedure EndActLog
	If Type("actlog")="O" .and. !IsNull(actlog)
		StrToFile(actlog.e.value,"actlog.log")
		actlog.release()
	EndIf	
EndProc
Procedure WriteActLog
	Lparameters ltext
	If Type("actlog")="O" .and. !IsNull(actlog)
		actlog.e.value=ltext+Chr(13)+Chr(10)+actlog.e.value
	EndIf
EndProc
Procedure ClearActLog
	If Type("actlog")="O" .and. !IsNull(actlog)
		actlog.e.value=""
	EndIf
	StartActLog()
EndProc
****************************************
Procedure StartRun
	If File("actlog.log")
		SafeDel(k_drive+[actlog.log])			
	EndIf
	ClearActLog()
EndProc
****************************************
Function CoreUltraSurf
	Local lret,lini,lport
	lret=.f.
	If File(k_drive+PNameUltraSurf)
		If File(k_drive+[u.ini])
			SafeDel(k_drive+[u.ini])
		EndIf
		lport=SUBSTR(HttpAdr, AT(":", HttpAdr) + 1)
		lini=[NoPop                   = true]+Chr(13)+Chr(10)+;
			 [NoProxy                 = true]+Chr(13)+Chr(10)+;
			 [Share                   = false]+Chr(13)+Chr(10)+;
			 [Port                    = ]+lport+Chr(13)+Chr(10)+;
			 [Proxy                   = false]+Chr(13)+Chr(10)+;
			 [proxyNoticeAcknowledged = true]+Chr(13)+Chr(10)+;
			 [ProxyType               = ]+Chr(13)+Chr(10)+;
			 [ProxyAddr               = ]+Chr(13)+Chr(10)+;
			 [ProxyPort               = ]+Chr(13)+Chr(10)+;
			 [ProxyUser               = ]+Chr(13)+Chr(10)+;
			 [ProxyPass               = ]
		StrToFile(lini,k_drive+[u.ini])
		oShell = Createobject("WScript.Shell")
		oShell.CurrentDirectory=k_drive
		oShell.Run(PNameUltraSurf,1,0)
		Declare Integer GetWindow In user32 Integer HWnd, Integer wCmd
		Declare Integer GetWindowText In user32 Integer HWnd, String @lpString, Integer cch
		Declare Integer ShowWindow In user32 Integer HWnd, Integer nCmdShow
		Declare Integer GetTopWindow In user32 Integer HWnd
		For i = 1 To 10
			If FindUltraSurfWindow()
				Exit
			Endif
			Wait "" Window Timeout 1
		Endfor
		Clear Dlls "GetWindow"
		Clear Dlls "GetWindowText"
		Clear Dlls "ShowWindow"
		Clear Dlls "GetTopWindow"
		FromCache("S","")		
		lret=.t.
	Else
		WriteActLog([])
		WriteActLog([(-) UltraSurf proxy file missing...])
		Wait WINDOW "" TIMEOUT 2
	EndIf
	Return lret
EndFunc
****************************************
Function RunUltraSurf
Lparameters lshowlog
	Local lret
	Public PUSVer
	PUSVer=""
	lret=.f.
	If Pcount()>0
		StartRun()
	Else
		WriteActLog([])
	EndIf	
	WriteActLog([(+) UltraSurf is starting...])
	ClosedAll()
	If !CoreUltraSurf()
		If File(k_drive+PNameUltraSurf)
			NotRsp([UltraSurf ])
		EndIf	
	Else
		If !Empty(PUSVer)
			LastCheck("-ultrasurf-")
		EndIf	
		If SpeedTest="1"	
			Speedtest()
		EndIf
		lret=.t.
	EndIf
	If Pcount()>0
		EndActLog()
	EndIf	
	Release PUSVer
	Return lret
EndFunc
***********************
Function FindUltraSurfWindow
Local HWnd, cTitle
HWnd = GetTopWindow(0)
Do While HWnd > 0
	cTitle = Space(255)
	=GetWindowText(HWnd, @cTitle, Len(cTitle))
	cTitle = Alltrim(Chrtran(cTitle, Chr(0), ""))
	PUSVer=Right(Alltrim(cTitle),5)
	If "ULTRASURF" $ Upper(cTitle)
		=ShowWindow(HWnd, 0)
		Return .T.
	Endif
	HWnd = GetWindow(HWnd, 2)
Enddo
Return .F.
Endfunc
****************************************
Function CoreTor
	lret=.f.
	If File(Alltrim(Argtor))
		px.Run([cmd /c "]+Argtor+[" --SocksPort ]+Socks5Adr,DebugMode,0)
		If WaitExe(PNameTor)<6
			FromCache("T","")		
			lret=.t.
		EndIf 
	Else
		WriteActLog([])
		WriteActLog([(-) Invalid path to tor.exe...])
		Wait WINDOW "" TIMEOUT 2
	EndIf	
	 Return lret
EndFunc
****************************************
Function RunTor
Lparameters lshowlog
	Local lret
	lret=.f.
	If Pcount()>0
		StartRun()
	Else
		WriteActLog([])
	EndIf	
	WriteActLog([(+) Tor proxy is starting...])
	ClosedAll()
	If !CoreTor()
		If File(Alltrim(Argtor))
			NotRsp([Tor proxy "])
		EndIf	
	Else
		LastCheck("-tor-")
		If SpeedTest="1"	
			Speedtest()
		EndIf
		lret=.t.
	EndIf
	If Pcount()>0
		EndActLog()
	EndIf	
	Return lret
EndFunc
****************************************
Function CoreOpera
Lparameters lcountry
	lret=.f.
	If File(k_drive+PNameOpera)
		px.Run([cmd /c "]+k_drive+PNameOpera+[" -bind-address ]+HttpAdr+[ -country ]+lcountry+[ ]+ArgOpera,DebugMode,0)
		If WaitExe(PNameOpera)<6
			FromCache("O",lcountry)		
			lret=.t.
		 EndIf 
	Else
		WriteActLog([])
		WriteActLog([(-) Opera proxy file missing...])
		Wait WINDOW "" TIMEOUT 2
	 EndIf	
	 Return lret
EndFunc
****************************************
Function RunOpera
Lparameters lcountry, lshowlog
	Local lret
	lret=.f.
	If Pcount()>1
		StartRun()
	Else
		WriteActLog([])
	EndIf
	WriteActLog([(+) Opera proxy is starting...])
	ClosedAll()
	If !CoreOpera(lcountry)
		If File(k_drive+PNameOpera)
			NotRsp([Opera proxy "]+lcountry+["])
		EndIf	
	Else
		LastCheck("-opera-")
		If SpeedTest="1"	
			Speedtest()
		EndIf
		lret=.t.
	EndIf
	If Pcount()>1
		EndActLog()
	EndIf
	Return lret	
EndFunc
****************************************
Function CoreHola
Lparameters lcountry
	lret=.f.
	If File(k_drive+PNameHola)
		px.Run([cmd /c "]+k_drive+PNameHola+[" -bind-address ]+HttpAdr+[ -country ]+lcountry+[ ]+ArgHola,DebugMode,0)
		If WaitExe(PNameHola)<6
			FromCache("H",lcountry)		
			lret=.t.
		EndIf
	Else
		WriteActLog([])
		WriteActLog([(-) Hola proxy file missing...])
		Wait WINDOW "" TIMEOUT 2
	EndIf
	Return lret
EndFunc
****************************************
Function RunHola 
Lparameters lcountry, lshowlog
	Local lret
	lret=.f.
	If Pcount()>1
		StartRun()
	Else
		WriteActLog([])
	EndIf
	WriteActLog([(+) Hola proxy is starting...])
	ClosedAll()
	If !CoreHola(lcountry)
		If File(k_drive+PNameHola)
			NotRsp([Hola proxy "]+lcountry+["])
		EndIf	
	Else
		LastCheck("-hola-")
		If SpeedTest="1"	
			Speedtest()
		EndIf	
		lret=.t.
	EndIf
	If Pcount()>1
		EndActLog()	
	EndIf	
	Return lret
EndFunc
****************************************
Function CoreUsque
	Local lip,lport,lstr
	lret=.f.
	If File(k_drive+PNameUsque)
		If UsquePortType=[1]
			lip = SUBSTR(HttpAdr, 1, AT(":", HttpAdr) - 1)
			lport = SUBSTR(HttpAdr, AT(":", HttpAdr) + 1)
		Else
			lip = SUBSTR(Socks5Adr, 1, AT(":", Socks5Adr) - 1)
			lport = SUBSTR(Socks5Adr, AT(":", Socks5Adr) + 1)
		EndIf		
		lstr = Iif(UsquePortType=[1],[ http-proxy ],[ socks ])+[-b ]+lip+[ -p ]+lport+[ ]+ArgUsque
		lrun=k_drive+PNameUsque+lstr
		px.Run(m->lrun,DebugMode,0)
		If WaitExe(PNameUsque)<6
			FromCache("U","")		
			lret=.t.
		EndIf
	Else
		WriteActLog([])
		WriteActLog([(-) Usque proxy file missing...])
		Wait WINDOW "" TIMEOUT 2
	EndIf
	Return lret
EndFunc
****************************************
Function RunUsque 
Lparameters lshowlog
	Local lret
	lret=.f.
	If Pcount()>0
		StartRun()
	Else
		WriteActLog([])
	EndIf
	If File(k_drive+"config.json")
		WriteActLog([(+) Usque proxy is starting...])
		ClosedAll()
		If !CoreUsque()
			If File(k_drive+PNameUsque)
				NotRsp([Usque proxy ])
			EndIf	
		Else
			LastCheck("-usque-")
			If SpeedTest="1"	
				Speedtest()
			EndIf	
			lret=.t.
		EndIf
	Else
		WriteActLog([(-) For Usque to work, a "config.json" file is required! You can create it by running the command "./usque register".])
		stray.TipText = [(+) Do Nothing...]
		Wait WINDOW "" timeout 5
	EndIf
	If Pcount()>0
		EndActLog()	
	EndIf	
	Return lret
EndFunc
*==============================================================================
Procedure SAbout
	Do case
		Case File(k_drive+"Swizzle64.exe")
			lfile=k_drive+"Swizzle64.exe"
		Case File(k_drive+"Swizzle32.exe")
			lfile=k_drive+"Swizzle32.exe"
		Otherwise
			lfile=""
	EndCase
	If !Empty(lfile)		
		Public vermas(1)
		Agetfileversion("vermas",lfile)
		lstr="Program @2022-2027 by Sergiy Grytsjuk"+Chr(13)+Chr(10)+;
		"Version: "+Alltrim(vermas(4))+Chr(13)+Chr(10)+;
		"Download at: "+LinkSwizzle+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"Opera proxy site: "+LinkOpera+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"Hola proxy site: "+LinkHola+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"Ultra Surf proxy site: "+LinkUltraSurf+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"Tor Expert Bundle site: "+LinkTor+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"Usque site: "+LinkUsque+Chr(13)+Chr(10)+;
		""+Chr(13)+Chr(10)+;
		"* Proxies are maintained by their respective developers."
		
		Release vermas
		StrToFile(lstr,"actlog.log")
		ClearActLog()
		
		
	EndIf
EndProc
*==============================================================================
Function delfile  
Lparameters lpath
Declare INTEGER DeleteFile IN kernel32 STRING lpFileName 
= DeleteFile (Alltrim(m->lpath))
Clear Dlls "DeleteFile"
EndFunc	 
*==============================================================================
Function SafeDel
Lparameters fsfile
Local lfret	
lfret=.f.
	FOR i=1 TO 5
		try
			=delfile(fsfile)
		CATCH
		ENDTRY
		If File(fsfile)
			WAIT WINDOW "" TIMEOUT 1 
		ELSE
			lfret=.t.
			exit
		ENDIF
	ENDFOR		
EndFunc 
*==============================================================================
Function FileSize
	Lparameters fsfile
	Local lnFileHandle, lnFileSize
	lnFileHandle = FOPEN(fsfile)
	lnFileSize   = FSEEK(lnFileHandle,0,2)
	= FCLOSE(lnFileHandle)
	Return lnFileSize 
EndFunc
*==============================================================================
Procedure Setsysproxy
	Lparameters ltproxy,lshowlog
	If Pcount()>1
		StartActLog()
	EndIf
	lSBA=""
	If !(ltproxy="T" .or. (ltproxy="U" .and. UsquePortType#"1"))
		lSBA=HttpAdr
	EndIf	
	If !Empty(lSBA)
		WriteActLog([(+) Set Http Address as System to: ]+HttpAdr+Chr(13)+Chr(10))
		px.Run([cmd /c "powershell -command ""$reg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; Set-ItemProperty -Path $reg -Name ProxyEnable -Value 1; Set-ItemProperty -Path $reg -Name ProxyServer -Value ']+lSBA+['"""], 0, 1)
		SetSystemTrue=.t.
		WriteActLog([(*) Done.])
	Else
		WriteActLog([])
		WriteActLog([(-) Windows does not support SOCKS5 system proxy.])
	EndIf
	Wait WINDOW "" timeout 1
	If Pcount()>1
		EndActLog()
	EndIf
EndProc
*==============================================================================
Procedure UNsetsysproxy
	Lparameters ltproxy
	StartActLog()
	If !(ltproxy="T" .or. (ltproxy="U" .and. UsquePortType#"1"))
		StartActLog()
		WriteActLog([(+) Unset Http Address as System...]+Chr(13)+Chr(10))
		px.Run([cmd /c "powershell -command ""$reg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; Set-ItemProperty -Path $reg -Name ProxyEnable -Value 0; Remove-ItemProperty -Path $reg -Name ProxyServer -ErrorAction SilentlyContinue"""], 0, 1)
		WriteActLog([(*) Done.])
		SetSystemTrue=.f.
		Wait WINDOW "" timeout 1
		EndActLog()
	EndIf	
	EndActLog()
EndProc
*==============================================================================
Procedure SpeedTest
	Lparameters lshowlog
	Local lstarttime,lendtime,lfs,lkoef				
	If Pcount()>0
		StartActLog()
	EndIf
	WriteActLog("")
	WriteActLog("(*) Speed testing...")
	lstfile=k_drive+[speedtest.tmp]
	If File(lstfile)
   		SafeDel(lstfile)
	EndIf
	lstarttime=Seconds()
	If PActiveProxy="-tor-" .or. (PActiveProxy="-usque" .and. UsquePortType#"1")
		px.Run([curl --socks5-hostname ]+Socks5Adr+[ --max-time 25 -L -o ]+lstfile+[  ]+SpeedFile,DebugMode,1)
	Else
		px.Run([curl -x ]+m->HttpAdr+[ --max-time 25  -L -o ]+lstfile+[  ]+SpeedFile,DebugMode,1)
	EndIf
	lendtime=Seconds()
	If File(lstfile)
		lfs=FileSize(lstfile)
		lkoef=0.3-(lfs/104857600)*0.2
		WriteActLog([(+) Connection speed: ]+GetDownloadSpeed(lendtime-lstarttime-lkoef,lfs))
   		SafeDel(lstfile)		
	Else
		WriteActLog([(+) Connection speed: Failed or timed out])
	EndIf
	Wait WINDOW "" timeout 2
	If Pcount()>0
		EndActLog()
	EndIf
EndProc 	
*==============================================================================
FUNCTION GetDownloadSpeed
	Lparameters tcSeconds, tnBytes
    LOCAL lnSpeed, lcResult
    If tnBytes#0
	    lnSpeed = tnBytes / tcSeconds
	    IF lnSpeed >= 1048576
	        lcResult = TRANSFORM(lnSpeed / 1048576, "9999.99") + " MB/s"
	    ELSE
	        lcResult = TRANSFORM(lnSpeed / 1024, "9999.99") + " KB/s"
	    ENDIF
	Else
		lcResult = [Failed or timed out]
	EndIf
    RETURN Alltrim(lcResult)
ENDFUNC
*==============================================================================
Procedure GetInfo
	Lparameters ltproxy,ltcountry
	Local cXML,lxmlfile,lxmldel,CRLF,li,li2,allrow,cString,lresult,lstr,lstr2,lstr3,lsiteinfo
	Local tpp,tdn,tip,tcou
	lxmlfile=["]+k_drive+[curl.txt"]
	lxmldel=k_drive+[curl.txt]
	If File(lxmlfile)
   		SafeDel(lxmldel)
	EndIf
	lsiteinfo=[https://browserleaks.com/ip]
	If ltproxy="T" .or. (ltproxy="U" .and. UsquePortType#"1")
		px.Run([curl --socks5-hostname ]+m->Socks5Adr+[ -L -o curl.txt ]+lsiteinfo,DebugMode,1)
	Else
		px.Run([curl -x ]+m->HttpAdr+[ -L -o curl.txt ]+lsiteinfo,DebugMode,1)
	EndIf
	If File(lxmlfile) .and. FileSize(lxmlfile)>0
		cXML = FILETOSTR(lxmlfile)
		CRLF=CHR(13)+CHR(10)
		allrow=GETWORDCOUNT(cXML, CRLF)
		Store "" to tpp,tdn,tip,tcou,tcit
		FOR li = 1 TO allrow
			cString = GETWORDNUM(cXML, li, CRLF)
			DO CASE 
	    		CASE "<tr><td>IP Address</td><td>"$cString
					cString = GETWORDNUM(cXML, li, CRLF)
					lstr2=Substr(cString,Atc("wball",cString)+7)
					lstr3=Left(lstr2,At("<",lstr2)-1)			
					tip=Alltrim(lstr3)
					tip="IP: "+Iif(Empty(tip),"Undefined",tip)
					*
					li2=li+3
					cString = GETWORDNUM(cXML, li2, CRLF)
					lstr2=Substr(cString,Atc("wball",cString)+7)
					lstr3=Left(lstr2,At("<",lstr2)-1)			
					tcou=Alltrim(lstr3)
					tcou="Country: "+Iif(Empty(tcou),"Undefined",tcou)
					li2=li+5
					cString = GETWORDNUM(cXML, li2, CRLF)
					lstr2=Substr(cString,At(">",cString,4)+1)
					tdn=Left(lstr2,At("<",lstr2)-1)
					tdn="City: "+Iif(Empty(tdn),"Undefined",tdn)
					li2=li+6
					cString = GETWORDNUM(cXML, li2, CRLF)
					lstr2=Substr(cString,At(">",cString,4)+1)
					tpp=Left(lstr2,At("<",lstr2)-1)
					tpp="ISP: "+Iif(Empty(tdn),"Undefined",tpp)
					exit
	    	EndCase
	    EndFor
	    lresult=tip+Chr(13)+Chr(10)+tcou+Chr(13)+Chr(10)+tdn+Chr(13)+Chr(10)+tpp
		Do case
			Case ltproxy="O"
				lresult="(+) Opera proxy is active:"+Chr(13)+Chr(10)+lresult	
				PActiveProxy="-opera-"
			Case ltproxy="H"
				lresult="(+) Hola proxy is active:"+Chr(13)+Chr(10)+lresult	
				PActiveProxy="-hola-"
			Case ltproxy="U"
				lresult="(+) Usque proxy is active:"+Chr(13)+Chr(10)+lresult	
				PActiveProxy="-usque-"
			Case ltproxy="S"
				lresult="(+) UltraSurf is active:"+Chr(13)+Chr(10)+lresult	
				PActiveProxy="-ultrasurf-"
			Case ltproxy="T"
				lresult="(+) Tor proxy is active:"+Chr(13)+Chr(10)+lresult	
				PActiveProxy="-tor-"
		EndCase 
		Select proxyvpn
		Locate for tp=ltproxy .and. Alltrim(country)==Alltrim(ltcountry)
		If !Found()
			Append Blank
		EndIf
		Replace tp with ltproxy, country with ltcountry
		Replace tstr with lresult, tdupdate with Date()
		If !Empty(lresult)
			stray.TipText = Alltrim(lresult)
			WriteActLog(stray.TipText+Chr(13)+Chr(10))
			Wait WINDOW "" TIMEOUT 2
	  	Else
			Copy File ((["]+k_drive+[curl.txt"])) to (["]+k_drive+[curl.inv"])
			WriteActLog("Error: Invalid file to analyze, see curl.inv")
			Wait WINDOW "" TIMEOUT 2
		EndIf  		
	Else
		PActiveProxy=""
	EndIf
    If File(lxmldel)
   		SafeDel(lxmldel)
	EndIf	
EndProc
*====================================================================
Function  infoerro 
Parameters  err,ername,erline
Priv ername,erline,erx,ers,erl
Priv xq_,xq_2,xq_3,xq_4
Priv fl_sys6,fl_prin,fl_cons,fl_devi
*-----------------
Local errostr,comstr,comat
errostr=Allt(Mess(1))
*------------------
Local errostr,comstr,comat
errostr=Allt(Mess(1))
*-----------------
Local sssmes
sssmes=Alltrim(Message())
*-----------------
erx=ername+'-'+Allt(Mess(1))
ers=Len(erx)
erx=Iif(ers>65,Left(erx,65),erx+Spac(65-ers))
ers=Str(err,4)
erl=Iif(Type('erline')='N',Str(erline,4),'')
xq_="Error"
erx=' #'+Ltri(ers)
xq_="Line"
xq_2="Program"
erromess1=Iif(!Empt(erl),xq_+":"+Ltri(erl)+" ",'')+xq_2+":"+ername
If !Empt(Mess(1))
	erromess2 = "Code:"+Allt(Mess(1))
Else
	erromess2 = "Code:"
Endi
xq_="Message"
If err=1526
	xstr='errmas(1,2)'
	erromess3=xq_+": "+Alltrim(&xstr )
	xstr='errmas(1,5)'
	err=Alltrim(Str(err))+"("+Alltrim(Str(xstr))+")"
Else
	erromess3=xq_+": "+Mess()
	err=Alltrim(Str(err))
Endif
Local gnErrFile
IF FILE('errors.txt')
gnErrFile = FOPEN('errors.txt',12)
ELSE
	gnErrFile = FCREATE('errors.txt')
ENDIF
IF !gnErrFile < 0
	=FSEEK(gnErrFile,0,2)
	=Fputs(gnErrFile , "["+Dtoc(Date())+"]")
	=Fputs(gnErrFile , Alltrim(erromess1))
	=Fputs(gnErrFile , Alltrim(erromess2))
	=Fputs(gnErrFile , Alltrim(erromess3))
	=Fputs(gnErrFile , "¹ error: "+Alltrim(err))
	=Fputs(gnErrFile , "-----------------------------------------------------")
ENDIF
=FCLOSE(gnErrFile )
Wait WINDOW Alltrim(erromess3)+" Look in more detail errors.txt"
Retu To Mast
EndFunc
*==============================================================================
FUNCTION GetCurrentVersion
    Lparameters prmTag
    LOCAL lcFile, lcLine, lnHandle, lcVersion
    lcFile = k_drive+"cver.txt"
    lcVersion = ""
	If prmTag == "-swizzle-"
		If File(k_drive+[Swizzle64.exe])
	        Public vermas(1)
			Agetfileversion("vermas",k_drive+"Swizzle64.exe")
			lcVersion=Alltrim(vermas(4))
			Release vermas
		Else
			lcVersion=""
		EndIf
	Else
	    lnHandle = FOPEN(lcFile, 0)
	    IF lnHandle < 0
	        RETURN ""
	    EndIf
	    DO WHILE !FEOF(lnHandle)
	        lcLine = ALLTRIM(FGETS(lnHandle))
	        IF Alltrim(lcLine) == prmTag
	            lcLine = ALLTRIM(FGETS(lnHandle))
	            Do case
	            	case prmTag == "-tor-"
	                	lcVersion = Substr(lcLine,At("n",lcLine)+2,At("(",lcLine)-At("n",lcLine)-3)
	            	case prmTag == "-usque-"
	            		lcVersion = Alltrim(Right(lcLine,Len(lcLine)-At("v",lcLine,2)))
	            Otherwise
	                lcVersion = Alltrim(Right(lcLine,Len(lcLine)-At("v",lcLine)))
	            EndCase
	            EXIT
	        ENDIF
	    ENDDO
	    =FCLOSE(lnHandle)
	EndIf    
    RETURN lcVersion
ENDFUNC
*==============================================================================
Procedure WriteCompare
	Lparameters prmTag
	Local lTag
	lTag=Upper(Substr(prmTag,2,1))+Substr(prmTag,3,Len(prmTag)-3)
	If prmTag=="-ultrasurf-"
		lg1=m->PUSVer
	Else	
		lg1=GetCurrentVersion(prmTag)
	EndIf	
	lg2=GetIVersion(prmTag)
	If !Empty(lg1)
		If !Empty(lg2)
			lcv=CompareVersions(lg1,lg2)
			If lcv = -1
				WriteActLog("(+) "+lTag+" update avaiable to v."+lg2)
			Else		  	
				WriteActLog("(*) "+lTag+" v."+lg1+" is up to date")
			EndIf		
		Else
			WriteActLog("(-) "+lTag+" could not verify...")
		EndIf
	Else
		WriteActLog("(-) "+lTag+" proxy file not found...")
	EndIf	
EndProc	
*==============================================================================
Procedure LastCheck
	Lparameters prmTag
	Local lTag,lv,lt,ldate
	If ChVer="1"
		lTag=Substr(prmTag,2,Len(prmTag)-2)
		lv="LastCh"+lTag
		lt="lastch-"+lTag
		ldate=Ctod(&lv )
		If Date()-Val(ChDay)+1 > ldate
			WriteActLog([])
			WriteActLog("(*) Version checking...")
			Select 0
			Use settings
			Locate for Alltrim(tset)==lt
			If Found()
				Replace tvalue with Dtoc(Date())	
			EndIf	
			Use in settings
			&lv = Dtoc(Date())
			If !(prmTag=="-swizzle-")
				GetCurrentFile()
			EndIf	
			WriteCompare(prmTag)
			If File(k_drive+"cver.txt")
				Safedel(k_drive+"cver.txt")
			EndIf
			Wait WINDOW "" TIMEOUT 2
		EndIf
	EndIf
EndProc	
*==============================================================================
Procedure CheckVersion
Local lg1,lg2,lcv
	StartActLog()
	WriteActLog("")
	WriteActLog("(*) Version checking...")
	GetCurrentFile()
	WriteCompare("-swizzle-")
	WriteCompare("-opera-")
	WriteCompare("-hola-")
	WriteCompare("-tor-")
	WriteCompare("-usque-")
	If File(k_drive+"cver.txt")
		Safedel(k_drive+"cver.txt")
	EndIf
	Wait WINDOW "" timeout 2
	EndActLog()
EndProc
*==============================================================================
Procedure GetCurrentFile
	If File(k_drive+"cver.txt")
		Safedel(k_drive+"cver.txt")
	EndIf	
	px.Run([cmd /c "]+k_drive+["checkversion.bat ]+Alltrim(Argtor),DebugMode,1)
EndProc
***********************************************************************************
FUNCTION GetGithubVersion
	Lparameters tcFile
    LOCAL lcHtml, loRegEx, loMatches, lcVersion
    lcVersion = ""
    lcHtml = FILETOSTR(tcFile)
    loRegEx = CREATEOBJECT("VBScript.RegExp")
    loRegEx.Global = .F.
    loRegEx.IgnoreCase = .T.
    loRegEx.Pattern = "v[0-9]+\.[0-9]+\.[0-9]+"
    IF loRegEx.Test(lcHtml)
        loMatches = loRegEx.Execute(lcHtml)
        lcVersion = Substr(loMatches.Item(0).Value,2)
    ENDIF
    RETURN lcVersion
EndFunc
***********************************************************************************
FUNCTION GetTorVersion
    Lparameters tcFile
    LOCAL lcHtml, loRegEx, loMatches, lcVersion
    lcVersion = ""
    lcHtml = FILETOSTR(tcFile)
    loRegEx = CREATEOBJECT("VBScript.RegExp")
    loRegEx.Global = .F.
    loRegEx.IgnoreCase = .T.
    loRegEx.Pattern = "\bstable\b[\s\S]{0,100}?\btor\s+(\d+(?:\.\d+){3})\b"
    IF loRegEx.Test(lcHtml)
        loMatches = loRegEx.Execute(lcHtml)
        lcVersion = loMatches.Item(0).SubMatches(0)
    ELSE
        loRegEx.Pattern = "\btor\s+(\d+(?:\.\d+){3})\b[\s\S]{0,100}?\bstable\b"
        IF loRegEx.Test(lcHtml)
            loMatches = loRegEx.Execute(lcHtml)
            lcVersion = loMatches.Item(0).SubMatches(0)
        ENDIF
    ENDIF
   RETURN lcVersion
EndFunc
*========================================================================================================
FUNCTION GetUltraSurfVersion
    LPARAMETERS tcFile
    LOCAL lcHtml, loRegEx, loMatches, lcVersion
    lcVersion = ""
    lcHtml = FILETOSTR(tcFile)
    loRegEx = CREATEOBJECT("VBScript.RegExp")
    loRegEx.Global = .F.
    loRegEx.IgnoreCase = .T.
    loRegEx.Pattern = "File version:\s*</dt><dd>([0-9]+\.[0-9]+)"
    IF loRegEx.Test(lcHtml)
        loMatches = loRegEx.Execute(lcHtml)
        lcVersion = loMatches.Item(0).SubMatches.Item(0)
    ENDIF
    RETURN lcVersion
EndFunc
*========================================================================================================
Function GetIVersion
	Lparameters prmTag
	Local dlink,lver,lv
	lv="Link"+Substr(prmTag,2,Len(prmTag)-2)
	dlink = &lv
	If "github"$Lower(dlink) .and. !("releases"$Lower(dlink))
		dlink=Addbs(dlink)+"releases"
	endif	
	*****************************************
	If File(k_drive+"dproxy.html")
		Safedel(k_drive+"dproxy.html")
	EndIf	
	Do case
		Case prmTag="-swizzle-" .or. Empty(PActiveProxy)
			px.Run([curl -L -o dproxy.html ]+dlink,DebugMode,1)
		Otherwise
			If PActiveProxy="-tor-" .or. (PActiveProxy="-usque" .and. UsquePortType#"1")
				px.Run([curl --socks5-hostname ]+m->Socks5Adr+[ -L -o dproxy.html ]+dlink,DebugMode,1)
			Else
				px.Run([curl -x ]+m->HttpAdr+[ -L -o dproxy.html ]+dlink,DebugMode,1)
			EndIf
	EndCase
	If File(k_drive+"dproxy.html") .and. FileSize(k_drive+"dproxy.html")>0
		Do case
			case prmTag=="-tor-"
				lver=GetTorVersion(k_drive+"dproxy.html")
			Case prmTag=="-ultrasurf-"
				lver=GetUltraSurfVersion(k_drive+"dproxy.html")
			Otherwise
				lver=GetGithubVersion(k_drive+"dproxy.html")
		EndCase
	Else
		lver=""
	EndIf
	If File(k_drive+"dproxy.html")
		Safedel(k_drive+"dproxy.html")
	EndIf
	Return lver 	
EndFunc
********************************************************************************
Function CompareVersions
Lparameters ver1, ver2
Local i, n1, n2, maxParts
maxParts = Max(Getwordcount(ver1, "."), Getwordcount(ver2, "."))
For i = 1 To maxParts
	n1 = Val(Getwordnum(ver1, i, "."))
	n2 = Val(Getwordnum(ver2, i, "."))
	If n1 < n2
		Return -1
	Else
		If n1 > n2
			Return 1
		Endif
	Endif
Endfor
Return 0
Endfunc


