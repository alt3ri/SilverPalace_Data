local SM_S_SneakGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_SneakGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_SneakGameplay/SMC_S_SneakGameplay"):New()
SM_S_SneakGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_SneakGameplay/SL_S_SneakGameplay"):New()

function SM_S_SneakGameplay:OnConstruct(WaitingList)
  local SystemParameters = self.MainModule:GetCurrentSwitcherParamTable()
  self.OwnerSystem = SystemParameters.OwnerSystem
  self.OwnerSystem.GameplayImpl = self.SubSystems.SneakGameplay
  self.SubSystems.SneakGameplay.GameplayID = SystemParameters.GameplayID
end

function SM_S_SneakGameplay:OnInitialize(WaitingList)
end

function SM_S_SneakGameplay:OnUnInitialize()
end

function SM_S_SneakGameplay:OnSubModuleActive(WaitingList)
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Jump, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SneakGameplay)
end

function SM_S_SneakGameplay:GetAlertValue(InstanceID)
  return self.SubSystems.SneakGameplay:GetAlertValue(InstanceID)
end

return SM_S_SneakGameplay
