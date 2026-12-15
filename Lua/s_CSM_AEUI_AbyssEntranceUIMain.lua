local s_CSM_AEUI_AbyssEntranceUIMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RewardState = {
  Lock = 0,
  Unlock = 1,
  Claimed = 2
}

function s_CSM_AEUI_AbyssEntranceUIMain:OnConstruct(waitingList)
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnInitialize(waitingList)
  self.AbyssID = -1
  self.PermanentAbyssID = nil
  self.RotationAbyssID = nil
  self.AbyssEntranceParams = nil
  self.AbyssEntranceUIData = nil
  self.AbyssEntranceLayerIndex = nil
  self.AbyssDataUpdateEventID = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader("AbyssEntranceUIMain")
  self.AbyssDataModule = self:GetOtherSubModule("AbyssSystem")
  if not self.AbyssDataModule then
    _SP.Logger.LogError("s_CSM_AEUI_AbyssEntranceUIMain:OnInitialize Module:AbyssSystem not found in current mainmodule")
  end
  self.ERewardState = {
    Lock = 0,
    Unlock = 1,
    Claimed = 2
  }
  self.EAbyssType = {Permanent = 0, Rotation = 1}
  self.PrevStarRewardItemIndex = -1
  self.CurrStarRewardItemIndex = -1
  self.OnAbyssEntranceDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:RegisterAbyssDataUpdateEvent()
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnInitializeNetworkData(waitingList)
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnActive()
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnClear(waitingList)
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnUnInitialize()
  self:UnregisterAbyssDataUpdateEvent()
  self.AbyssDataModule = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_CSM_AEUI_AbyssEntranceUIMain:SetAbyssStarRewardItemIndex(ItemIndex)
  self.PrevStarRewardItemIndex = self.CurrStarRewardItemIndex
  self.CurrStarRewardItemIndex = ItemIndex
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssStarRewardItemIndex()
  return self.PrevStarRewardItemIndex, self.CurrStarRewardItemIndex
end

function s_CSM_AEUI_AbyssEntranceUIMain:ClearAbyssStarRewardItemIndex()
  self.PrevStarRewardItemIndex = -1
  self.CurrStarRewardItemIndex = -1
end

function s_CSM_AEUI_AbyssEntranceUIMain:SetAbyssEntranceParams(Params)
  self.PermanentAbyssID = self.AbyssDataModule:GetActivePermnantAbyssID()
  self.RotationAbyssID = self.AbyssDataModule:GetActiveRotationAbyssID()
  if Params.ActiveParams.SystemJump then
    local ParamList = Params.ActiveParams.SystemJump.IntArgs
    if ParamList and ParamList[1] then
      self.AbyssID = tonumber(ParamList[1])
      self:TrackOnInteract()
    elseif self:IsAbyssUnlock(self.RotationAbyssID) then
      self.AbyssID = self.RotationAbyssID
    elseif self:IsAbyssUnlock(self.PermanentAbyssID) then
      self.AbyssID = self.PermanentAbyssID
    else
      _SP.Logger.LogError("s_CSM_AEUI_AbyssEntranceUIMain:SetAbyssEntranceParams no abyss unlocked")
    end
  end
  if Params.ActiveParams.Entrance then
    self.AbyssID = Params.ActiveParams.Entrance.AbyssID
    self.AbyssEntranceParams = Params.ActiveParams.Entrance
  end
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssEntranceParams()
  return self.AbyssEntranceParams
end

function s_CSM_AEUI_AbyssEntranceUIMain:SetAbyssID(AbyssID)
  self.AbyssID = AbyssID
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssID()
  return self.AbyssID
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  return self:GetAbyssEntranceUIData(self.AbyssID)
end

