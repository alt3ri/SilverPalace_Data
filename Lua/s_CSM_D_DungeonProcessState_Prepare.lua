local s_CSM_D_DungeonProcessState_Prepare = _SP.MakeClass("Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base")

function s_CSM_D_DungeonProcessState_Prepare:OnConstruct(OwnerSystem)
  self.Super.Super:OnConstruct(OwnerSystem)
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Prepare
  self.Name = "DungeonProcessState_Prepare"
end

function s_CSM_D_DungeonProcessState_Prepare:OnEnter()
  _SP.Logger.Log("[DungeonProcessPrepare]:Enter")
  if self.OwnerSystem.DungeonGameplayPrepare then
    self.OwnerSystem.DungeonGameplayPrepare.Func(self.OwnerSystem.DungeonGameplayPrepare.LuaObj)
  else
    self.bCompleted = true
  end
end

function s_CSM_D_DungeonProcessState_Prepare:OnExit()
  _SP.Logger.Log("[DungeonProcessPrepare]:exit")
  self.bCompleted = false
end

function s_CSM_D_DungeonProcessState_Prepare:HandleEvent(EventName)
  local NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  if self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.NextState == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Enter
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Quit == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  elseif self.OwnerSystem.SubModuleConfig.DungeonProcessEvents.Timeout == EventName then
    NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Leave
  end
  _SP.Logger.Log(string.format("[DungeonProcessPrepare]:Handle Event, EventName=%d, NextState=%d", EventName, NextState))
  return NextState
end

return s_CSM_D_DungeonProcessState_Prepare
