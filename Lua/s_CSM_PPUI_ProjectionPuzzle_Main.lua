local s_CSM_PPUI_ProjectionPuzzle_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PPUI_ProjectionPuzzle_Main:OnConstruct(waitingList)
  self.Data_Module = self:GetOtherSubModule("ProjectionPuzzle")
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnInitialize(waitingList)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ProjectionPuzzleMainUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SysControlHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SysControlHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self:InitData()
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionLoad()
    self.SysControlHandle:UnRegisterOnSystemFunctionUnLoad()
    self.SysControlHandle = nil
  end
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnInitializeNetworkData(waitingList)
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnSystemFuncActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.ParentSubModule:OpenWidget("UMG_ProjectionPuzzle_Main")
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnSystemFuncDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_ProjectionPuzzle_Main")
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnSystemFunctionLoad(Params, WaitingList)
  if not self.Data_Module then
    _SP.Logger.LogWarn("[s_CSM_PPUI_ProjectionPuzzle_Main] OnSystemFunctionLoad data module or net data is not valid, exit system")
    self:TryExitSystem()
  end
end

function s_CSM_PPUI_ProjectionPuzzle_Main:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnSystemFunctionUnLoad(Params)
end

function s_CSM_PPUI_ProjectionPuzzle_Main:InitData()
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnActive()
end

function s_CSM_PPUI_ProjectionPuzzle_Main:OnClear(waitingList)
end

function s_CSM_PPUI_ProjectionPuzzle_Main:GetProjectionPuzzleSettlementData()
  return self.Data_Module:GetProjectionPuzzleSettlementData()
end

return s_CSM_PPUI_ProjectionPuzzle_Main
