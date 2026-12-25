scriptName CASMUpdate extends ReferenceAlias
{CASM 2 - player alias: event saves.
 2 fixes:
 - Tells the MCM menu about every game load, so it can register itself again.
 - The message and the waiting time only apply when a save is really made.}

casm Property CASMQuest Auto
Actor Property PlayerRef Auto

GlobalVariable Property NumberSaves Auto
GlobalVariable Property oncombatbegin Auto
GlobalVariable Property oncombatfinale Auto
GlobalVariable Property onindoorenter Auto
GlobalVariable Property onindoorexit Auto
GlobalVariable Property OnSpellFire Auto
GlobalVariable Property casmdebug Auto
GlobalVariable Property onsleepdone Auto
GlobalVariable Property onfasttravel Auto

Float Time
Float SpTime

Event OnInit()
	if !CASMQuest
		CASMQuest = self.GetOwningQuest() as CASM
	endIf
	Time = Game.GetRealHoursPassed()
	SpTime = Game.GetRealHoursPassed() - 0.07788
	self.StartUp()
endEvent

Event OnPlayerLoadGame()
	self.StartUp()
	; same job as SkyUI's SKI_PlayerLoadGameAlias, which was attached to the
	; quest by mistake and can only work on a player alias
	CASMConfigMenu ConfigMenu = self.GetOwningQuest() as CASMConfigMenu
	if ConfigMenu
		ConfigMenu.OnGameReload()
	endIf
endEvent

Function StartUp()
	if !CASMQuest
		CASMQuest = self.GetOwningQuest() as CASM
	endIf
	CASMQuest.OnVersionUpdate(2.0)

	RegisterForActorAction(1)  ; spell cast
	RegisterForActorAction(2)  ; spell fire
	RegisterForActorAction(7)  ; draw begin
	RegisterForActorAction(8)  ; draw end
	RegisterForActorAction(9)  ; sheathe begin
	RegisterForActorAction(10) ; sheathe end
	RegisterForSleep()
EndFunction

Event OnActorAction(int actionType, Actor akActor, Form source, int slot)
	if akActor != PlayerRef
		return
	endIf
	Float Now = Game.GetRealHoursPassed()
	if (Now - Time) <= 0.001298
		return
	endIf

	if (actionType == 7 || actionType == 8) && oncombatbegin.GetValueInt() == 5
		if CASMQuest.EventSave("saving on drawn")
			Time = Now
		endIf
	elseIf (actionType == 9 || actionType == 10) && oncombatfinale.GetValueInt() == 5
		if CASMQuest.EventSave("saving on put away")
			Time = Now
		endIf
	elseIf (actionType == 1 || actionType == 2) && OnSpellFire.GetValueInt() == 5
		if (Now - SpTime) > 0.07788
			if CASMQuest.EventSave("saving on spell casting")
				SpTime = Now
				Time = Now
			endIf
		endIf
	endIf
EndEvent

Event OnLocationChange(Location akOldLoc, Location akNewLoc)
	if onindoorenter.GetValueInt() == 5
		CASMQuest.EventSave("saving on new location")
	endIf
endEvent

Event OnSleepStart(float afSleepStartTime, float afDesiredSleepEndTime)
	if onsleepdone.GetValueInt() == 5
		CASMQuest.EventSave("saving on sleep")
	endIf
EndEvent

Event OnPlayerFastTravelEnd(float afTravelGameTimeHours)
	if onfasttravel.GetValueInt() == 5
		CASMQuest.EventSave("saving on fast travel")
	endIf
endEvent
