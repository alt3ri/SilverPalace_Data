local SM_BW_HuntProcessBoardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_HuntProcessBoardUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/SMC_BW_HuntProcessBoardUI"):New()
SM_BW_HuntProcessBoardUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/SL_BW_HuntProcessBoardUI"):New()

function SM_BW_HuntProcessBoardUI:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HuntProcessBoardUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_BW_HuntProcessBoardUI:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
    self.Handle = nil
  end
  self.PendingRightPanelData = nil
  if nil ~= self.DetectiveOverlayDeferredTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DetectiveOverlayDeferredTickHandle)
    self.DetectiveOverlayDeferredTickHandle = nil
  end
  self.DetectiveOverlayDeferredOpen = nil
end

function SM_BW_HuntProcessBoardUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params and Params.SwitcherHandle or nil
  self:OpenWidget("UMG_HuntFlowUI_DetectiveNotebookNew")
  if Params and Params.ActiveParams and Params.ActiveParams.KilledBoss then
    self:InitKilledBossState()
  end
  local huntSM = self:GetOtherSubModule("MonsterHunt")
  local intoType = huntSM and huntSM._PendingOpenIntoType or 1
  if huntSM then
    huntSM._PendingOpenIntoType = nil
  end
  local flowSys = self.SubSystems and self.SubSystems.FlowChartDataSystem
  if flowSys and flowSys.TrackDataReport_Hunt_OpenDetectiveManual then
    flowSys:TrackDataReport_Hunt_OpenDetectiveManual(intoType)
  end
end

function SM_BW_HuntProcessBoardUI:OnSystemFunctionDeActive(Params)
  self.SwitcherHandle = nil
  self.PendingRightPanelData = nil
  self:CloseWidget("UMG_HuntFlowUI_DetectiveNotebookNew")
  self:CloseRightPanel()
  local flowSys = self.SubSystems and self.SubSystems.FlowChartDataSystem
  if flowSys and flowSys.TrackDataReport_Hunt_HuntLeave then
    flowSys:TrackDataReport_Hunt_HuntLeave(Params)
  end
end

function SM_BW_HuntProcessBoardUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_BW_HuntProcessBoardUI:GetRightPanelSystem()
  return self.SubSystems.RightPanelSystem
end

function SM_BW_HuntProcessBoardUI:BuildRightPanelDisplayDataByNodeID(NodeID)
  return self:GetRightPanelSystem():BuildDisplayDataByNodeID(NodeID)
end

function SM_BW_HuntProcessBoardUI:OpenRightPanelByNodeID(NodeID)
  self:GetRightPanelSystem():OpenRightPanelByNodeID(NodeID)
  self:RequestDetectiveNotebookRightPanelOverlayNextFrame(true)
  return true
end

function SM_BW_HuntProcessBoardUI:CloseRightPanel()
  self.PendingRightPanelData = nil
  self:CloseWidget("UMG_HuntFlowUI_Right_Panel")
  self:RequestDetectiveNotebookRightPanelOverlayNextFrame(false)
end

function SM_BW_HuntProcessBoardUI:RequestDetectiveNotebookRightPanelOverlayNextFrame(bOpen)
  self.DetectiveOverlayDeferredOpen = bOpen
  if self.DetectiveOverlayDeferredTickHandle == nil then
    self.DetectiveOverlayDeferredTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnDetectiveNotebookRightPanelOverlayDeferredFastTick)
  end
end

function SM_BW_HuntProcessBoardUI:OnDetectiveNotebookRightPanelOverlayDeferredFastTick(_DeltaTime)
  if self.DetectiveOverlayDeferredTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DetectiveOverlayDeferredTickHandle)
    self.DetectiveOverlayDeferredTickHandle = nil
  end
  local bOpen = self.DetectiveOverlayDeferredOpen
  self.DetectiveOverlayDeferredOpen = nil
  if nil == bOpen then
    return
  end
  local ViewModel = self:GetViewModel()
  if not ViewModel then
    return
  end
  local DetectiveNotebook = ViewModel:GetWidgetLuaObject("UMG_HuntFlowUI_DetectiveNotebookNew")
  if not DetectiveNotebook then
    return
  end
end

function SM_BW_HuntProcessBoardUI:InitKilledBossState()
  local HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not HuntModule then
    return
  end
  HuntModule:OpenHuntBagUI_KilledBoss()
end

return SM_BW_HuntProcessBoardUI
