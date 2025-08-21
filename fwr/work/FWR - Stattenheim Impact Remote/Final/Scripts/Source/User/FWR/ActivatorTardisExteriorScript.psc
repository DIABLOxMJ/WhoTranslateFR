ScriptName FWR:ActivatorTardisExteriorScript extends ObjectReference

;-- Properties --------------------------------------
string Property DoorAnim = "Forward" Auto
Sound Property DoorSound Auto
Key Property fwrKeyTardis Auto Const
fwr:questthemescript Property fwrQuestTheme Auto
fwr:questsystemscript Property fwrQuestSystems Auto
fwr:questlocationscript Property fwrQuestLocs Auto

;-- Variables ---------------------------------------
int iTimerEnter = 1

;-- Functions ---------------------------------------

Event OnActivate(ObjectReference akActionRef)
	If (akActionRef == Game.GetPlayer() as ObjectReference)
		If (Game.GetPlayer().GetItemCount(fwrKeyTardis as Form) >= 1)
			If (fwrQuestSystems.bRepairing == False)
				Self.PlayGamebryoAnimation(DoorAnim, True, 0 as float)
				Self.StartTimer(0.5, iTimerEnter)
				DoorSound.Play(Self as ObjectReference)
			Else
				fwrQuestSystems.fwrMsgTardisExteriorRepairing.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
			EndIf
		Else
			fwrQuestSystems.fwrMsgTardisExteriorNoKey.Show(0, 0, 0, 0, 0, 0, 0, 0, 0)
		EndIf
	EndIf
EndEvent

Event OnTimer(int aiTimerID)
	If (aiTimerID == iTimerEnter)
		fwrQuestTheme.EnterTARDIS()
	EndIf
EndEvent

Event OnLoad()
	If (fwrQuestTheme.Exterior.Shell == Self as ObjectReference)
		If (!Self.IsDisabled())
			If (fwrQuestSystems.bRepairing || fwrQuestSystems.bTriggerRepair)
				fwrQuestSystems.fwrTardisRepairFXS.Play(Self as ObjectReference, (-1) as float)
				fwrQuestSystems.fwrTardisDamageFXS.Stop(Self as ObjectReference)
			ElseIf (fwrQuestSystems.iShell <= 10)
				fwrQuestSystems.fwrTardisRepairFXS.Stop(Self as ObjectReference)
				fwrQuestSystems.fwrTardisDamageFXS.Play(Self as ObjectReference, (-1) as float)
			Else
				fwrQuestSystems.fwrTardisDamageFXS.Stop(Self as ObjectReference)
				fwrQuestSystems.fwrTardisRepairFXS.Stop(Self as ObjectReference)
			EndIf
			float fAng = fwrQuestLocs.CurrentLocation.Marker.GetAngleZ()
			fwrQuestTheme.Exterior.Shell.SetAngle(0 as float, 0 as float, fAng)
            ; if the global variable in the stattenheim impact mod either doesn't exist, or it does exist and is not equal to 2.0, then move to nearest navmesh location on load
            If Game.GetFormFromFile(0x802, "FWR - Stattenheim Impact.esp") == None || (Game.GetFormFromFile(0x802, "FWR - Stattenheim Impact.esp") as GlobalVariable).GetValue() != 2.0
                fwrQuestTheme.Exterior.Shell.MoveToNearestNavmeshLocation()
            EndIf
		EndIf
	EndIf
EndEvent
