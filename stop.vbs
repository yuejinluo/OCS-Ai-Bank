Option Explicit
Dim ws, h, ok
Set ws = CreateObject("WScript.Shell")
ok = False
On Error Resume Next
Set h = CreateObject("MSXML2.XMLHTTP")
h.Open "POST", "http://127.0.0.1:3210/api/quit", False
h.Send
If h.Status = 200 Then ok = True
On Error GoTo 0
If ok Then
  MsgBox "后台服务已停止。", 64, "OCS AI 搜题"
Else
  MsgBox "服务未在运行，或停止失败。", 48, "OCS AI 搜题"
End If