function s_CSM_AEUI_AbyssEntranceUIMain:BuildAbyssEntranceUIData()
  local ActiveAbyssList = self.AbyssDataModule:GetActiveAbyssList()
  local AbyssEntranceUIData = {}
  for _, AbyssID in pairs(ActiveAbyssList) do
    local BasicInfo = self:GenAbyssBasicInfo(AbyssID)
    local LayerList = self:GenAbyssLayerList(AbyssID)
    local RewardList, AbyssID2TotalStars = self:GenAbyssRewardList(AbyssID)
    BasicInfo.AbyssTotalStar = AbyssID2TotalStars[AbyssID] or 0
    AbyssEntranceUIData[AbyssID] = {
      BasicInfo = BasicInfo,
      LayerList = LayerList,
      RewardList = RewardList
    }
  end
  self.AbyssEntranceUIData = AbyssEntranceUIData
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssEntranceUIData(AbyssID)
  if not AbyssID or not self.AbyssEntranceUIData then
    return nil
  end
  return self.AbyssEntranceUIData[AbyssID]
end

function s_CSM_AEUI_AbyssEntranceUIMain:GenAbyssBasicInfo(AbyssID)
  local BasicInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, AbyssID) or {}
  BasicInfo = _SP.SPUtil.clone(BasicInfo)
  local NextAbyssID
  if AbyssID == self.PermanentAbyssID then
    NextAbyssID = self.RotationAbyssID
  else
    NextAbyssID = self.PermanentAbyssID
  end
  if NextAbyssID then
    local NextAbyssBasicInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, NextAbyssID) or {}
    BasicInfo.AbyssSwitchText = NextAbyssBasicInfo.AbyssName
  end
  local P_BasicInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, AbyssID) or {}
  local AbyssInfo = self.AbyssDataModule:GetAbyssInfoByID(AbyssID) or {}
  BasicInfo.StarTotal = AbyssInfo.StarTotal or 0
  BasicInfo.StarRewarded = AbyssInfo.StarRewarded or 0
  BasicInfo.TimeTips = AbyssID ~= self.PermanentAbyssID and 1880000165 or 0
  BasicInfo.StartTimeStamp = AbyssInfo.StartTime
  BasicInfo.EndTimeStamp = AbyssInfo.EndTime
  BasicInfo.bShowTime = AbyssID ~= self.PermanentAbyssID
  BasicInfo.Condition = P_BasicInfo.Condition
  return BasicInfo
end

function s_CSM_AEUI_AbyssEntranceUIMain:GenAbyssLayerList(AbyssID)
  local AbyssLayerList = self:GetAbyssLayerListByAbyssID(AbyssID)
  local AbyssInfo = self.AbyssDataModule:GetAbyssInfoByID(AbyssID) or {}
  for _, layerInfo in pairs(AbyssInfo.LayerList) do
    local LayerData = AbyssLayerList[layerInfo.LayerIndex]
    if LayerData then
      LayerData.StarRankCount = layerInfo.Star
      LayerData.bPassed = layerInfo.bPassed
    end
  end
  return AbyssLayerList
end

