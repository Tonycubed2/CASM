scriptName CASM extends Quest
{Cipscis' Automatic Save Manager - SPT edition 2
 2 fixes:
 - All compiled scripts ship again (1.8 left out three of four).
 - Keys are registered again on every game load, and changing or disabling one
   key no longer kills the other when both use the same key.
 - Every character gets its own number in the save name, so two characters with
   the same name (or a name with no usable letters) no longer overwrite each
   other's saves.
 - Real autosaves no longer use up a numbered save slot.
 - With "Use Real Autosaves" on, the quickload key loads the newest save, the
   game's own autosaves included (needs CASM.dll).
 - Debug messages only show when a save is really made.}

;-- Properties --------------------------------------
Bool property UseRealAutosaves = false auto
Float property UpdateDelay
	Float function get()
		return 30.0
	endFunction
endproperty
Actor property PlayerRef auto
Int property SaveCountMax = 5 auto
Bool property SaveWhileSneaking = true auto
Bool property EnableAutoSaves = true auto
Int property SaveKey
	Int function get()
		return SaveKeyVal
	endFunction
	function set(Int NewVal)
		self.UnregisterForKey(SaveKeyVal)
		SaveKeyVal = NewVal
		self.RefreshKeys()
	endFunction
endproperty
Float property SaveGapAsMinutes
	Float function get()
		return SaveGap / 60.0
	endFunction
	function set(Float NewVal)
		SaveGap = NewVal * 60.0
	endFunction
endproperty
Bool property EnableQuickLoadKey
	Bool function get()
		return EnableQuickLoadKeyVal
	endFunction
	function set(Bool NewVal)
		self.UnregisterForKey(LoadKeyVal)
		EnableQuickLoadKeyVal = NewVal
		self.RefreshKeys()
	endFunction
endproperty
Float property Version = 1.10000 auto
Bool property SaveInCombat = false auto
Bool property EnableQuickSaveKey
	Bool function get()
		return EnableQuickSaveKeyVal
	endFunction
	function set(Bool NewVal)
		self.UnregisterForKey(SaveKeyVal)
		EnableQuickSaveKeyVal = NewVal
		self.RefreshKeys()
	endFunction
endproperty
Int property LoadKey
	Int function get()
		return LoadKeyVal
	endFunction
	function set(Int NewVal)
		self.UnregisterForKey(LoadKeyVal)
		LoadKeyVal = NewVal
		self.RefreshKeys()
	endFunction
endproperty

GlobalVariable Property NumberSaves Auto
GlobalVariable Property oncombatbegin Auto
GlobalVariable Property oncombatfinale Auto
GlobalVariable Property onindoorenter Auto
GlobalVariable Property onindoorexit Auto
GlobalVariable Property OnSpellFire Auto
GlobalVariable Property casmdebug Auto
GlobalVariable Property onsleepdone Auto
GlobalVariable Property onfasttravel Auto
GlobalVariable Property cooldowntime Auto
GlobalVariable Property lastcooldown Auto

;-- Variables ---------------------------------------
Int SaveKeyVal = 62
Bool EnableQuickLoadKeyVal = true
Bool EnableQuickSaveKeyVal = true
String SaveName
Int LoadKeyVal = 66
Float SaveGap = 300.0
Float Timer = 0.0
String SaveNameBase
Int SaveCount = 0
Int CharTag = 0

;-- Events ------------------------------------------

Event OnInit()
	lastcooldown.SetValue(Game.GetRealHoursPassed())
	self.RefreshKeys()
	self.RegisterForSingleUpdate(self.UpdateDelay)
endEvent

Event OnUpdate()
	Timer += self.UpdateDelay
	if self.ShouldAutoSave()
		self.Save(false)
	endIf
	; check again in 30 s (also retries a save that was blocked by combat etc.)
	self.RegisterForSingleUpdate(self.UpdateDelay)
endEvent

