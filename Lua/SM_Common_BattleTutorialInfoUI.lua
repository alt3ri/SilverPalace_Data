local SM_Common_BattleTutorialInfoUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleTutorialInfoUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleTutorialInfoUI/SMC_Common_BattleTutorialInfoUI"):New()
SM_Common_BattleTutorialInfoUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleTutorialInfoUI/SL_Common_BattleTutorialInfoUI"):New()

function SM_Common_BattleTutorialInfoUI:OnInitialize(MainModuleConfig)
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleTutorialInfoUI)
  if self.SystemFunctionHandle ~= nil then
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self._OnSystemFunctionActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self._OnSystemFunctionDeActive)
  end
end

function SM_Common_BattleTutorialInfoUI:OnUnInitialize()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionHandle = nil
  end
end

function SM_Common_BattleTutorialInfoUI:_OnSystemFunctionActive(params)
  self:OpenMainWidget()
end

function SM_Common_BattleTutorialInfoUI:_OnSystemFunctionDeActive(params)
  self:CloseMainWidget()
end

function SM_Common_BattleTutorialInfoUI:OpenMainWidget()
  local ViewModel = self:GetViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWarn("SM_Common_BattleTutorialInfoUI:OpenMainWidget ViewModel nil")
    return
  end
  ViewModel:OpenWidget("UMG_BattleTutorialInfo_Main")
end

function SM_Common_BattleTutorialInfoUI:CloseMainWidget()
  local ViewModel = self:GetViewModel()
  if nil == ViewModel then
    return
  end
  ViewModel:CloseWidget("UMG_BattleTutorialInfo_Main")
end

return SM_Common_BattleTutorialInfoUI
