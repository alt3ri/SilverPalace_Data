local SM_Common_MailUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_MailUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MailUI/SMC_Common_MailUI"):New()
SM_Common_MailUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MailUI/SL_Common_MailUI"):New()

function SM_Common_MailUI:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MailUI)
  if self.Handle then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "MailUI")
end

function SM_Common_MailUI:OnUnInitialize()
  if self.Handle then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_MailUI:OnSubModuleActive()
end

function SM_Common_MailUI:OnSubModuleClear()
end

function SM_Common_MailUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self:OpenWidget("UMG_Mail_Main")
end

function SM_Common_MailUI:OnSystemFunctionDeActive()
  self:CloseWidget("UMG_Mail_Main_Panel")
  self:CloseWidget("UMG_Mail_Main")
end

function SM_Common_MailUI:OnCloseUI(...)
  local params = {
    ...
  }
  local SystemFunctionGroup_From = params[2]
  local stepName = params[5]
  if "MailUI" == SystemFunctionGroup_From and "SwitchStep_FadeInToBlack" == stepName then
    self:CloseWidget("UMG_Mail_Main_Panel")
    self:CloseWidget("UMG_Mail_Main")
  end
end

function SM_Common_MailUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_MailUI:NeedAutoTickSystem()
  return true
end

return SM_Common_MailUI
