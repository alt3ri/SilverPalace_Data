local MULTIREWARD_DUNGEON_TYPE = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
local s_CSM_DGD_DetectiveGuideDungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DGD_DetectiveGuideDungeon:OnConstruct(waitingList)
  self.CurDungeonTabID = nil
  self.DungeonTabIDList = {}
  self.TopDungeonTabIDList = {}
  self.DungeonTabInfoMap = {}
  self.HasMultiRewardActivityMap = {}
  self.Delegate_OnDungeonTabSelected = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_InitDataFinish = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_MultiRewardActivityDataUpdate = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_DGD_DetectiveGuideDungeon:OnInitialize(waitingList)
  self:InitializeIconLoader()
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if self.MultiRewardActivityModule then
    self.MultiRewardActivityBindId = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:OnUnInitialize()
  self:UnInitializeIconLoader()
  if self.MultiRewardActivityModule and self.MultiRewardActivityBindId then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.MultiRewardActivityBindId)
    self.MultiRewardActivityBindId = nil
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:InitAsset(waitingList)
  local IconPathList = {}
  for TabID, Info in pairs(self.DungeonTabInfoMap) do
    if Info.DungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week or Info.DungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.WorldBoss then
      for _, DungeonGroupID in ipairs(Info.DungeonGroupIDList) do
        local DungeonGroupConfig = self:GetDungeonGroupConfig(DungeonGroupID)
        if DungeonGroupConfig and DungeonGroupConfig.ListIcon and DungeonGroupConfig.ListIcon ~= "" then
          IconPathList[#IconPathList + 1] = DungeonGroupConfig.ListIcon
        end
      end
    end
  end
  if #IconPathList > 0 then
    self.WaitingListHandle_AssetLoaded = waitingList:RegisterWaitingList("DetectiveGuideUI_Dungeon-AssetLoaded")
    self:LoadIconList(IconPathList, self, self.OnAssetLoadedFinished)
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:OnAssetLoadedFinished(DelegateID)
  if self.WaitingListHandle_AssetLoaded then
    self.WaitingListHandle_AssetLoaded:OnWaitingOver()
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:OnTabInitialize()
  self.CurDungeonTabID = nil
  self.DungeonTabIDList = {}
  self.TopDungeonTabIDList = {}
  self.DungeonTabInfoMap = {}
  self.TopDungeonTabInfoMap = {}
  self:InitTabList()
  self.Delegate_InitDataFinish:ExecuteIfBind()
  local DetectiveGuideModule = self:GetOtherSubModule("DetectiveGuide")
  if not DetectiveGuideModule then
    _SP.Logger.LogError("s_CSM_DGD_DetectiveGuideDungeon:OnTabActive DetectiveGuideModule is nil")
    return
  end
  local SwitcherParams = DetectiveGuideModule:GetCurActiveParams()
  local SelectTabID = self.AllTabIDList[1]
  local PrevDungeonGroupID
  if SwitcherParams then
    if SwitcherParams.SystemJump and _SP.SPUtil.CountTableNum(SwitcherParams.SystemJump) > 0 then
      local TabID = SwitcherParams.SystemJump.IntArgs[1]
      if TabID then
        SelectTabID = TabID
      end
    elseif SwitcherParams.TabID then
      SelectTabID = SwitcherParams.TabID
      PrevDungeonGroupID = SwitcherParams.PrevDungeonGroupID
    end
  end
  if SelectTabID and not self:IsDungeonTabUnLock(SelectTabID) then
    _SP.Logger.LogWarn("\229\137\175\230\156\172Tab\230\156\170\232\167\163\233\148\129,TabID is " .. tostring(SelectTabID))
    SelectTabID = self.DungeonTabIDList[1]
  end
  local bFind = false
  for _, DungeonID in pairs(self.DungeonTabIDList) do
    if DungeonID == SelectTabID then
      bFind = true
      break
    end
  end
  if not bFind then
    _SP.Logger.Log("s_CSM_DGD_DetectiveGuideDungeon:OnTabInitialize \229\137\175\230\156\172Tab\228\184\141\229\173\152\229\156\168,TabID is " .. tostring(SelectTabID))
    SelectTabID = self.AllTabIDList[1]
  end
  self:SelectTabByID(SelectTabID, PrevDungeonGroupID)
  self:_RequestAllMultiRewardActivityData()
end

function s_CSM_DGD_DetectiveGuideDungeon:OnTabUnInitialize()
  self.CurDungeonTabID = nil
end

function s_CSM_DGD_DetectiveGuideDungeon:InitTabList()
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local TopTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTop)
  local TypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  if not TabTable or not TypeTable then
    _SP.Logger.LogCfgError("P_DungeonsTypeTable", nil, nil, "s_CSM_DGD_DetectiveGuideDungeon:InitTabList - TabTable or TypeTable not found")
    return {}
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_DGD_DetectiveGuideDungeon:InitTabList GlobalEventModule not found")
    return {}
  end
  local TopTabList = {}
  local TabList = {}
  for ID, Config in pairs(TopTabTable) do
    local bUnlocked = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterTalentSkill)
    if bUnlocked then
      TopTabList[#TopTabList + 1] = ID
      self.TopDungeonTabInfoMap[ID] = {}
      self.TopDungeonTabInfoMap[ID].DungeonTabConfig = Config
    end
  end
  for ID, Config in pairs(TabTable) do
    local DungeonTypeInst = Config.DungeonTypeInst
    local TypeConfig = TypeTable[DungeonTypeInst]
    local bUnlocked = TypeConfig and TypeConfig.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(TypeConfig.UnlockCondition)
    if not Config.bHidden and bUnlocked then
      TabList[#TabList + 1] = ID
      self.DungeonTabInfoMap[ID] = {}
      self.DungeonTabInfoMap[ID].DungeonTypeConfig = TypeConfig
      self.DungeonTabInfoMap[ID].DungeonTabConfig = Config
      self.DungeonTabInfoMap[ID].DungeonType = TypeConfig.Type
      self.DungeonTabInfoMap[ID].DungeonTypeUIStyle = TypeConfig.DungeonTypeUIStyle
      self.DungeonTabInfoMap[ID].DungeonGroupIDList = self:GetDungeonGroupIDListByTabID(ID)
    end
  end
  table.sort(TabList, function(a, b)
    return TabTable[a].Priority < TabTable[b].Priority
  end)
  self.TopDungeonTabIDList = TopTabList
  self.DungeonTabIDList = TabList
  self:SetAllTabIDAndTabInfoMap()
end

function s_CSM_DGD_DetectiveGuideDungeon:SelectTabByID(TabID, DungeonGroupID)
  _SP.Logger.Log("s_CSM_DGD_DetectiveGuideDungeon:SelectTabByID", TabID, DungeonGroupID)
  if self.CurDungeonTabID == TabID or not TabID then
    return
  end
  self.CurDungeonTabID = TabID
  self.Delegate_OnDungeonTabSelected:ExecuteIfBind(TabID, DungeonGroupID)
end

function s_CSM_DGD_DetectiveGuideDungeon:TryOpenDungeonLevel(DungeonGroupID)
  if not DungeonGroupID then
    return
  end
  local DungeonGroupConfig = self:GetDungeonGroupConfig(DungeonGroupID)
  if not DungeonGroupConfig then
    return
  end
  _SP.Logger.Log("s_CSM_DGD_DetectiveGuideDungeon:TryEnterDungeonLevel", DungeonGroupID)
  self.PrevDungeonGroupID = DungeonGroupID
  local SwitcherHandle
  if DungeonGroupConfig.SystemJumpID and 0 ~= DungeonGroupConfig.SystemJumpID then
    SwitcherHandle = _SP.SystemFunctionController:ExecuteSystemJump(DungeonGroupConfig.SystemJumpID, _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.UserOperation)
  else
    SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("DungeonsLvSelectUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {DungeonGroupID}, false)
  end
  if SwitcherHandle then
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
    event_data.stage_list_id = DungeonGroupID
    event_data.stage_category = tostring(self.CurDungeonTabID)
    _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Go_To_Click, event_data)
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:GetDungeonTabIDList()
  return self.DungeonTabIDList
end

function s_CSM_DGD_DetectiveGuideDungeon:GetTopDungeonTabIDList()
  return self.TopDungeonTabIDList
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonTabID()
  return self.CurDungeonTabID
end

function s_CSM_DGD_DetectiveGuideDungeon:GetDungeonTabInfoMap()
  return self.DungeonTabInfoMap
end

function s_CSM_DGD_DetectiveGuideDungeon:GetTopDungeonTabInfoMap()
  return self.TopDungeonTabInfoMap
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurTabMultiRewardActivityData()
  return self:GetMultiRewardActivityDataByTabID(self.CurDungeonTabID)
end

function s_CSM_DGD_DetectiveGuideDungeon:GetMultiRewardActivityDataByTabID(TabID)
  local TabInfo = self.DungeonTabInfoMap[TabID]
  if TabInfo and TabInfo.DungeonTypeConfig then
    local DungeonTypeID = TabInfo.DungeonTypeConfig.ID
    if DungeonTypeID then
      return self.HasMultiRewardActivityMap[DungeonTypeID]
    end
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:GetTabIDByDungeonGroupID(DungeonGroupID)
  local TabID
  for ItTabID, TabInfo in pairs(self.DungeonTabInfoMap) do
    local ItDungeonGroupIDList = TabInfo and TabInfo.DungeonGroupIDList or {}
    for i = 1, #ItDungeonGroupIDList do
      if (ItDungeonGroupIDList[i] or 0) == DungeonGroupID then
        TabID = ItTabID
        break
      end
    end
  end
  return TabID
end

function s_CSM_DGD_DetectiveGuideDungeon:SetAllTabIDAndTabInfoMap()
  local TabIDList = {}
  local TabInfoMap = {}
  for _, ID in pairs(self.TopDungeonTabIDList) do
    TabIDList[#TabIDList + 1] = ID
    local info = self.TopDungeonTabInfoMap[ID]
    info.IsTop = true
    TabInfoMap[ID] = info
  end
  for _, ID in pairs(self.DungeonTabIDList) do
    TabIDList[#TabIDList + 1] = ID
    local info = self.DungeonTabInfoMap[ID]
    info.IsTop = false
    TabInfoMap[ID] = info
  end
  self.AllTabIDList = TabIDList
  self.AllTabInfoMap = TabInfoMap
end

function s_CSM_DGD_DetectiveGuideDungeon:GetAllTabID()
  return self.AllTabIDList
end

function s_CSM_DGD_DetectiveGuideDungeon:GetAllTabInfoMap()
  return self.AllTabInfoMap
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonType()
  if not self.DungeonTabInfoMap[self.CurDungeonTabID] then
    return false
  end
  return self.DungeonTabInfoMap[self.CurDungeonTabID].DungeonType
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonGroupIDList()
  return self:GetDungeonGroupIDListByTabID(self.CurDungeonTabID)
end

function s_CSM_DGD_DetectiveGuideDungeon:GetDungeonGroupIDListByTabID(InTabID)
  if not InTabID then
    return {}
  end
  if self.DungeonTabInfoMap[InTabID] and self.DungeonTabInfoMap[InTabID].DungeonGroupIDList then
    return self.DungeonTabInfoMap[InTabID].DungeonGroupIDList
  end
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local DungeonGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if not TabTable or not DungeonGroupTable then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsGroupTable", nil, nil, "s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonGroupIDList - TabTable or DungeonGroupTable not found")
    return {}
  end
  local DisplayDungeonGroupIDList = {}
  local DungeonGroupIDList = TabTable[InTabID].ListID
  for _, DungeonGroupID in pairs(DungeonGroupIDList) do
    if DungeonGroupTable[DungeonGroupID] then
      if not DungeonGroupTable[DungeonGroupID].bHidden and self:IsDungeonGroupUnLock(DungeonGroupID) then
        DisplayDungeonGroupIDList[#DisplayDungeonGroupIDList + 1] = DungeonGroupID
      end
    else
      _SP.Logger.LogWarn("s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonGroupIDList - GroupID not found in C_RepeatableDungeonsGroupTable", DungeonGroupID)
    end
  end
  table.sort(DisplayDungeonGroupIDList, function(a, b)
    return DungeonGroupTable[a].Priority < DungeonGroupTable[b].Priority
  end)
  self.DungeonTabInfoMap[InTabID].DungeonGroupIDList = DisplayDungeonGroupIDList
  return DisplayDungeonGroupIDList
end

function s_CSM_DGD_DetectiveGuideDungeon:GetDeActiveParams()
  local Params = {}
  Params.TabID = self.CurDungeonTabID
  Params.PrevDungeonGroupID = self.PrevDungeonGroupID
  return Params
end

function s_CSM_DGD_DetectiveGuideDungeon:ShouldJumpAtStart()
  return false
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonTypeConfig()
  if not self.DungeonTabInfoMap[self.CurDungeonTabID] then
    return false
  end
  return self.DungeonTabInfoMap[self.CurDungeonTabID].DungeonTypeConfig
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurDungeonTypeUIStyle()
  if not self.DungeonTabInfoMap[self.CurDungeonTabID] then
    return false
  end
  return self.DungeonTabInfoMap[self.CurDungeonTabID].DungeonTypeUIStyle
end

function s_CSM_DGD_DetectiveGuideDungeon:GetRewardIDListByDungeonGroupID(InDungeonGroupID)
  local DungeonGroupConfig = self:GetDungeonGroupConfig(InDungeonGroupID)
  if not DungeonGroupConfig then
    return {}
  end
  return DungeonGroupConfig.RewardShow
end

function s_CSM_DGD_DetectiveGuideDungeon:IsDungeonTabUnLock(InTabID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable, InTabID)
  if not Config or not Config.DungeonTypeInst then
    return false
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_DGD_DetectiveGuideDungeon:IsDungeonTabUnLock GlobalEventModule not found")
    return false
  end
  local TypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, Config.DungeonTypeInst)
  return TypeConfig and TypeConfig.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(TypeConfig.UnlockCondition)
end

function s_CSM_DGD_DetectiveGuideDungeon:GetCurChallengeCount()
  local DungeonsType = self:GetCurDungeonType()
  local CurDungeonTypeConfig = self:GetCurDungeonTypeConfig()
  local LimitType = CurDungeonTypeConfig.LimitType
  local CurDungeonTypeLimitData = self.RepeatableDungeonSystemModule:GetDungeonTypeInstData(CurDungeonTypeConfig.ID)
  if not CurDungeonTypeLimitData then
    return 0
  end
  if LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week then
    return CurDungeonTypeLimitData.CountWeek
  elseif LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
    return CurDungeonTypeLimitData.CountDay
  end
  return 0
end

function s_CSM_DGD_DetectiveGuideDungeon:GetDungeonGroupConfig(InDungeonGroupID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, InDungeonGroupID)
  if not Config then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsGroupTable", InDungeonGroupID, nil, "s_CSM_DGD_DetectiveGuideDungeon:GetDungeonGroupConfig - Config not found in C_RepeatableDungeonsGroupTable, DungeonGroupID=%s", tostring(InDungeonGroupID))
  end
  return Config
end

function s_CSM_DGD_DetectiveGuideDungeon:IsDungeonGroupUnLock(DungeonGroupID)
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    local DungeonGroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsGroupTable, DungeonGroupID)
    if DungeonGroupInfo then
      return DungeonGroupInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonGroupInfo.UnlockCondition)
    end
    return false
  end
  _SP.Logger.LogWarn("s_CSM_DGD_DetectiveGuideDungeon:IsDungeonGroupUnLock: GlobalEventModule not found")
  return false
end

function s_CSM_DGD_DetectiveGuideDungeon:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_CSM_DGD_DetectiveGuideDungeon")
end

function s_CSM_DGD_DetectiveGuideDungeon:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_CSM_DGD_DetectiveGuideDungeon:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_CSM_DGD_DetectiveGuideDungeon:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

function s_CSM_DGD_DetectiveGuideDungeon:_RequestAllMultiRewardActivityData()
  for i = 1, #(self.DungeonTabIDList or {}) do
    local TabID = self.DungeonTabIDList[i] or 0
    if self.DungeonTabInfoMap[TabID] ~= nil and self.MultiRewardActivityModule then
      local DungeonTypeConfig = self.DungeonTabInfoMap[TabID].DungeonTypeConfig or {}
      local DungeonTypeID = DungeonTypeConfig.ID
      if nil ~= DungeonTypeID then
        self.MultiRewardActivityModule:RequestMultiRewardActivityData(MULTIREWARD_DUNGEON_TYPE, DungeonTypeID)
        _SP.Logger.Log("s_CSM_DGD_DetectiveGuideDungeon:_RequestAllMultiRewardActivityData Req DungeonTypeID: ", DungeonTypeID)
      end
    end
  end
  self.HasMultiRewardActivityMap = {}
end

function s_CSM_DGD_DetectiveGuideDungeon:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if 0 ~= ErrorCode or not Data then
    return
  end
  if nil ~= TargetID and MULTIREWARD_DUNGEON_TYPE == MultiRewardActivityPlayType then
    self.HasMultiRewardActivityMap[TargetID] = Data
    _SP.Logger.Log("s_CSM_DGD_DetectiveGuideDungeon:OnMultiRewardActivityDataUpdate Rsp TargetID: ", TargetID)
    local TabID
    for ItTabID, TabInfo in pairs(self.DungeonTabInfoMap) do
      local DungeonTypeConfig = TabInfo and TabInfo.DungeonTypeConfig
      local DungeonTypeID = DungeonTypeConfig and DungeonTypeConfig.ID
      if DungeonTypeID == TargetID then
        TabID = ItTabID
        break
      end
    end
    if TabID then
      self.Delegate_MultiRewardActivityDataUpdate:ExecuteIfBind(TabID)
    end
  end
end

return s_CSM_DGD_DetectiveGuideDungeon