Event OnKeyUp(Int keyCode, Float holdTime)
	if Utility.IsInMenuMode()
		return
	endIf
	if keyCode == SaveKeyVal && EnableQuickSaveKeyVal
		self.Save3(true)
	elseIf keyCode == LoadKeyVal && EnableQuickLoadKeyVal
		String Target = SaveName
		if UseRealAutosaves
			; the numbered save can be older than the game's own autosave, so ask
			; CASM.dll for the newest one ("" when the DLL is not there)
			String Newest = CASMNative.GetNewestSave()
			if Newest != "" && Newest != "None"
				Target = Newest
			endIf
		endIf
		if Target != ""
			Game.LoadGame(Target)
		endIf
	endIf
endEvent

Event OnMenuOpen(String menuName)
	self.GotoState("InMenu")
endEvent

Event OnMenuClose(String menuName)
	self.GotoState("")
endEvent

; called by CASMUpdate on every game load
Event OnVersionUpdate(Float NewVersion)
	; a save made while the crafting/dialogue menu was open would leave the
	; script in InMenu forever after loading - clear it
	self.GotoState("")
	self.RegisterForMenu("Crafting Menu")
	self.RegisterForMenu("Dialogue Menu")
	self.RefreshKeys()
	; restart the 30 s check loop in case it was lost
	self.RegisterForSingleUpdate(self.UpdateDelay)
	Version = NewVersion
endEvent

;-- Functions ---------------------------------------

; registers whichever keys are enabled (safe to call any number of times)
function RefreshKeys()
	if EnableQuickSaveKeyVal
		self.RegisterForKey(SaveKeyVal)
	endIf
	if EnableQuickLoadKeyVal
		self.RegisterForKey(LoadKeyVal)
	endIf
endFunction

; true when the autosave interval has passed (does not reset the timer;
; Save() resets it only when a save is really made)
Bool function CheckTimer()
	return Timer >= SaveGap
endFunction

Bool function ShouldAutoSave()
	Bool Proceed = self.CheckTimer()
	if Proceed && !SaveInCombat
		Proceed = !PlayerRef.IsInCombat()
	endIf
	if Proceed && !SaveWhileSneaking
		Proceed = !PlayerRef.IsSneaking()
	endIf
	return Proceed
endFunction

Bool function cooldownoktosave()
	Float Now = Game.GetRealHoursPassed()
	if ((Now - lastcooldown.GetValue()) * 3600.0) > (cooldowntime.GetValue() * 60.0)
		lastcooldown.SetValue(Now)
		return true
	endIf
	return false
endFunction

; builds the ASCII-only save name for the current character
String function BuildSaveName()
	SaveNameBase = CASMUtil.SafeSaveName(PlayerRef.GetBaseObject().GetName())
	; the number tells characters with the same name apart
	if CharTag == 0
		CharTag = Utility.RandomInt(100000, 999999)
	endIf
	SaveNameBase = SaveNameBase + " " + CharTag
	return SaveNameBase + " " + SaveCount
endFunction

function DoSave(Bool IsManualSave)
	Timer = 0.0
	if IsManualSave || !UseRealAutosaves
		SaveCount += 1
		if SaveCount > SaveCountMax
			SaveCount = 1
		endIf
		SaveName = self.BuildSaveName()
		Game.SaveGame(SaveName)
	else
		Game.RequestAutoSave()
	endIf
endFunction

; timed autosave
function Save(Bool IsManualSave)
	if Utility.IsInMenuMode()
		return
	endIf
	if !IsManualSave && !EnableAutoSaves
		return
	endIf
	if !self.cooldownoktosave()
		return
	endIf
	self.DoSave(IsManualSave)
endFunction

; event saves (weapon drawn, location change, sleep, fast travel, spell)
function Save2(Bool IsManualSave)
	self.EventSave("")
endFunction

; makes an event save if the cooldown allows it; returns true if it did.
; The message comes first: a script that is saved half way carries on after
; loading, and would show the message again at that point.
Bool function EventSave(String Reason)
	if !self.cooldownoktosave()
		return false
	endIf
	if Reason != "" && casmdebug.GetValueInt() == 0
		Debug.Notification(Reason)
	endIf
	self.DoSave(true)
	return true
endFunction

; quicksave key (no cooldown)
function Save3(Bool IsManualSave)
	self.DoSave(IsManualSave)
endFunction

;-- State -------------------------------------------
state InMenu
	function Save(Bool IsManualSave)
		; no timed autosaves while crafting or in dialogue
	endFunction
endState
