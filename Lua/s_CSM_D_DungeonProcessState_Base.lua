local s_CSM_D_DungeonProcessState_Base = {}

function s_CSM_D_DungeonProcessState_Base:OnConstruct(OwnerSystem)
  self.OwnerSystem = OwnerSystem
  self.bCompleted = false
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  self.Name = "DungeonProcessState_Base"
end

function s_CSM_D_DungeonProcessState_Base:OnEnter()
end

function s_CSM_D_DungeonProcessState_Base:IsCompleted()
  return self.bCompleted
end

function s_CSM_D_DungeonProcessState_Base:OnExit()
end

function s_CSM_D_DungeonProcessState_Base:OnTick(DeltaTime)
end

function s_CSM_D_DungeonProcessState_Base:HandleEvent(EventName)
  return self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
end

function s_CSM_D_DungeonProcessState_Base:OnDestroy()
  self.OwnerSystem = nil
  self.Name = ""
  self.bCompleted = false
end

function s_CSM_D_DungeonProcessState_Base:OnEstablish()
end

return s_CSM_D_DungeonProcessState_Base