function s_CSM_AEUI_AbyssEntranceUIMain:GenAbyssRewardList(AbyssID)
  local AbyssRewardList = {}
  local AbyssInfo = self.AbyssDataModule:GetAbyssInfoByID(AbyssID) or {}
  local P_AbyssReward = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssRewardTable) or {}
  local TempAbyssTable = _SP.SPUtil.clone(P_AbyssReward, false)
  local ObtainedStarCount = self:GetObtainedStarCount(AbyssID)
  local AbyssID2TotalStars = {}
  for _, data in pairs(TempAbyssTable) do
    if data.AbyssID == AbyssID then
      local ConfigRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(data.Drop)
      if ConfigRewardShow then
        local RewardShow = {}
        for index, reward in pairs(ConfigRewardShow) do
          local ItemID, ItemCount = table.unpack(_SP.SPUtil.split(reward, "="))
          RewardShow[index] = {
            ItemID = tonumber(ItemID),
            ItemCount = tonumber(ItemCount)
          }
        end
        if ObtainedStarCount < data.Star then
          data.State = self.ERewardState.Lock
        elseif data.Star > (AbyssInfo.StarRewarded or 0) then
          data.State = self.ERewardState.Unlock
        else
          data.State = self.ERewardState.Claimed
        end
        data.RewardShow = RewardShow
      end
      AbyssRewardList[#AbyssRewardList + 1] = data
      if not AbyssID2TotalStars[data.AbyssID] then
        AbyssID2TotalStars[data.AbyssID] = 0
      end
      if math.max(data.Star, AbyssID2TotalStars[data.AbyssID]) > AbyssID2TotalStars[data.AbyssID] then
        AbyssID2TotalStars[data.AbyssID] = data.Star
      end
    end
  end
  table.sort(AbyssRewardList, function(a, b)
    return a.Star < b.Star
  end)
  return AbyssRewardList, AbyssID2TotalStars
end

function s_CSM_AEUI_AbyssEntranceUIMain:RegisterAbyssDataUpdateEvent()
  self.AbyssDataUpdateEventID = self.AbyssDataModule:RegisterAbyssDataUpdate(self, self.OnAbyssDataUpdate)
end

function s_CSM_AEUI_AbyssEntranceUIMain:UnregisterAbyssDataUpdateEvent()
  if self.AbyssDataUpdateEventID then
    self.AbyssDataModule:UnregisterAbyssDataUpdate(self.AbyssDataUpdateEventID)
    self.AbyssDataUpdateEventID = nil
  end
end

function s_CSM_AEUI_AbyssEntranceUIMain:OnAbyssDataUpdate()
  self:BuildAbyssEntranceUIData()
  self.OnAbyssEntranceDataUpdateDelegate:Broadcast()
end

function s_CSM_AEUI_AbyssEntranceUIMain:RegisterAbyssEntranceDataUpdateDelegate(LuaObject, Callback)
  return self.OnAbyssEntranceDataUpdateDelegate:Register(LuaObject, Callback)
end

function s_CSM_AEUI_AbyssEntranceUIMain:UnregisterAbyssEntranceDataUpdateDelegate(BindID)
  self.OnAbyssEntranceDataUpdateDelegate:UnRegister(BindID)
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssLayerListByAbyssID(AbyssID)
  local AbyssLayerList = {}
  local P_AbyssLayer = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable) or {}
  for index, layerData in pairs(P_AbyssLayer) do
    if layerData.AbyssID == AbyssID then
      AbyssLayerList[#AbyssLayerList + 1] = layerData
    end
  end
  table.sort(AbyssLayerList, function(a, b)
    return a.LayerIndex < b.LayerIndex
  end)
  return AbyssLayerList
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetPreLoadAssetList()
  local PreLoadAssetList = {}
  local C_Abyss = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AbyssTable) or {}
  for _, data in pairs(C_Abyss) do
    PreLoadAssetList[#PreLoadAssetList + 1] = data.AbyssIcon
    PreLoadAssetList[#PreLoadAssetList + 1] = data.Background
  end
  local P_AbyssLayer = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable) or {}
  for _, data in pairs(P_AbyssLayer) do
    PreLoadAssetList[#PreLoadAssetList + 1] = data.LayerIcon
  end
  return PreLoadAssetList
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetObtainedStarCount(AbyssID)
  local ObtainedStarCount = 0
  local AbyssInfo = self.AbyssDataModule:GetAbyssInfoByID(AbyssID) or {}
  for index, info in pairs(AbyssInfo.LayerList) do
    ObtainedStarCount = ObtainedStarCount + info.Star
  end
  return ObtainedStarCount
end

function s_CSM_AEUI_AbyssEntranceUIMain:RequestStarReward(ItemIndex)
  local AbyssEntranceUIData = self:GetCurrAbyssEntranceUIData()
  local RewardList = AbyssEntranceUIData.RewardList
  local RewardInfo = RewardList[ItemIndex]
  local PopupModule = self:GetOtherSubModule("Popup")
  if RewardInfo.State == self.ERewardState.Unlock then
    self.AbyssDataModule:ReqAbyssStarReward(self.AbyssID)
  elseif RewardInfo.State == self.ERewardState.Lock then
    PopupModule:ShowToastWidgetByID(1010900013)
  end
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetRewardIDList(ItemIndex)
  local AbyssEntranceUIData = self:GetCurrAbyssEntranceUIData()
  local RewardList = AbyssEntranceUIData.RewardList
  local RewardInfo = RewardList[ItemIndex] or {}
  local RewardShow = RewardInfo.RewardShow
  local RewardIDList = {}
  for i, data in pairs(RewardShow) do
    RewardIDList[i] = data.ItemID
  end
  return RewardIDList
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetLatestUnlockLevel()
  local AbyssEntranceUIData = self:GetCurrAbyssEntranceUIData()
  local LayerList = AbyssEntranceUIData.LayerList
  local LatestUnlockLevel = 0
  for index, layerInfo in ipairs(LayerList) do
    if not layerInfo.bPassed then
      LatestUnlockLevel = index
      break
    end
  end
  if 0 == LatestUnlockLevel then
    LatestUnlockLevel = _SP.SPUtil.CountTableNum(LayerList)
  end
  return LatestUnlockLevel
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetAbyssType()
  return self.AbyssID == self.PermanentAbyssID and self.EAbyssType.Permanent or self.EAbyssType.Rotation
end

function s_CSM_AEUI_AbyssEntranceUIMain:SetSelectedEntranceLayerIndex(LayerIndex)
  self.AbyssEntranceLayerIndex = LayerIndex
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetSelectedEntranceLayerIndex()
  return self.AbyssEntranceLayerIndex
end

function s_CSM_AEUI_AbyssEntranceUIMain:Switch2AbyssFormation()
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssFormation", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
    AbyssID = self.AbyssID,
    LayerIndex = self.AbyssEntranceLayerIndex
  }, false)
