local SM_WP_AdventureUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_AdventureUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_AdventureUI/SMC_WP_AdventureUI"):New()
SM_WP_AdventureUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_AdventureUI/SL_WP_AdventureUI"):New()

function SM_WP_AdventureUI:OnInitialize(MainModuleConfig)
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterAdventureUI)
  if self.SystemHandle then
    self.SystemHandle:RegisterOnSystemFunctionActive(self, self.OnWPAdventureActive)
    self.SystemHandle:RegisterOnSystemFunctionDeActive(self, self.OnWPAdventureDeActive)
  end
end

function SM_WP_AdventureUI:OnUnInitialize()
  if self.SystemHandle then
    self.SystemHandle:UnRegisterOnSystemFunctionActive()
    self.SystemHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_WP_AdventureUI:OnWPAdventureActive(Params)
  self.SwitchHandle = Params.SwitcherHandle
  self:OpenWidget("UMG_WP_AdventurePanel_V2")
  self.AdvUISys = self:GetSubModuleSystem("AdventureUIMain")
  if self.AdvUISys then
    self.AdvUISys:GeneratedDialogList()
  end
end

function SM_WP_AdventureUI:OnWPAdventureDeActive()
  self:CloseWidget("UMG_WP_AdventurePanel_V2")
end

function SM_WP_AdventureUI:ExitSystem()
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExit()
    self.SwitchHandle = nil
  end
end

return SM_WP_AdventureUI
