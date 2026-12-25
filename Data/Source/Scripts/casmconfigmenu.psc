scriptName CASMConfigMenu extends SKI_ConfigBase
{CASM 2 MCM.
 Menu text comes from the CASM_<LANGUAGE>.txt files in Interface/Translations.
 2: the "reset to default" key now works on every option, not only on some.}

;-- Properties --------------------------------------
casm property CASMQuest auto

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

;-- Variables ---------------------------------------
Int SaveKeyIndex
Int SaveGapIndex
Int LoadKeyIndex
Int LoadKeyEnableIndex
Int SaveCountMaxIndex
Int SaveInCombatIndex
Int UseRealAutosavesIndex
Int ENableAutoSavesIndex
Int SaveWhileSneakingIndex
Int SaveKeyEnableIndex

int startcombat
bool startcombatstatus = False
int endcombat
bool endcombatstatus = False
int onenterindoor
bool onenterindoorstatus
int onexitindoor
bool onexitindoorstatus
int spellsave
bool spellsavestatus = False
int allowdebug
bool allowdebugstatus = False
int sleepysave
bool sleepysavestatus = False
int fasttrip
bool fasttripstatus = False
int cooldownt
int cooldownta

;-- Helpers -----------------------------------------

; read every toggle from its global (5 = on, 0 = off; debug: 0 = on)
function SyncFromGlobals()
	startcombatstatus = oncombatbegin.GetValueInt() == 5
	endcombatstatus = oncombatfinale.GetValueInt() == 5
	onenterindoorstatus = onindoorenter.GetValueInt() == 5
	onexitindoorstatus = onindoorexit.GetValueInt() == 5
	spellsavestatus = OnSpellFire.GetValueInt() == 5
	allowdebugstatus = casmdebug.GetValueInt() == 0
	sleepysavestatus = onsleepdone.GetValueInt() == 5
	fasttripstatus = onfasttravel.GetValueInt() == 5
endFunction

function SetFlag(GlobalVariable akGlobal, Bool abOn)
	if abOn
		akGlobal.SetValueInt(5)
	else
		akGlobal.SetValueInt(0)
	endIf
endFunction

;-- Events ------------------------------------------

Event OnPageReset(String page)
	SyncFromGlobals()

	SetCursorFillMode(TOP_TO_BOTTOM)
	SetCursorPosition(0)
	AddHeaderOption("$CASM_HdrAuto")
	ENableAutoSavesIndex = AddToggleOption("$CASM_EnableAutosaves", CASMQuest.EnableAutoSaves)
	SaveGapIndex = AddSliderOption("$CASM_AutosaveFreq", CASMQuest.SaveGapAsMinutes, "{0}")
	UseRealAutosavesIndex = AddToggleOption("$CASM_UseRealAutosaves", CASMQuest.UseRealAutosaves)
	SaveInCombatIndex = AddToggleOption("$CASM_SaveInCombat", CASMQuest.SaveInCombat)
	SaveWhileSneakingIndex = AddToggleOption("$CASM_SaveSneaking", CASMQuest.SaveWhileSneaking)

	AddHeaderOption("$CASM_HdrManual")
	SaveKeyEnableIndex = AddToggleOption("$CASM_EnableQuicksaveKey", CASMQuest.EnableQuickSaveKey)
	SaveKeyIndex = AddKeyMapOption("$CASM_QuicksaveKey", CASMQuest.SaveKey)
	LoadKeyEnableIndex = AddToggleOption("$CASM_EnableQuickloadKey", CASMQuest.EnableQuickLoadKey)
	LoadKeyIndex = AddKeyMapOption("$CASM_QuickloadKey", CASMQuest.LoadKey)

	AddHeaderOption("$CASM_HdrCooldown")
	cooldownt = AddSliderOption("$CASM_Cooldown", cooldowntime.GetValue(), "{0}")

	SetCursorPosition(1)
	AddHeaderOption("$CASM_HdrGeneral")
	SaveCountMaxIndex = AddSliderOption("$CASM_NumSaves", CASMQuest.SaveCountMax as Float, "{0}")

	AddHeaderOption("$CASM_HdrLocation")
	onenterindoor = AddToggleOption("$CASM_OnLocationChange", onenterindoorstatus)

	AddHeaderOption("$CASM_HdrCombat")
	startcombat = AddToggleOption("$CASM_SaveDrawn", startcombatstatus)
	endcombat = AddToggleOption("$CASM_SavePutAway", endcombatstatus)
	spellsave = AddToggleOption("$CASM_SaveSpell", spellsavestatus)
	sleepysave = AddToggleOption("$CASM_SaveSleep", sleepysavestatus)
	fasttrip = AddToggleOption("$CASM_SaveFastTravel", fasttripstatus)
	AddEmptyOption()
	AddHeaderOption("$CASM_HdrDebug")
	allowdebug = AddToggleOption("$CASM_ShowDebug", allowdebugstatus)
