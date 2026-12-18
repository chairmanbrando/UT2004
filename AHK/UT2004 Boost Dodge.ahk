#Requires AutoHotkey v2.0
#SingleInstance Force

; ---------------------------------------------------------------------------- ;
; READ THIS: I haven't played this game online in 20 years. I don't even know if
; any servers are up anywhere in the world. So, I definitely don't know if anti-
; cheats will detect AHK-sent inputs. If you're gonna play online it would seem
; wise to stop this script beforehand. Just in case. I mean, you wouldn't want
; to get banned from one of the three servers online, would you? I think not.
; ---------------------------------------------------------------------------- ;

try TraySetIcon "E:\Steam\steamapps\common\Unreal Tournament 2004\System\UT2004.exe", 1

KeyDelay := 30  ; ms between keys
PressTime := 20 ; ms each key is held down

; Sends `[Key] Space [Key]` with delays.
BoostDodge(Key) {
	global KeyDelay, PressTime

	SetKeyDelay KeyDelay, PressTime
	SendEvent "{Blind}{" Key "}{Space}{" Key "}"

	for K in ["a", "s", "d", "w"]
		if GetKeyState(K, "P")
			SendEvent "{Blind}{" K " down}"

	KeyWait Key ; ignore the key's auto-repeat until it's let go
}

Release(Key) {
	Send "{Blind}{" Key " up}"
}

#HotIf WinActive("ahk_exe UT2004.exe")

XButton2 & w::BoostDodge("w")
XButton2 & a::BoostDodge("a")
XButton2 & s::BoostDodge("s")
XButton2 & d::BoostDodge("d")

XButton2 & w up::Release("w")
XButton2 & a up::Release("a")
XButton2 & s up::Release("s")
XButton2 & d up::Release("d")

; Set F13 to `disconnect` in `User.ini`.
^F11::Send "{F13}"

; However, setting F14 to `exit` only works in a match. This works wherever.
!F11::WinClose "A"

#HotIf
