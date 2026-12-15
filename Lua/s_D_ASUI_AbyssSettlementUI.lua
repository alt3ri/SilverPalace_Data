local s_D_ASUI_AbyssSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_D_ASUI_AbyssSettlementUI:OnConstruct(waitingList)
  self.bIsSuccess = false
end

function s_D_ASUI_AbyssSettlementUI:OnInitialize(waitingList)
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  self.DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssSettlementUI
  })
end

function s_D_ASUI_AbyssSettlementUI:OnUnInitialize()
end

function s_D_ASUI_AbyssSettlementUI:OnInitializeNetworkData(waitingList)
end

function s_D_ASUI_AbyssSettlementUI:OnActive()
end

function s_D_ASUI_AbyssSettlementUI:OnClear(waitingList)
end

function s_D_ASUI_AbyssSettlementUI:OnSystemFunctionActive(Params, SystemFunctionType)
  if Params and Params.ActiveParams and Params.ActiveParams.bIsSuccess then
    self.bIsSuccess = true
    self.ViewModel:OpenWidget("UMG_AbyssSettlementUI_BattleResults_Victory")
  else
    self.bIsSuccess = false
    self.ViewModel:OpenWidget("UMG_AbyssSettlementUI_BattleResults_Defeated")
  end
end

function s_D_ASUI_AbyssSettlementUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.bIsSuccess then
    self.ViewModel:CloseWidget("UMG_AbyssSettlementUI_BattleResults_Victory")
  else
    self.ViewModel:CloseWidget("UMG_AbyssSettlementUI_BattleResults_Defeated")
  end
end

function s_D_ASUI_AbyssSettlementUI:GetCurTargetInfoList()
  return self.DungeonUIDispatcher:GetCurAbyssTargetInfoList()
end

function s_D_ASUI_AbyssSettlementUI:IsLastLayer()
  return self.DungeonUIDispatcher:IsAbyssLastLayer()
end

function s_D_ASUI_AbyssSettlementUI:GetCurBuffDesc()
  local CurLayerID = self.DungeonUIDispatcher:GetCurAbyssLayerID()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
  if Config and Config.BuffDesc then
    return Config.BuffDesc
  end
  _SP.Logger.LogWarn("s_D_ASUI_AbyssSettlementUI:GetCurBuffDesc P_AbyssLayerTable BuffDesc is empty,LayerID is", CurLayerID)
  return -1
end

function s_D_ASUI_AbyssSettlementUI:RetryPlayAbyss()
  local CurAbyssInfo = self.DungeonUIDispatcher:GetCurAbyssInfo()
  if not CurAbyssInfo then
    _SP.Logger.LogWarn("s_D_ASUI_AbyssSettlementUI:RetryPlayAbyss CurAbyssInfo is nil")
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssFormation", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
    AbyssID = CurAbyssInfo.AbyssID,
    LayerIndex = CurAbyssInfo.LayerIndex
  }, false)
end

function s_D_ASUI_AbyssSettlementUI:ExitCurAbyss()
  if self.AbyssSystemModule then
    self.AbyssSystemModule:LeaveAbyss(false)
  end
end

function s_D_ASUI_AbyssSettlementUI:PlayNextLevel()
  local CurAbyssInfo = self.DungeonUIDispatcher:GetCurAbyssInfo()
  if not CurAbyssInfo then
    _SP.Logger.LogWarn("s_D_ASUI_AbyssSettlementUI:PlayNextLevel CurAbyssInfo is nil")
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssFormation", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
    AbyssID = CurAbyssInfo.AbyssID,
    LayerIndex = CurAbyssInfo.LayerIndex + 1
  }, false)
end

function s_D_ASUI_AbyssSettlementUI:TryExitSystem()
  if self.ProxyHandle then
    self.ProxyHandle:TryExitSystem()
  end
end

return s_D_ASUI_AbyssSettlementUI