endEvent

Event OnOptionSliderOpen(Int a_option)
	if a_option == SaveGapIndex
		SetSliderDialogStartValue(CASMQuest.SaveGapAsMinutes)
		SetSliderDialogDefaultValue(5.0)
		SetSliderDialogRange(1.0, 30.0)
		SetSliderDialogInterval(1.0)
	elseIf a_option == SaveCountMaxIndex
		SetSliderDialogStartValue(CASMQuest.SaveCountMax as Float)
		SetSliderDialogDefaultValue(5.0)
		SetSliderDialogRange(1.0, 20.0)
		SetSliderDialogInterval(1.0)
	elseIf a_option == cooldownt
		SetSliderDialogStartValue(cooldowntime.GetValue())
		SetSliderDialogDefaultValue(1.0)
		SetSliderDialogRange(1.0, 30.0)
		SetSliderDialogInterval(1.0)
	endIf
endEvent

Event OnOptionSliderAccept(Int a_option, Float a_value)
	if a_option == SaveGapIndex
		CASMQuest.SaveGapAsMinutes = a_value
		SetSliderOptionValue(a_option, a_value, "{0}")
	elseIf a_option == SaveCountMaxIndex
		CASMQuest.SaveCountMax = a_value as Int
		SetSliderOptionValue(a_option, a_value, "{0}")
	elseIf a_option == cooldownt
		cooldownta = a_value as Int
		cooldowntime.SetValueInt(cooldownta)
		SetSliderOptionValue(a_option, a_value, "{0}")
	endIf
endEvent

Event OnOptionSelect(Int a_option)
	Bool NewValue
	if a_option == ENableAutoSavesIndex
		NewValue = !CASMQuest.EnableAutoSaves
		CASMQuest.EnableAutoSaves = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == SaveKeyEnableIndex
		NewValue = !CASMQuest.EnableQuickSaveKey
		CASMQuest.EnableQuickSaveKey = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == LoadKeyEnableIndex
		NewValue = !CASMQuest.EnableQuickLoadKey
		CASMQuest.EnableQuickLoadKey = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == UseRealAutosavesIndex
		NewValue = !CASMQuest.UseRealAutosaves
		CASMQuest.UseRealAutosaves = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == SaveInCombatIndex
		NewValue = !CASMQuest.SaveInCombat
		CASMQuest.SaveInCombat = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == SaveWhileSneakingIndex
		NewValue = !CASMQuest.SaveWhileSneaking
		CASMQuest.SaveWhileSneaking = NewValue
		SetToggleOptionValue(a_option, NewValue)
	elseIf a_option == startcombat
		startcombatstatus = !startcombatstatus
		SetFlag(oncombatbegin, startcombatstatus)
		SetToggleOptionValue(a_option, startcombatstatus)
	elseIf a_option == endcombat
		endcombatstatus = !endcombatstatus
		SetFlag(oncombatfinale, endcombatstatus)
		SetToggleOptionValue(a_option, endcombatstatus)
	elseIf a_option == onenterindoor
		onenterindoorstatus = !onenterindoorstatus
		SetFlag(onindoorenter, onenterindoorstatus)
		SetToggleOptionValue(a_option, onenterindoorstatus)
	elseIf a_option == spellsave
		spellsavestatus = !spellsavestatus
		SetFlag(OnSpellFire, spellsavestatus)
		SetToggleOptionValue(a_option, spellsavestatus)
	elseIf a_option == sleepysave
		sleepysavestatus = !sleepysavestatus
		SetFlag(onsleepdone, sleepysavestatus)
		SetToggleOptionValue(a_option, sleepysavestatus)
	elseIf a_option == fasttrip
		fasttripstatus = !fasttripstatus
		SetFlag(onfasttravel, fasttripstatus)
		SetToggleOptionValue(a_option, fasttripstatus)
	elseIf a_option == allowdebug
		allowdebugstatus = !allowdebugstatus
		; debug global: 0 = show messages, 5 = hide
		if allowdebugstatus
			casmdebug.SetValueInt(0)
		else
			casmdebug.SetValueInt(5)
		endIf
		SetToggleOptionValue(a_option, allowdebugstatus)
	endIf
