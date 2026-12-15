local s_BW_HDUI_HuntDetailUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HDUI_HuntDetailUISystem:OnConstruct(waitingList)
end

function s_BW_HDUI_HuntDetailUISystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HuntDetailUI,
    AudioID = 0,
    WidgetName = "UMG_HuntDetailsUI_Popup"
  })
  self:GetHuntTableData()
  self.MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntBillboardUI_Main: MonsterHuntModule is nil")
    return
  end
  self.AcceptBindID = self.MonsterHuntModule:RegistOnHuntTargetAcceptedEvent(self, self.TryExitSystem)
  self.HuntStatusChangedID = self.MonsterHuntModule:RegistHuntTargetStatusChangedEvent(self, self.OnHuntStatusChanged)
end

function s_BW_HDUI_HuntDetailUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_HDUI_HuntDetailUISystem:OnUnInitialize()
  self.HuntBillboardInfoMap = nil
  if self.AcceptBindID then
    self.MonsterHuntModule:UnRegistOnHuntTargetAcceptedEvent(self.AcceptBindID)
    self.AcceptBindID = nil
  end
  if self.HuntStatusChangedID then
    self.MonsterHuntModule:_UnRegistHuntTargetStatusChangedEvent(self.HuntStatusChangedID)
    self.HuntStatusChangedID = nil
  end
  self.MonsterHuntModule = nil
end

function s_BW_HDUI_HuntDetailUISystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_HDUI_HuntDetailUISystem:OnHuntStatusChanged(HuntID, HuntObject)
  local UMG_HuntBillboardUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HuntDetailsUI_Popup")
  if not UMG_HuntBillboardUI_Lua then
    _SP.Logger.LogError("s_BW_HDUI_HuntDetailUISystem:OnSystemFunctionActive: UMG_HuntBillboardUI_Lua is nil")
    return
  end
  UMG_HuntBillboardUI_Lua:UpdateHuntStatusContext(HuntID)
end

function s_BW_HDUI_HuntDetailUISystem:OnSystemFunctionActive(Params)
  local Params = Params.ActiveParams.HuntDetailUI
  if not Params then
    _SP.Logger.LogError("s_BW_HDUI_HuntDetailUISystem:OnSystemFunctionActive: Params is nil")
    return
  end
  local ContextType = Params.ContextType
  local UMG_HuntBillboardUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HuntDetailsUI_Popup")
  if not UMG_HuntBillboardUI_Lua then
    _SP.Logger.LogError("s_BW_HDUI_HuntDetailUISystem:OnSystemFunctionActive: UMG_HuntBillboardUI_Lua is nil")
    return
  end
  if 1 == ContextType then
    local HuntID = Params.HuntID
    local HuntBoardID = Params.HuntBoardID
    local HuntEnterType = Params.HuntEnterType or "1"
    self:TrackDataReport_Hunt_HuntEnter(HuntEnterType, HuntBoardID)
    UMG_HuntBillboardUI_Lua:InitDetailLoadData(HuntID, HuntBoardID)
  else
    local SelectIndex = Params.SelectIndex
    UMG_HuntBillboardUI_Lua:InitBagLoadData(SelectIndex)
  end
  self.ViewModel:OpenWidget("UMG_HuntDetailsUI_Popup")
end

function s_BW_HDUI_HuntDetailUISystem:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_HuntDetailsUI_Popup")
end

function s_BW_HDUI_HuntDetailUISystem:GetHuntTableData(HuntID)
  local HuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.HuntBillboardInfoMap then
    self.HuntBillboardInfoMap = {}
    local HuntTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntUITable)
    for _, Info in pairs(HuntTable) do
      local HuntInfo = {}
      HuntInfo.HuntID = Info.ID
      HuntInfo.HuntIconPath = Info.HuntIconPath
      HuntInfo.NameID = Info.NameID
      HuntInfo.DecorationIsShow = Info.DecorationIsShow
      local PHuntInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, Info.ID)
      HuntInfo.Difficulty = PHuntInfo and PHuntInfo.Difficulty or 1
      HuntInfo.DescID = Info.DescID
      local RewardList = {}
      local Rewards = PHuntInfo and PHuntInfo.Rewards or {}
      if HuntModule then
        local RewardInfoList = HuntModule:GetHuntRewardInfoList(Info.ID)
        for _, RewardInfo in ipairs(RewardInfoList) do
          RewardList[#RewardList + 1] = {
            RewardInfo.ItemID,
            RewardInfo.ItemNum
          }
        end
      end
      HuntInfo.RewardShow = RewardList
      self.HuntBillboardInfoMap[Info.ID] = HuntInfo
    end
  end
  if HuntID then
    local HuntBillboardInfo = self.HuntBillboardInfoMap[HuntID]
    if not HuntBillboardInfo then
      _SP.Logger.LogError("s_BW_HDUI_HuntDetailUISystem:GetHuntTableData HuntBillboardInfo is nil, HuntID:" .. tostring(HuntID))
      return
    end
    return HuntBillboardInfo
  end
end

function s_BW_HDUI_HuntDetailUISystem:OpenHuntDetailUI(HuntID)
  local UMG_HuntBillboardUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HuntDetailsUI_Popup")
  UMG_HuntBillboardUI_Lua:InitDetailLoadData(HuntID)
  self.ViewModel:OpenWidget("UMG_HuntDetailsUI_Popup")
end

function s_BW_HDUI_HuntDetailUISystem:TrackDataReport_Hunt_HuntEnter(hunt_type, board_id)
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("HuntDetailEnter")
  event_data.hunt_type = tostring(hunt_type)
  event_data.board_id = tonumber(board_id) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Hunt, config.SubCategoryType.Hunt_Enter, event_data)
end

return s_BW_HDUI_HuntDetailUISystem
