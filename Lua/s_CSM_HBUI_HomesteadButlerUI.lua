local s_CSM_HBUI_HomesteadButlerUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HBUI_HomesteadButlerUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HomesteadButlerUI,
    AudioID = 0
  })
end

function s_CSM_HBUI_HomesteadButlerUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_HBUI_HomesteadButlerUI:OnActive()
end

function s_CSM_HBUI_HomesteadButlerUI:OnClear(waitingList)
end

function s_CSM_HBUI_HomesteadButlerUI:OnUnInitialize()
end

function s_CSM_HBUI_HomesteadButlerUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.ViewModel:OpenWidget("UMG_RealtySystem_Invite_Main")
end

function s_CSM_HBUI_HomesteadButlerUI:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_RealtySystem_Invite_Main")
end

function s_CSM_HBUI_HomesteadButlerUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_HBUI_HomesteadButlerUI
