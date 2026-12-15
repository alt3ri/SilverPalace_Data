local s_CSM_IntelCenter_GameMainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IntelCenter_GameMainUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GameplayEntryUI,
    AudioID = 0
  })
end

function s_CSM_IntelCenter_GameMainUI:OnUnInitialize()
end

function s_CSM_IntelCenter_GameMainUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.ViewModel:OpenWidget("UMG_Intelligence_Center_Game_Main")
end

function s_CSM_IntelCenter_GameMainUI:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_Intelligence_Center_Game_Main")
  local SysEntranceUI = self.ParentSubModule:GetSubModuleSystem("SysEntranceUI")
  if not SysEntranceUI or not SysEntranceUI:GetbKeepMainUI() then
  end
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.GameplayEntryUI, {IsNeedOpenTopUI = true})
  end
end

function s_CSM_IntelCenter_GameMainUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_IntelCenter_GameMainUI
