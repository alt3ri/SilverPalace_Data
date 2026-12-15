local s_CSM_BC_ElementStateManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_BC_ElementStateManager.ElementStateConfigPath = "/Game/LogicRes/Configs/DataAsset/DA_ElementStateManagerConfig.DA_ElementStateManagerConfig"

function s_CSM_BC_ElementStateManager:OnInitialize(WaitingList)
  self.BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("s_CSM_BC_ElementStateManager: BattleField module is nil")
    return
  end
  self.StartBattleFieldHandle = self.BattleFieldModule:RegisterOnStartBattleField(self, self.OnBattleFieldStart)
  self.FinishBattleFieldHandle = self.BattleFieldModule:RegisterOnFinishBattleField(self, self.OnBattleFieldFinish)
end

function s_CSM_BC_ElementStateManager:OnUnInitialize()
  self:UnloadElementStateConfig()
  if self.BattleFieldModule ~= nil then
    self.BattleFieldModule:UnregisterOnStartBattleField(self.StartBattleFieldHandle)
    self.BattleFieldModule:UnregisterOnFinishBattleField(self.FinishBattleFieldHandle)
  end
  self.StartBattleFieldHandle = nil
  self.FinishBattleFieldHandle = nil
  self.BattleFieldModule = nil
end

function s_CSM_BC_ElementStateManager:OnBattleFieldStart(BattleFieldID)
  if self.BattleFieldModule == nil then
    return
  end
  local BattleFieldSystem = self.BattleFieldModule.SubSystems.BattleFieldSystem
  if nil ~= BattleFieldSystem and nil ~= BattleFieldSystem.UEBattleFieldSystem then
    BattleFieldSystem.UEBattleFieldSystem:AsyncLoadElementStateConfig(self.ElementStateConfigPath)
  else
    _SP.Logger.LogError("s_CSM_BC_ElementStateManager: BattleFieldSystem is nil")
  end
end

function s_CSM_BC_ElementStateManager:OnBattleFieldFinish(BattleFieldID)
  self:UnloadElementStateConfig()
end

function s_CSM_BC_ElementStateManager:UnloadElementStateConfig()
  if self.BattleFieldModule == nil then
    return
  end
  local BattleFieldSystem = self.BattleFieldModule.SubSystems.BattleFieldSystem
  if nil ~= BattleFieldSystem and nil ~= BattleFieldSystem.UEBattleFieldSystem then
    BattleFieldSystem.UEBattleFieldSystem:DestroyElementStateManager()
    BattleFieldSystem.UEBattleFieldSystem:UnloadElementStateConfig()
  end
end

return s_CSM_BC_ElementStateManager
