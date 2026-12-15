local s_BW_WPCUI_CreditUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_WPCUI_CreditUI:OnUnInitialize()
end

function s_BW_WPCUI_CreditUI:OnConstruct()
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterCredit)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  self.CreditModule = self:GetOtherSubModule("WantedPosterCredit")
end

function s_BW_WPCUI_CreditUI:OnInitialize()
end

function s_BW_WPCUI_CreditUI:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_BW_WPCUI_CreditUI:OnSystemFunctionConstruct(Params, WaitingList)
end

function s_BW_WPCUI_CreditUI:OnSystemFunctionActive(params)
  self.SwitcherHandle = params.SwitcherHandle
  if self.CreditModule then
    self.CreditModule:OnCreditRefreshRedDotChange()
  end
  self.ViewModel:OpenWidget("UMG_WPUI_WeeklyPoints")
end

function s_BW_WPCUI_CreditUI:OnSystemFunctionDeActive(param)
  self.ViewModel:CloseWidget("UMG_WPUI_WeeklyPoints")
end

function s_BW_WPCUI_CreditUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_BW_WPCUI_CreditUI
