local MainModule_DungeonTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_DungeonTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_DungeonTest/MainModuleConfig_DungeonTest"):New()
MainModule_DungeonTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SubModuleList_DungeonTest"):New()

function MainModule_DungeonTest:OnConstruct(FromModule, ToModule)
end

function MainModule_DungeonTest:OnInitialize(FromModule, ToModule)
  local BattleCommon = self:GetSubModule("BattleCommon")
  if not BattleCommon then
    _SP.Logger.LogError("MainModule_DungeonTest:OnInitialize() BattleCommon is nil")
    return
  end
  local AdaptiveDifficultySystem = BattleCommon:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    _SP.Logger.LogError("MainModule_DungeonTest:OnInitialize() AdaptiveDifficultySystem is nil")
    return
  end
  self.AdaptiveDifficultySystem = AdaptiveDifficultySystem
  self.bAdaptiveDifficultySystemWasEnabled = AdaptiveDifficultySystem:IsSystemEnabled()
  AdaptiveDifficultySystem:SetSystemEnabled(false)
end

function MainModule_DungeonTest:OnUnInitialize()
  if self.AdaptiveDifficultySystem and self.bAdaptiveDifficultySystemWasEnabled ~= nil then
    self.AdaptiveDifficultySystem:SetSystemEnabled(self.bAdaptiveDifficultySystemWasEnabled)
  end
  self.AdaptiveDifficultySystem = nil
  self.bAdaptiveDifficultySystemWasEnabled = nil
end

function MainModule_DungeonTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

return MainModule_DungeonTest
