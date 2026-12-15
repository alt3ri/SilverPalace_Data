local SM_BW_CaseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_CaseUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CaseUI/SMC_BW_CaseUI"):New()
SM_BW_CaseUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CaseUI/SL_BW_CaseUI"):New()

function SM_BW_CaseUI:OnConstruct(MainModuleConfig)
  self.Delegate_SwitchBoard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OpenBoardSidebar = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ToUIopState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_AddBtnSelected = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_EnterDramaState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UIAnimStateEnter = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UIAnimStateExit = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CaseUIUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ClueDragOverEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AddBtnDisappearEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_CaseUI:NeedAutoTickSystem()
  return true
end

function SM_BW_CaseUI:OnInitialize(MainModuleConfig)
  self.CaseHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CaseBoard)
  if self.CaseHandle ~= nil then
    self.CaseHandle:RegisterOnSystemFunctionActive(self, self.OnCaseSystemFunctionActive)
    self.CaseHandle:RegisterOnSystemFunctionDeActive(self, self.OnCaseSystemFunctionDeActive)
  end
  self.ClueBoardHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard)
  if nil ~= self.ClueBoardHandle then
    self.ClueBoardHandle:RegisterOnSystemFunctionActive(self, self.OnClueBoardSystemFunctionActive)
    self.ClueBoardHandle:RegisterOnSystemFunctionDeActive(self, self.OnClueBoardSystemFunctionDeActive)
  end
end

function SM_BW_CaseUI:OnUnInitialize()
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard)
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CaseBoard)
end

function SM_BW_CaseUI:OnCaseSystemFunctionActive(Params)
  self.CaseSwitcherHandle = Params.SwitcherHandle
  self:GetViewModel():OpenWidget("UMG_CaseMain")
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
end

function SM_BW_CaseUI:OnCaseSystemFunctionDeActive(Params)
  self:GetViewModel():CloseWidget("UMG_CaseMain")
end

function SM_BW_CaseUI:OnClueBoardSystemFunctionActive(Params)
  self.ClueBoardSwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams and Params.ActiveParams.ClueBoard and Params.ActiveParams.ClueBoard.CaseID then
    self:SetCurrentCaseID(Params.ActiveParams.ClueBoard.CaseID)
  end
  self:GetViewModel():OpenWidget("UMG_ClueBoardMain")
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
end

function SM_BW_CaseUI:OnClueBoardSystemFunctionDeActive(Params)
  self:GetViewModel():CloseWidget("UMG_ClueBoardMain")
end

function SM_BW_CaseUI:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_BW_CaseUI:OnSubModuleActive(WaitingList)
end

function SM_BW_CaseUI:TryExitCaseSystem()
  if self.CaseSwitcherHandle then
    self.CaseSwitcherHandle:OnSystemExit()
    self.CaseSwitcherHandle = nil
  end
end

function SM_BW_CaseUI:TryExitClueBoardSystem()
  if self.ClueBoardSwitcherHandle then
    self.ClueBoardSwitcherHandle:OnSystemExit()
    self.ClueBoardSwitcherHandle = nil
  end
end

function SM_BW_CaseUI:OnSubModuleClear(WaitingList)
end

function SM_BW_CaseUI:SetCurrentCaseID(CaseID)
  local CaseUISys = self.SubSystems.CaseUI
  if CaseUISys then
    CaseUISys:SetCurrentCaseID(CaseID)
  end
end

function SM_BW_CaseUI:GetCurrentCaseID()
  local CaseUISys = self.SubSystems.CaseUI
  if CaseUISys then
    return CaseUISys:GetCurrentCaseID()
  end
  return 1
end

return SM_BW_CaseUI
