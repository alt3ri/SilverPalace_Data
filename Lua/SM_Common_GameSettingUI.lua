local SM_Common_GameSettingUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GameSettingUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GameSettingUI/SMC_Common_GameSettingUI"):New()
SM_Common_GameSettingUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GameSettingUI/SL_Common_GameSettingUI"):New()

function SM_Common_GameSettingUI:OnInitialize(MainModuleConfig)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.LoginV1 or _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    return
  end
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GameSettingUI)
  if self.Handle then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "GameSettingUI")
end

function SM_Common_GameSettingUI:OnUnInitialize()
  if self.Handle then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_GameSettingUI:OnSubModuleActive()
end

function SM_Common_GameSettingUI:OnSubModuleClear()
end

function SM_Common_GameSettingUI:OnSystemFunctionActive(params)
  self.SwitcherHandle = params.SwitcherHandle
  if params.ActiveParams.SystemJump and _SP.SPUtil.CountTableNum(params.ActiveParams.SystemJump.IntArgs) > 0 and type(params.ActiveParams.SystemJump.IntArgs[1]) == "number" then
    local SettingUISystem = self:GetSubModuleSystem("GameSettingUI")
    if SettingUISystem then
      SettingUISystem:SetBelongID(params.ActiveParams.SystemJump.IntArgs[1])
      if type(params.ActiveParams.SystemJump.IntArgs[2]) == "number" then
        SettingUISystem:SetTargetTabID(params.ActiveParams.SystemJump.IntArgs[2])
      end
    end
  end
  self:OnOpenUI()
end

function SM_Common_GameSettingUI:OnOpenUI()
  _SP.OtherSettingSystem:OnSyncSocialSettings()
  _SP.GameSettingSystem:UpdateOption()
  self:OpenWidget("UMG_Setting_Main")
end

function SM_Common_GameSettingUI:OnSystemFunctionDeActive()
  self:CloseWidget("UMG_Setting_Main")
end

function SM_Common_GameSettingUI:OnCloseUI(...)
  local params = {
    ...
  }
  local SystemFunctionGroup_From = params[2]
  local stepName = params[5]
  if "GameSettingUI" == SystemFunctionGroup_From and "SwitchStep_FadeInToBlack" == stepName then
    self:CloseWidget("UMG_Setting_Main")
  end
end

function SM_Common_GameSettingUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_GameSettingUI
