local SM_S_SpecialShootingGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_SpecialShootingGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_SpecialShootingGameplay/SMC_S_SpecialShootingGameplay"):New()
SM_S_SpecialShootingGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_SpecialShootingGameplay/SL_S_SpecialShootingGameplay"):New()

function SM_S_SpecialShootingGameplay:OnConstruct(MainModuleConfig)
  local SystemParameters = self.MainModule:GetCurrentSwitcherParamTable()
  self.OwnerSystem = SystemParameters.OwnerSystem
  self.OwnerSystem.GameplayImpl = self.SubSystems.SpecialShootingSystem
  self.SubSystems.SpecialShootingSystem.GameplayID = SystemParameters.GameplayID
end

function SM_S_SpecialShootingGameplay:OnInitialize(MainModuleConfig)
end

function SM_S_SpecialShootingGameplay:OnUnInitialize()
end

return SM_S_SpecialShootingGameplay
