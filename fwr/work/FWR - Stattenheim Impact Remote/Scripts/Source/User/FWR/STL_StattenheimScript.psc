ScriptName FWR:STL_StattenheimScript extends ObjectReference

;-- Properties --------------------------------------
Sound Property STL_FW_ExtLanding Auto Const
Sound Property STL_FW_ExtLaunch Auto Const
Activator Property STL_Marker Auto Const
{ Currently Unused }
ObjectReference Property StattenheimMarker Auto Const
{ Marker for Location Info. Used to 'trick' TARDIS into thinking it's at a valid location }
Weapon Property StattenheimRemote Auto Const
{ Give back beacon if not triggered }
Message Property ErrorNote0 Auto Const
{ Error for Comms System damage }
Message Property ErrorNote1 Auto Const
{ Error for Main Drive broken }
Message Property ErrorNote2 Auto Const
{ TARDIS is already inflight; or 'grounded' }
Message Property ErrorNote3 Auto Const
{ Error for invalid locations }
Message Property ErrorNoteRefuel Auto Const
{ Error for no fuel }
Message Property ErrorNoteRefuel1 Auto Const
{ Error for refuelling }
Explosion Property TeleportFXExplosion Auto Const
Weapon Property StattenheimImpactBeacon Auto
GlobalVariable Property fwrGlobalStattenheimConfig Auto

;-- Variables ---------------------------------------
fwr:questflightscript fwrQuestFlight
fwr:questlocationscript:loc StattenheimLoc

;-- Functions ---------------------------------------

Function SpawnTea()
	If (Game.IsPluginInstalled("ccfsvfo4003-slocum.esl"))
		LeveledItem fwCupOfTea = Game.GetFormFromFile(2318, "ccfsvfo4003-slocum.esl") as LeveledItem
		Self.PlaceAtMe(TeleportFXExplosion as Form, 1, False, False, True)
		Self.PlaceAtMe(fwCupOfTea as Form, 1, False, False, True)
		Utility.Wait(1 as float)
	EndIf
EndFunction

; function used instead of duplicating the multi-line code 6 times, easier to fix mistakes
Function AddBeaconToPlayer()
    If self.GetBaseObject() == game.GetFormFromFile(0xF9D, "FWR - Stattenheim.esp") ; should be true only if the regular beacon is thrown, can import as a property instead of GetFormFromFile
        Game.GetPlayer().AddItem(StattenheimRemote as Form, 1, False)
    Else
        Game.GetPlayer().AddItem(StattenheimImpactBeacon, 1, False) ; should only happen if the impact version is used
    EndIf
EndFunction

; should probably use OnActivate for most of this stuff, maybe with a Self.Activate function call with the player as the one doing the activation at the end of OnInit to trigger it (unless the trigger is automatic). Only reason I can think of to do this way is to attempt to ensure the game pauses all other processing to complete this.
Event OnInit()
    If fwrGlobalStattenheimConfig == None
        fwrGlobalStattenheimConfig = (Game.GetFormFromFile(0x802, "FWR - Stattenheim Impact.esp") as GlobalVariable )
    EndIf
    fwrQuestFlight = Game.GetFormFromFile(10122, "FWR.esm") as fwr:questflightscript ; unaltered, but could have imported the GetFormFromFile function call part as a property, as long as FWR.esm is a master
	If (fwrQuestFlight.fwrQuestSystems.sComms.Destroyed == True)
		Self.SpawnTea()
		ErrorNote0.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
        AddBeaconToPlayer()
	ElseIf (fwrQuestFlight.fwrQuestSystems.sNavigation.Destroyed == True)
		Self.SpawnTea()
		ErrorNote1.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
		AddBeaconToPlayer()
	ElseIf (fwrQuestFlight.fwrQuestSystems.bRefuelling)
        Self.SpawnTea() ; was missing in the original script
		ErrorNoteRefuel1.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
		AddBeaconToPlayer()
	ElseIf (fwrQuestFlight.fwrQuestSystems.iFuel <= 15)
		Self.SpawnTea()
		ErrorNoteRefuel.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
		fwrQuestFlight.fwrQuestSystems.bRefuelling = True
		fwrQuestFlight.fwrQuestSystems.ToggleRefuel(True)
        AddBeaconToPlayer() ; was also missing in original, altered to use the function instead
	ElseIf (fwrQuestFlight.GetState() == "AtRest") && (Game.GetFormFromFile(0x15DAB, "FWR.esm") as Quest).IsCompleted() ; added a check to make sure the tutorial quest "To Be Exiles...?" is done before summoning the TARDIS, to prevent a glitch with summoning it before the player 1st equips the fobwatch, and after the main drive is repaired
		FormList BlockedLocations = Game.GetFormFromFile(294314, "FWR.esm") as FormList ; also unaltered, but could have imported as a property as long as FWR.esm is a master
		int iIndex = 0
		int iSize = BlockedLocations.GetSize()
		While (iIndex < iSize)
			If (BlockedLocations.GetAt(iIndex) as Location == Self.GetCurrentLocation())
				Self.SpawnTea()
				ErrorNote3.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
				AddBeaconToPlayer()
				Self.Disable(False)
				Self.DeleteWhenAble()
				Self.Delete()
				return 
			EndIf
			iIndex += 1
		EndWhile
		fwrQuestFlight.GotoState("grounded")
        fwrQuestFlight.fwrQuestLocs.LastLocation = fwrQuestFlight.fwrQuestLocs.CurrentLocation ; for use with Fast Return
        Float iConfig = 1.0 ; default to just the nearest navmesh location
        If fwrGlobalStattenheimConfig != None ; if this can't be found, just use the default
            iConfig = fwrGlobalStattenheimConfig.GetValue() ; can be 0.0, 1.0, or 2.0
        EndIf
        If iConfig != 2.0
            Self.MoveToNearestNavMeshLocation()
            If iConfig == 0.0
                Float[] fSafeSpot = Self.GetSafePosition(2048.0, 100.0) ; get a safe spot of 100 units radius within 2048 units of the nearest navmesh location
                If fSafeSpot.Length == 3 ; if the safe position exists, move to it, otherwise use last position (nearest navmesh location)
                    Self.SetPosition(fSafeSpot[0], fSafeSpot[1], fSafeSpot[2])
                EndIf
            EndIf
        EndIf
		Self.SetAngle(0 as float, 0 as float, Self.GetAngleZ() + Self.GetHeadingAngle(Game.GetPlayer() as ObjectReference))
		If (Self.VworpTo())
			If (!fwrQuestFlight.fwrQuestSystems.bHarmonyEye)
				fwrQuestFlight.fwrQuestSystems.iFuel = fwrQuestFlight.fwrQuestSystems.iFuel - Utility.RandomInt(5, 15)
			EndIf
		EndIf
	Else
		Self.SpawnTea()
		ErrorNote2.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
		AddBeaconToPlayer()
	EndIf
	Self.Disable(False)
	Self.DeleteWhenAble()
	Self.Delete()
EndEvent

bool Function VworpTo()
	ObjectReference Exterior = fwrQuestFlight.fwrQuestTheme.Exterior.Shell
	StattenheimMarker.Moveto(Self as ObjectReference, 0, 0, 0, True)
	If (Exterior.Is3DLoaded() && !Exterior.IsDisabled())
		Self.TRemat(False)
	EndIf
	Exterior.Disable(False)
	Exterior.Moveto(Self as ObjectReference, 0, 0, 0, True)
	return Self.TRemat(True)
EndFunction

bool Function TRemat(bool Remat)
	fwrQuestFlight.fwrQuestTheme.bChangeExterior = fwrQuestFlight.fwrQuestTheme.bRandomize || fwrQuestFlight.fwrQuestTheme.bChangeExterior
	ObjectReference Exterior = fwrQuestFlight.fwrQuestTheme.Exterior.Shell
	fwrQuestFlight.fwrQuestLocs.CurrentLocation = new fwr:questlocationscript:loc
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.ID = -1
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.Name = "Stattenheim Remote Summoning Beacon"
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.Area = StattenheimMarker.GetCurrentLocation()
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.Marker = StattenheimMarker
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.MapMarker = None
	fwrQuestFlight.fwrQuestLocs.CurrentLocation.AllowFollowers = True
	If (Remat)
		If (fwrQuestFlight.fwrQuestSystems.bHomingBeacon)
			fwrQuestFlight.fwrQuestSystems.HomingBeaconTransmitter.GetReference().Moveto(fwrQuestFlight.fwrQuestTheme.Exterior.Shell, 0 as float, 0 as float, 0 as float, True)
		EndIf
		Exterior.BlockActivation(True, True)
		Utility.Wait(0.5)
		STL_FW_ExtLanding.Play(StattenheimMarker)
		Utility.Wait(8 as float)
		Exterior.EnableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(1.5)
		Exterior.EnableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(2 as float)
		Exterior.EnableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(2 as float)
		Exterior.EnableNoWait(True)
		If (Game.GetPlayer().GetDistance(Exterior) < 50 as float)
			Exterior.Activate(Game.GetPlayer() as ObjectReference, False)
		EndIf
		Utility.Wait(4 as float)
		Exterior.BlockActivation(False, False)
		fwrQuestFlight.GotoState("AtRest")
		return True
	Else
		Exterior.BlockActivation(True, True)
		Utility.Wait(0.5)
		STL_FW_ExtLaunch.Play(StattenheimMarker)
		Utility.Wait(2 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(2 as float)
		Exterior.EnableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(1.5)
		Exterior.EnableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.DisableNoWait(True)
		Utility.Wait(1 as float)
		Exterior.EnableNoWait(True)
		Utility.Wait(0.5)
		Exterior.DisableNoWait(True)
		Utility.Wait(6 as float)
		Exterior.BlockActivation(False, False)
		return False
	EndIf
EndFunction
