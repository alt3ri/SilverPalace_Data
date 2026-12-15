local SM_BW_WantedPosterTalentUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_WantedPosterTalentUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/SMC_BW_WantedPosterTalentUI"):New()
SM_BW_WantedPosterTalentUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/SL_BW_WantedPosterTalentUI"):New()

function SM_BW_WantedPosterTalentUI:OnInitialize(MainModuleConfig)
  self.SFC_Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_WP_TalentUI)
  if self.SFC_Handle ~= nil then
    self.SFC_Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SFC_Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_BW_WantedPosterTalentUI:OnUnInitialize()
  if self.SFC_Handle ~= nil then
    self.SFC_Handle:UnRegisterOnSystemFunctionActive()
    self.SFC_Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_BW_WantedPosterTalentUI:OnSystemFunctionActive(param)
  self.SwitcherHandle = param.SwitcherHandle
  local TreeID = param.ActiveParams.Normal.TreeID
  local WPTalentUISystem = self:GetSubModuleSystem("WantedPosterTalentUI")
  WPTalentUISystem:SetTalentID(TreeID)
  self:OpenWidget("UMG_WP_TalentTree_Main")
end

function SM_BW_WantedPosterTalentUI:OnSystemFunctionDeActive(param)
  self:CloseWidget("UMG_WP_TalentTree_Main")
end

function SM_BW_WantedPosterTalentUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_BW_WantedPosterTalentUI
