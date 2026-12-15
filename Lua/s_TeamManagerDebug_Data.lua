local s_TeamManagerDebug_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_TeamManagerDebug_Data:OnConstruct()
  _SP.Logger.Log("============>s_TeamManagerDebug_Data:OnConstruct")
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function s_TeamManagerDebug_Data:OnUnInitialize()
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
end

function s_TeamManagerDebug_Data:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if self.ParentSubModule.MainModule.SubModules.BattleAttribute.SubSystems.MainData then
    self.ParentSubModule.MainModule.SubModules.BattleAttribute.SubSystems.MainData:SetDebugMode()
  end
end

function s_TeamManagerDebug_Data:ReSetPlayerDetailData_CharacterData()
end

return s_TeamManagerDebug_Data
