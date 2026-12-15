local s_CSM_DUI_Death = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DUI_Death:OnConstruct()
end

function s_CSM_DUI_Death:OnInitialize()
  self.SystemControllerHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.DeathUI)
  if self.SystemControllerHandle ~= nil then
    self.SystemControllerHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemControllerHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function s_CSM_DUI_Death:OnUnInitialize()
  if self.SystemControllerHandle ~= nil then
    self.SystemControllerHandle:UnRegisterOnSystemFunctionActive()
    self.SystemControllerHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemControllerHandle = nil
  end
end

function s_CSM_DUI_Death:OnClear()
end

function s_CSM_DUI_Death:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local DeathUIParam = Params.ActiveParams and Params.ActiveParams.DeathUI
  if not DeathUIParam then
    _SP.Logger.LogWarn("s_CSM_DUI_Death:OnSystemFunctionActive: Params.ActiveParams.DeathUI is nil")
    return
  end
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Death_Settlement_V2")
  if LuaObject then
    LuaObject:SetGiftDeathUIParam(DeathUIParam)
    self.ViewModel:OpenWidget("UMG_Death_Settlement_V2")
  end
end

function s_CSM_DUI_Death:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_Death_Settlement_V2")
end

function s_CSM_DUI_Death:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_DUI_Death
