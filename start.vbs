Option Explicit
Dim fso, ws, here, node, server, url
Set fso = CreateObject("Scripting.FileSystemObject")
Set ws  = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
node = here & "\node.exe"
server = here & "\server.js"
url = "http://127.0.0.1:3210/"

If Not fso.FileExists(node) Then
  MsgBox "缺少 node.exe，请确认压缩包已完整解压。", 16, "OCS AI 搜题"
  WScript.Quit
End If
If Not fso.FileExists(server) Then
  MsgBox "缺少 server.js，请确认压缩包已完整解压。", 16, "OCS AI 搜题"
  WScript.Quit
End If

Dim already
already = False
On Error Resume Next
Dim testHttp
Set testHttp = CreateObject("MSXML2.XMLHTTP")
testHttp.Open "GET", url & "health", False
testHttp.Send
If testHttp.Status = 200 Then already = True
On Error GoTo 0

If Not already Then
  ws.Run """" & node & """ """ & server & """", 0, False
  Dim i
  For i = 1 To 40
    WScript.Sleep 200
    On Error Resume Next
    Dim h
    Set h = CreateObject("MSXML2.XMLHTTP")
    h.Open "GET", url & "health", False
    h.Send
    If h.Status = 200 Then already = True
    On Error GoTo 0
    If already Then Exit For
  Next
End If

Dim browser
browser = FindBrowser()
If browser <> "" Then
  ws.Run """" & browser & """ --app=" & url & " --window-size=1000,900 --window-position=120,60", 1, False
Else
  ws.Run url, 1, False
End If

Function FindBrowser()
  Dim paths, p, i, fs
  Set fs = CreateObject("Scripting.FileSystemObject")
  paths = Array( _
    ws.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Microsoft\Edge\Application\msedge.exe", _
    ws.ExpandEnvironmentStrings("%ProgramFiles%") & "\Microsoft\Edge\Application\msedge.exe", _
    ws.ExpandEnvironmentStrings("%LocalAppData%") & "\Microsoft\Edge\Application\msedge.exe", _
    ws.ExpandEnvironmentStrings("%ProgramFiles%") & "\Google\Chrome\Application\chrome.exe", _
    ws.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Google\Chrome\Application\chrome.exe", _
    ws.ExpandEnvironmentStrings("%LocalAppData%") & "\Google\Chrome\Application\chrome.exe" _
  )
  For i = 0 To UBound(paths)
    p = paths(i)
    If p <> "" And fs.FileExists(p) Then
      FindBrowser = p
      Exit Function
    End If
  Next
  FindBrowser = ""
End Function