endEvent

Event OnOptionDefault(Int a_option)
	if a_option == ENableAutoSavesIndex
		CASMQuest.EnableAutoSaves = true
		SetToggleOptionValue(a_option, true)
	elseIf a_option == SaveGapIndex
		CASMQuest.SaveGapAsMinutes = 5.0
		SetSliderOptionValue(a_option, 5.0, "{0}")
	elseIf a_option == UseRealAutosavesIndex
		CASMQuest.UseRealAutosaves = false
		SetToggleOptionValue(a_option, false)
	elseIf a_option == SaveInCombatIndex
		CASMQuest.SaveInCombat = false
		SetToggleOptionValue(a_option, false)
	elseIf a_option == SaveWhileSneakingIndex
		CASMQuest.SaveWhileSneaking = true
		SetToggleOptionValue(a_option, true)
	elseIf a_option == SaveKeyEnableIndex
		CASMQuest.EnableQuickSaveKey = true
		SetToggleOptionValue(a_option, true)
	elseIf a_option == SaveKeyIndex
		CASMQuest.SaveKey = 62
		SetKeyMapOptionValue(a_option, 62)
	elseIf a_option == LoadKeyEnableIndex
		CASMQuest.EnableQuickLoadKey = true
		SetToggleOptionValue(a_option, true)
	elseIf a_option == LoadKeyIndex
		CASMQuest.LoadKey = 66
		SetKeyMapOptionValue(a_option, 66)
	elseIf a_option == cooldownt
		cooldowntime.SetValueInt(1)
		SetSliderOptionValue(a_option, 1.0, "{0}")
	elseIf a_option == SaveCountMaxIndex
		CASMQuest.SaveCountMax = 5
		SetSliderOptionValue(a_option, 5.0, "{0}")
	elseIf a_option == startcombat
		startcombatstatus = false
		SetFlag(oncombatbegin, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == endcombat
		endcombatstatus = false
		SetFlag(oncombatfinale, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == onenterindoor
		onenterindoorstatus = false
		SetFlag(onindoorenter, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == spellsave
		spellsavestatus = false
		SetFlag(OnSpellFire, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == sleepysave
		sleepysavestatus = false
		SetFlag(onsleepdone, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == fasttrip
		fasttripstatus = false
		SetFlag(onfasttravel, false)
		SetToggleOptionValue(a_option, false)
	elseIf a_option == allowdebug
		allowdebugstatus = false
		casmdebug.SetValueInt(5)
		SetToggleOptionValue(a_option, false)
	endIf
EndEvent

String function GetCustomControl(Int a_keyCode)
	if a_keyCode == CASMQuest.SaveKey
		return "CASM Save Game"
	elseIf a_keyCode == CASMQuest.LoadKey
		return "CASM Load Game"
	endIf
	return ""
endFunction

Event OnOptionKeyMapChange(Int a_option, Int a_keyCode, String a_conflictControl, String a_conflictName)
	Bool SetKey = true
	if a_conflictControl != ""
		String ConflictMessage
		if a_conflictName != ""
			ConflictMessage = "$CASM_KeyConflict{" + a_conflictControl + " (" + a_conflictName + ")}"
		else
			ConflictMessage = "$CASM_KeyConflict{" + a_conflictControl + "}"
		endIf
		SetKey = ShowMessage(ConflictMessage, true, "$Yes", "$No")
	endIf
	if SetKey
		if a_option == SaveKeyIndex
			CASMQuest.SaveKey = a_keyCode
		elseIf a_option == LoadKeyIndex
			CASMQuest.LoadKey = a_keyCode
		endIf
		SetKeyMapOptionValue(a_option, a_keyCode)
	endIf
endEvent
