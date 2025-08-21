ScriptName fwrStattenheimConfigTerminalScript Extends Terminal Hidden

GlobalVariable Property fwrGlobalStattenheimConfig Auto Const

Function Fragment_Terminal_00(ObjectReference akTerminalRef)
    fwrGlobalStattenheimConfig.SetValue(0.0)
EndFunction

Function Fragment_Terminal_01(ObjectReference akTerminalRef)
    fwrGlobalStattenheimConfig.SetValue(1.0)
EndFunction

Function Fragment_Terminal_02(ObjectReference akTerminalRef)
    fwrGlobalStattenheimConfig.SetValue(2.0)
EndFunction