end

function s_CSM_AEUI_AbyssEntranceUIMain:GetTimeStr()
  local CurrUIData = self:GetCurrAbyssEntranceUIData()
  local StartTime, EndTime, TimeStr = CurrUIData.BasicInfo.StartTimeStamp, CurrUIData.BasicInfo.EndTimeStamp, ""
  local CurrTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  if StartTime > CurrTime then
    TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000301)
  elseif EndTime < CurrTime then
    TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000302)
  else
    local DiffSeconds = math.abs(os.difftime(EndTime, CurrTime))
    TimeStr = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(DiffSeconds, 3, 1880000200)
  end
  return TimeStr
end

function s_CSM_AEUI_AbyssEntranceUIMain:IsAbyssUnlock(AbyssID)
  if not AbyssID then
    return false
  end
  local P_BasicInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, AbyssID)
  if not P_BasicInfo then
    _SP.Logger.LogCfgError("P_AbyssTable", AbyssID, "ID", "AbyssID:%s not found in P_AbyssTable", tostring(AbyssID))
    return false
  end
  if P_BasicInfo.Condition == nil then
    return true
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    return GlobalEventModule:IsUnlockConditionReached(P_BasicInfo.Condition)
  end
  return false
end

function s_CSM_AEUI_AbyssEntranceUIMain:TrackOnInteract()
  local PreviousGroup = _SP.SystemFunctionController:GetAnotherSwitchingGroup("AbyssEntrance")
  if "MainHUD_BigWorld" == PreviousGroup then
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.action_id = _SP.TrackSystem:UpdateActionID("Abyss")
    local abyss_list_id = {}
    if self.RotationAbyssID then
      table.insert(abyss_list_id, self.RotationAbyssID)
    end
    if self.PermanentAbyssID then
      table.insert(abyss_list_id, self.PermanentAbyssID)
    end
    event_data.abyss_list_id = table.concat(abyss_list_id, ",")
    _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Stage_Start, _SP.TrackSystem.Config.CategoryType.Abyss, _SP.TrackSystem.Config.SubCategoryType.Battle_Start_Interact_Exp, event_data)
  end
end

return s_CSM_AEUI_AbyssEntranceUIMain
