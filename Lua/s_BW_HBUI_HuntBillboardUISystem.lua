local s_BW_HBUI_HuntBillboardUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HBUI_HuntBillboardUISystem:OnConstruct(waitingList)
end

function s_BW_HBUI_HuntBillboardUISystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HuntBillboardUI,
    AudioID = 0,
    WidgetName = "UMG_HuntBillboardUI_Main"
  })
  self:GetHuntTableData()
  self.HuntRefreshCostConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntRefreshCostConfigTable)
  self.MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: MonsterHuntModule is nil")
    return
  end
  self.RefrshedBindID = self.MonsterHuntModule:RegistOnBoardRefreshedEvent(self, self.OnBoardRefreshed)
  self.HuntNetWorkSys = self.MonsterHuntModule:GetSubModuleSystem("Network")
end

function s_BW_HBUI_HuntBillboardUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_HBUI_HuntBillboardUISystem:OnUnInitialize()
  self.HuntBillboardInfoMap = nil
  self.CurHuntBoardID = nil
  if self.RefrshedBindID then
    self.MonsterHuntModule:_UnRegistOnBoardRefreshedEvent(self.RefrshedBindID)
    self.RefrshedBindID = nil
  end
  self.MonsterHuntModule = nil
  self.HuntNetWorkSys = nil
  self.HuntRefreshCostConfig = nil
end

function s_BW_HBUI_HuntBillboardUISystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_HBUI_HuntBillboardUISystem:OnSystemFunctionActive(Params)
  if not Params.ActiveParams.HuntBillboardUI or not Params.ActiveParams.HuntBillboardUI.HuntBillboardID then
    _SP.Logger.LogError("s_BW_CUI_UrbanMemorySubmitSystem:OnSystemFunctionActive: Params.ActiveParams.HuntBillboardUI or Params.ActiveParams.HuntBillboardUI.HuntBillboardID is nil")
    return
  end
  local HuntBillboardID = Params.ActiveParams.HuntBillboardUI.HuntBillboardID
  self.HuntNetWorkSys:ReqHuntBoardData(HuntBillboardID)
end

function s_BW_HBUI_HuntBillboardUISystem:OnBoardRefreshed(board_id, board_data)
  local UMG_HuntBillboardUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HuntBillboardUI_Main")
  if board_id == self.CurHuntBoardID then
    UMG_HuntBillboardUI_Lua:RefreshHuntBoard(board_data)
  elseif self.CurHuntBoardID == nil then
    self.CurHuntBoardID = board_id
    UMG_HuntBillboardUI_Lua:InitLoadData(self.CurHuntBoardID, board_data)
    self.ViewModel:OpenWidget("UMG_HuntBillboardUI_Main")
  end
end

function s_BW_HBUI_HuntBillboardUISystem:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_HuntBillboardUI_Main")
end

function s_BW_HBUI_HuntBillboardUISystem:ReqSlotSpeedUp(SlotIndex)
  if self.HuntNetWorkSys then
    self.HuntNetWorkSys:ReqSlotSpeedUp(self.CurHuntBoardID, SlotIndex)
  end
end

function s_BW_HBUI_HuntBillboardUISystem:GetHuntTableData(HuntID)
  if not self.HuntBillboardInfoMap then
    self.HuntBillboardInfoMap = {}
    local C_HuntTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntUITable)
    for _, Info in pairs(C_HuntTable) do
      local HuntInfo = {}
      HuntInfo.HuntID = Info.ID
      HuntInfo.HuntIconPath = Info.HuntIconPath
      HuntInfo.NameID = Info.NameID
      HuntInfo.DecorationIsShow = Info.DecorationIsShow
      local PHuntInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, Info.ID)
      HuntInfo.Difficulty = PHuntInfo and PHuntInfo.Difficulty or 1
      self.HuntBillboardInfoMap[Info.ID] = HuntInfo
    end
  end
  if HuntID then
    local HuntBillboardInfo = self.HuntBillboardInfoMap[HuntID]
    if not HuntBillboardInfo then
      _SP.Logger.LogError("s_BW_HBUI_HuntBillboardUISystem:GetHuntTableData HuntBillboardInfo is nil, HuntID:" .. tostring(HuntID))
      return
    end
    return HuntBillboardInfo
  end
end

function s_BW_HBUI_HuntBillboardUISystem:GetHuntBoardID()
  return self.CurHuntBoardID
end

function s_BW_HBUI_HuntBillboardUISystem:GetMaxRefreshCount()
  if not self.HuntRefreshCostConfig then
    return 0
  end
  return #self.HuntRefreshCostConfig
end

function s_BW_HBUI_HuntBillboardUISystem:GetRefreshTime(Count)
  local MaxNum = self:GetMaxRefreshCount()
  if 0 == MaxNum then
    return 0
  end
  Count = math.min(Count, MaxNum)
  local CostData = self.HuntRefreshCostConfig[Count]
  if not CostData then
    return 0
  end
  return CostData.ReduceTime or 0
end

function s_BW_HBUI_HuntBillboardUISystem:GetRefreshCost(Count)
  local MaxNum = self:GetMaxRefreshCount()
  if 0 == MaxNum then
    return {}
  end
  Count = math.min(Count, MaxNum)
  local CostData = self.HuntRefreshCostConfig[Count]
  if not CostData then
    return {}
  end
  return CostData.RefreshCostMoney or {}
end

return s_BW_HBUI_HuntBillboardUISystem
