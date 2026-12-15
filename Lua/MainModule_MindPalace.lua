local MainModule_MindPalace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_MindPalace.MainModuleConfig = _SP.MakeClass("Module/MainModule_MindPalace/MainModuleConfig_MindPalace"):New()
MainModule_MindPalace.SubModuleListConfig = _SP.MakeClass("Module/MainModule_MindPalace/SubModuleList_MindPalace"):New()

function MainModule_MindPalace:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_MindPalace:OnConstruct(...)
end

function MainModule_MindPalace:OnInitialize(FromModule, ToModule)
  self.ConfirmAndPauseModule = self:GetSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule then
    local PopupDialogParam = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.MindPalace,
      LuaObject = self,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParam)
  end
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Ride, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.MindPalace)
end

function MainModule_MindPalace:OnUnInitialize()
  if self.ConfirmAndPauseModule and self.PauseHandle then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
  self.ConfirmAndPauseModule = nil
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Ride, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.MindPalace)
end

function MainModule_MindPalace:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

function MainModule_MindPalace:PauseButtonCallBack(PauseButtonType)
  if PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("MainModule_MindPalace:PauseButtonCallBack Continue")
  elseif PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    _SP.Logger.Log("MainModule_MindPalace:PauseButtonCallBack Quit")
    self:OnClickedQuitMindPalace()
  end
end

function MainModule_MindPalace:OnClickedQuitMindPalace()
  self.SubModules.MindPalace.SubSystems.MindPalaceSystem:ExitMindPalace()
end

return MainModule_MindPalace
