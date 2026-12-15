local s_CSM_HBSRGUI_ButlerRewardSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_HBSRGUI_ButlerRewardSystem.SweepListType = {Level = 0, Dungeon = 1}

function s_CSM_HBSRGUI_ButlerRewardSystem:OnConstruct(waitingList)
  self.HomesteadButlerSystem = nil
  self.RewardEntryUIDataList = nil
  self.SweepTabData = nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OnInitialize(waitingList)
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HomesteadButlerSkillRewardGainUI,
    WidgetName = "UMG_Benefits_Reward_Claim_Panel"
  })
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OnClear(waitingList)
  self.RewardEntryUIDataList = nil
  self.SweepTabData = nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OnUnInitialize()
  self.RewardEntryUIDataList = nil
  self.SweepTabData = nil
  self.HomesteadButlerSystem = nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OnSystemFunctionActive(Params, SystemFunctionType)
  Params = Params or {}
  self.SwitcherHandle = Params.SwitcherHandle
  if self:Parse(Params) then
    self.ViewModel:OpenWidget("UMG_Benefits_Reward_Claim_Panel")
  else
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:OnSystemFunctionActive: Parse params failed ! Params is %s", tostring(Params))
    self:TryExitSystem()
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:Parse(params)
  if nil == params then
    return false
  end
  return true
end

function s_CSM_HBSRGUI_ButlerRewardSystem:TryExitSystem()
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    local HomesteadGuestSystem = HomesteadSubModule:GetHomesteadGuestSystem()
    if HomesteadGuestSystem then
      HomesteadGuestSystem:ReleaseHomesteadCamera()
    else
      _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:TryExitSystem: HomesteadGuestSystem is nil !")
    end
  else
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:TryExitSystem: HomesteadSubModule is nil !")
  end
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    _SP.Logger.LogError("s_CSM_HBSRGUI_ButlerRewardSystem:TryExitSystem: self.SwitcherHandle is nil !")
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OpenSweepListWidget()
  self.ViewModel:OpenWidget("UMG_ButlerRewardSweepMain")
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OpenWeeklyDetailsWidget()
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_HouseWeeklyDetails")
  if nil ~= controller then
    if controller.InitWeeklyDungeonData then
      controller:InitWeeklyDungeonData()
    end
    self.ViewModel:OpenWidget("UMG_HouseWeeklyDetails")
  else
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:OpenWeeklyDetailsWidget controller is nil")
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetButlerSystem()
  if self.HomesteadButlerSystem == nil then
    local butlerSubModule = self:GetOtherSubModule("HomesteadButler")
    if nil ~= butlerSubModule then
      self.HomesteadButlerSystem = butlerSubModule:GetSubModuleSystem("HomesteadButler")
    end
  end
  return self.HomesteadButlerSystem
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurrentHouseId()
  local butlerSystem = self:GetButlerSystem()
  if nil ~= butlerSystem then
    return butlerSystem:GetCurrentHouseId()
  end
  return 0
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_BuildRewardEntryUIDataList()
  local tabRowList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ButlerSkillRewardTab)
  if nil == tabRowList or 0 == #tabRowList then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem: C_ButlerSkillRewardTab \229\176\154\230\156\170\233\133\141\231\189\174\233\161\181\231\173\190\230\149\176\230\141\174")
    self.RewardEntryUIDataList = {}
    return
  end
  local entryUIDataList = {}
  for index, row in ipairs(tabRowList) do
    entryUIDataList[#entryUIDataList + 1] = {
      Title = row.Title,
      RewardDes = row.RewardDes,
      Background = row.Background,
      bHide = row.bHide
    }
  end
  self.RewardEntryUIDataList = entryUIDataList
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetRewardEntryUIDataList()
  if self.RewardEntryUIDataList == nil then
    self:_BuildRewardEntryUIDataList()
  end
  return self.RewardEntryUIDataList or {}
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetTabStateByIndex(Index)
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return false
  end
  if 1 == Index then
    return butlerSystem:IsButlerWeeklyDungeonSkillUnlocked()
  elseif 2 == Index then
    return butlerSystem:IsButlerDungeonSweepSkillUnlocked()
  end
  return false
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetRewardIDListByDungeonGroupID(InDungeonGroupID)
  local DungeonGroupConfig = self:GetDungeonGroupConfig(InDungeonGroupID)
  if not DungeonGroupConfig then
    return {}
  end
  return DungeonGroupConfig.RewardShow
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonGroupConfig(InDungeonGroupID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, InDungeonGroupID)
  if not Config then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsGroupTable", InDungeonGroupID, nil, "s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonGroupConfig - Config not found in C_RepeatableDungeonsGroupTable, DungeonGroupID=%s", tostring(InDungeonGroupID))
  end
  return Config
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetRewardItemList()
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return {}
  end
  local rewardList = butlerSystem:GetButlerSkillAllReward()
  if nil == rewardList then
    return {}
  end
  return rewardList
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetRewardItemRemainingTime(rewardData)
  if nil == rewardData then
    return nil
  end
  local storeEndTime = tonumber(rewardData.StoreEndTime) or 0
  if nil == storeEndTime or storeEndTime <= 0 then
    return nil
  end
  local nowTs = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
  local remaining = storeEndTime - nowTs
  if remaining <= 0 then
    return nil
  end
  return remaining
end

function s_CSM_HBSRGUI_ButlerRewardSystem:HasClaimableReward(rewardItem)
  if nil == rewardItem then
    return false
  end
  local rewardTypeConfig = _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType
  if rewardItem.RewardType == rewardTypeConfig.GainItem then
    local gainItems = rewardItem.GainItems and rewardItem.GainItems[1]
    if nil == gainItems then
      return false
    end
    return (tonumber(gainItems.count) or 0) > 0
  elseif rewardItem.RewardType == rewardTypeConfig.ButlerAffinity then
    return (tonumber(rewardItem.AffinityExp) or 0) > 0
  elseif rewardItem.RewardType == rewardTypeConfig.ButlerExp then
    return (tonumber(rewardItem.CharExp) or 0) > 0
  end
  return false
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetWeeklyLeftCount()
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return 0
  end
  return tonumber(butlerSystem:GetButlerWeeklyDungeonLeftCount()) or 0
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetSweepLeftCount()
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return 0
  end
  return tonumber(butlerSystem:GetButlerDungeonSweepLeftCount()) or 0
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonSweepDungeonIDList()
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return {
      TypeIDSet = {},
      GroupIDByType = {}
    }
  end
  local sourceList = butlerSystem:GetButlerDungeonSweepDungeonTypeIDMap()
  if nil == sourceList then
    return {
      TypeIDSet = {},
      GroupIDByType = {}
    }
  end
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if nil == RepeatableDungeonSystem then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonSweepDungeonIDList RepeatableDungeonSystem not found")
    return {
      TypeIDSet = {},
      GroupIDByType = {}
    }
  end
  local P_DungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local GroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  local ClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not (TabTable and P_DungeonsTable and ClientTable) or not GroupTable then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonSweepDungeonIDList P_RepeatableDungeonsTable is nil")
    return {
      TypeIDSet = {},
      GroupIDByType = {}
    }
  end
  local TypeIDSet = sourceList
  local GroupIDByType = {}
  local GroupIDLockedMap = {}
  local FirstPassedMaxDifficultyDungeonIDByGroupID = {}
  for _, Config in pairs(TabTable) do
    if sourceList[Config.DungeonTypeInst] then
      for _, GroupID in ipairs(Config.ListID) do
        if nil ~= GroupTable[GroupID] and not GroupTable[GroupID].bHidden then
          GroupIDLockedMap[GroupID] = not self:_IsSweepGroupUnLock(GroupID)
          GroupIDByType[Config.DungeonTypeInst] = GroupIDByType[Config.DungeonTypeInst] or {}
          table.insert(GroupIDByType[Config.DungeonTypeInst], GroupID)
        end
      end
    end
  end
  for DungeonID, DungeonData in pairs(P_DungeonsTable) do
    if nil ~= GroupIDLockedMap[DungeonData.DungeonGroupID] then
      if ClientTable[DungeonID] then
        local Difficulty = ClientTable[DungeonID].Difficult
        local CurMaxDifficultyDungeonID = FirstPassedMaxDifficultyDungeonIDByGroupID[DungeonData.DungeonGroupID]
        local bUpdateDifficulty = nil == CurMaxDifficultyDungeonID or Difficulty > ClientTable[CurMaxDifficultyDungeonID].Difficult
        local bIsFirstPassed = not RepeatableDungeonSystem:IsDungeonFirstPass(DungeonID)
        if bIsFirstPassed and bUpdateDifficulty then
          FirstPassedMaxDifficultyDungeonIDByGroupID[DungeonData.DungeonGroupID] = DungeonID
        end
      else
        _SP.Logger.LogFormat("s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonSweepDungeonIDList - skip hidden DungeonID=%s because C_RepeatableDungeonsClientTable row is missing", tostring(DungeonID))
      end
    end
  end
  return {
    TypeIDSet = TypeIDSet,
    GroupIDByType = GroupIDByType,
    GroupIDLockedMap = GroupIDLockedMap,
    FirstPassedMaxDifficultyDungeonIDByGroupID = FirstPassedMaxDifficultyDungeonIDByGroupID
  }
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_BuildSweepTabData()
  local sweepInfo = self:GetDungeonSweepDungeonIDList()
  if not (nil ~= sweepInfo and next(sweepInfo.TypeIDSet or {})) or not self.ItemTableReader then
    self.SweepTabData = {}
    return
  end
  local TypeIDSet = sweepInfo.TypeIDSet
  local GroupIDByType = sweepInfo.GroupIDByType or {}
  local GroupIDLockedMap = sweepInfo.GroupIDLockedMap or {}
  local FirstPassedMaxDifficultyDungeonIDByGroupID = sweepInfo.FirstPassedMaxDifficultyDungeonIDByGroupID or {}
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local TypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  if not TabTable or not TypeTable then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:_BuildSweepTabData table is nil: C_RepeatableDungeonsTabTable / C_RepeatableDungeonsGroupTable / P_DungeonsTypeTable")
    self.SweepTabData = {}
    return
  end
  local tabRowList = {}
  for _, tabRow in pairs(TabTable) do
    if type(tabRow) == "table" and tabRow.DungeonTypeInst and TypeIDSet[tabRow.DungeonTypeInst] and not tabRow.bHidden then
      tabRowList[#tabRowList + 1] = tabRow
    end
  end
  table.sort(tabRowList, function(left, right)
    return tonumber(left.Priority or 0) < tonumber(right.Priority or 0)
  end)
  local sweepTabDataList = {}
  for _, tabRow in ipairs(tabRowList) do
    local dungeonTypeConfig = TypeTable[tabRow.DungeonTypeInst]
    local groupRowList = {}
    for _, groupID in pairs(GroupIDByType[tabRow.DungeonTypeInst] or {}) do
      local groupRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, groupID)
      if groupRow then
        groupRowList[#groupRowList + 1] = groupRow
      end
    end
    table.sort(groupRowList, function(left, right)
      return tonumber(left.Priority or 0) < tonumber(right.Priority or 0)
    end)
    local itemList = {}
    local sweepLeftCount = self:GetSweepLeftCount()
    for _, groupRow in ipairs(groupRowList) do
      local tbRewardShow = groupRow.RewardShow or {}
      local FirstRewardItemID = tbRewardShow[1]
      local ItemIcon
      local itemData = self.ItemTableReader:GetItemInfoById(FirstRewardItemID)
      if itemData and itemData.Icon then
        ItemIcon = itemData.Icon
      end
      local FirstPassedMaxDifficultyDungeonID = FirstPassedMaxDifficultyDungeonIDByGroupID[groupRow.ID]
      local bDungeonGroupLocked = GroupIDLockedMap[groupRow.ID] or false
      local FirstPassLockDesc = _SP.MultiLanguageManager:GetLanguageTransData(1925100249)
      local LockDesc = ""
      if bDungeonGroupLocked then
        LockDesc = self:_GetUnlockConditionDescription(groupRow.ID) or ""
      elseif nil == FirstPassedMaxDifficultyDungeonID then
        LockDesc = FirstPassLockDesc
      end
      itemList[#itemList + 1] = {
        DungeonID = groupRow.ID,
        Name = groupRow.DungeonGroupName,
        Desc = groupRow.ListDesc,
        GoText = 1925100251,
        ListType = dungeonTypeConfig and dungeonTypeConfig.DungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Standard and self.SweepListType.Level or self.SweepListType.Dungeon,
        IsLock = bDungeonGroupLocked or nil == FirstPassedMaxDifficultyDungeonID,
        LockDesc = LockDesc,
        IsDisable = sweepLeftCount <= 0,
        Icon = groupRow.ListIcon,
        ItemIcon = ItemIcon,
        RewardShow = tbRewardShow,
        FirstPassedMaxDifficultyDungeonID = FirstPassedMaxDifficultyDungeonID
      }
    end
    if #itemList > 0 then
      sweepTabDataList[#sweepTabDataList + 1] = {
        TabID = tabRow.ID,
        DungeonTabConfig = {
          TabName = tabRow.TabName,
          TabDesc = tabRow.TabDesc
        },
        ItemList = itemList
      }
    end
  end
  self.SweepTabData = sweepTabDataList
end

function s_CSM_HBSRGUI_ButlerRewardSystem:RefreshSweepTabData()
  self.SweepTabData = nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_IsSweepGroupUnLock(DungeonGroupID)
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    local DungeonGroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsGroupTable, DungeonGroupID)
    if DungeonGroupInfo then
      return DungeonGroupInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonGroupInfo.UnlockCondition)
    end
    return false
  end
  _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:_IsSweepGroupUnLock GlobalEventModule not found")
  return false
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_GetUnlockConditionDescription(DungeonGroupID)
  local DungeonGroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsGroupTable, DungeonGroupID)
  local ConditionID = DungeonGroupInfo and DungeonGroupInfo.UnlockCondition
  if nil == ConditionID or 0 == ConditionID then
    return ""
  end
  local table_type = _SP.DataManager.DBConfig.TableType.P_UnlockConditionTable
  if nil == table_type then
    return ""
  end
  local row = _SP.DataManager:GetTableRowByID(table_type, ConditionID)
  return nil ~= row and row.UnFinishDesc or ""
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetSweepTabIDList()
  if self.SweepTabData == nil then
    self:_BuildSweepTabData()
  end
  local tabIDList = {}
  if self.SweepTabData == nil then
    return tabIDList
  end
  for _, tabData in ipairs(self.SweepTabData) do
    tabIDList[#tabIDList + 1] = tabData.TabID
  end
  return tabIDList
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetSweepTabInfoMap()
  if self.SweepTabData == nil then
    self:_BuildSweepTabData()
  end
  local tabInfoMap = {}
  if self.SweepTabData == nil then
    return tabInfoMap
  end
  for _, tabData in ipairs(self.SweepTabData) do
    tabInfoMap[tabData.TabID] = tabData
  end
  return tabInfoMap
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetSweepItemListByTabID(tabID)
  if self.SweepTabData == nil then
    self:_BuildSweepTabData()
  end
  if self.SweepTabData == nil then
    return {}
  end
  for _, tabData in ipairs(self.SweepTabData) do
    if tabData.TabID == tabID then
      return tabData.ItemList or {}
    end
  end
  return {}
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_ResetWeeklyDungeonData()
  self.CurDungeonGroupID = nil
  self.bExitAllowable = true
  self.CurDungeonId = 0
  self.CurRecommendLevel = 0
  self.DungeonGroupUnlockState = {}
  self.DungeonListData = {}
  self.CurSelectDropID = nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:_InitWeeklyDungeonData()
  self:_ResetWeeklyDungeonData()
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:_InitWeeklyDungeonData butlerSystem not found")
    return
  end
  local DungeonID = butlerSystem:GetButlerWeeklyDungeonID()
  if nil == DungeonID or tonumber(DungeonID) <= 0 then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:_InitWeeklyDungeonData \229\189\147\229\137\141\230\151\160\229\134\133\230\153\175\230\136\191\228\186\167\239\188\140GetCurrentHouseId()\230\151\160\230\149\136")
    return
  end
  self:InitDataByDungeonID(DungeonID)
end

function s_CSM_HBSRGUI_ButlerRewardSystem:EnterDungeon()
  _SP.Logger.Log("s_CSM_HBSRGUI_ButlerRewardSystem:EnterDungeon")
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    HomesteadSubModule:MarkDungeonHouseReturnMapID()
    HomesteadSubModule:MarkOpenButlerSkillRewardUI()
  else
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:EnterDungeon HomesteadSubModule not found")
  end
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystem then
    RepeatableDungeonSystem:ReqEnterDungeon(self.CurDungeonId)
  else
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:EnterDungeon RepeatableDungeonSystem not found")
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:InitWeeklyDungeonData()
  self:_InitWeeklyDungeonData()
end

function s_CSM_HBSRGUI_ButlerRewardSystem:InitDataByDungeonID(DungeonID)
  self:_ResetWeeklyDungeonData()
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if nil == DungeonsClientTabInfo then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", DungeonID, nil, "s_CSM_HBSRGUI_ButlerRewardSystem:InitDataByDungeonID Get C_RepeatableDungeonsClientTable info failed By DungeonID:%q", DungeonID)
    return
  end
  self.CurDungeonGroupID = DungeonsClientTabInfo.DungeonGroupID
  self.CurDungeonId = DungeonID
  self:InitDungeonListData()
end

function s_CSM_HBSRGUI_ButlerRewardSystem:InitDungeonListData()
  self.DungeonListData = {}
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not DungeonsClientTab then
    return
  end
  local TabIndex = 0
  for DungeonId, DungeonInfo in pairs(DungeonsClientTab) do
    if DungeonInfo.DungeonGroupID and DungeonInfo.DungeonGroupID == self.CurDungeonGroupID then
      TabIndex = TabIndex + 1
      self.DungeonListData[TabIndex] = {
        DungeonId,
        DungeonInfo.Difficult,
        DungeonInfo.DifficultPic
      }
    end
  end
  table.sort(self.DungeonListData, function(a, b)
    return a[2] < b[2]
  end)
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetDungeonListData()
  return self.DungeonListData
end

function s_CSM_HBSRGUI_ButlerRewardSystem:ChoseDifficultLevel(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if DungeonsClientTab then
    local DungeonsInfo = DungeonsClientTab[DungeonId]
    if DungeonsInfo then
      self.CurDungeonId = DungeonId
      self.CurRecommendLevel = DungeonsInfo.RecommendLevel
    end
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurDungeonGroupInfo()
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if DungeonsGroupTab then
    local DungeonsGroupTabInfo = DungeonsGroupTab[self.CurDungeonGroupID]
    if DungeonsGroupTabInfo then
      return DungeonsGroupTabInfo
    end
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GeDungeonLimitData()
  return 0, 0
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurDungeonID()
  return self.CurDungeonId
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurDungeonTypeInstByID(DungeonId)
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystem then
    local DungeonData = RepeatableDungeonSystem:GetDungeonData(DungeonId)
    if DungeonData then
      return DungeonData.DungeonTypeInstID
    end
  end
  return nil
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurTypeVitalityCost()
  return 0
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurSelectDropID()
  return self.CurSelectDropID
end

function s_CSM_HBSRGUI_ButlerRewardSystem:GetCurRewardSelectedDropID(DungeonID)
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonsTableInfo then
    _SP.Logger.Log("s_CSM_HBSRGUI_ButlerRewardSystem:GetCurRewardSelectedDropID: Table P_RepeatableDungeonsTable Get DungeonsTableInfo Data is nil, DungeonId:%s", tostring(DungeonID))
    return 0, 1
  end
  local DropIndex = 1
  self.CurSelectDropID = DungeonsTableInfo.RewardDrop and DungeonsTableInfo.RewardDrop[DropIndex]
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystem then
    local CurDungeonData = RepeatableDungeonSystem:GetDungeonData(DungeonID)
    if CurDungeonData and CurDungeonData.DropID then
      self.CurSelectDropID = CurDungeonData.DropID
      for i = 1, #DungeonsTableInfo.RewardDrop do
        if DungeonsTableInfo.RewardDrop[i] == CurDungeonData.DropID then
          DropIndex = i
        end
      end
    end
  end
  return self.CurSelectDropID, DropIndex
end

function s_CSM_HBSRGUI_ButlerRewardSystem:RefreshDungeonUnLockState()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_HBSRGUI_ButlerRewardSystem:RefreshDungeonUnLockState GlobalEventModule not found")
    return 1
  end
  self.DungeonGroupUnlockState = {}
  local Len = #self.DungeonListData
  local P_DungeonsTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DefaultSelectedIndex = 1
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  for i = 1, Len do
    local IsUnLock = true
    local CurDungeonId = self.DungeonListData[i][1]
    if P_DungeonsTab and RepeatableDungeonSystem and P_DungeonsTab[CurDungeonId] and P_DungeonsTab[CurDungeonId].UnlockCondition then
      local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, CurDungeonId)
      IsUnLock = DungeonInfo and DungeonInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
    end
    if self.CurDungeonId == CurDungeonId then
      DefaultSelectedIndex = i
    end
    self.DungeonGroupUnlockState[CurDungeonId] = IsUnLock
    if not self.CurDungeonId and IsUnLock then
      DefaultSelectedIndex = i
    end
  end
  return DefaultSelectedIndex
end

function s_CSM_HBSRGUI_ButlerRewardSystem:IsDungeonUnLock(DungeonIdInt)
  if self.DungeonGroupUnlockState[DungeonIdInt] then
    return true
  else
    return false
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:SetIconAsync(IconPath, IconObject, ImgWidget, ImgWidgetIconName)
  if not (IconPath and ImgWidget) or not ImgWidgetIconName then
    return
  end
  if self.IconLoader == nil then
    self.IconLoader = _SP.UIManager:CreateIconLoader("HouseWeeklyDetails")
  end
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, ImgWidget, ImgWidgetIconName)
end

function s_CSM_HBSRGUI_ButlerRewardSystem:OnLoadIcon(Texture, ImgWidget, ImgWidgetIconName)
  if nil == Texture then
    _SP.Logger.LogError("s_CSM_HBSRGUI_ButlerRewardSystem:OnLoadIcon IconObject is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  if ImgWidget then
    local ImageWidget = ImgWidget[ImgWidgetIconName]
    if ImageWidget then
      ImageWidget:SetBrushFromTexture(Texture)
    end
  end
end

function s_CSM_HBSRGUI_ButlerRewardSystem:RequestClaimAllReward(houseId)
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return false
  end
  return butlerSystem:RequestHouseButlerClaimAllPeriodic(houseId)
end

function s_CSM_HBSRGUI_ButlerRewardSystem:RequestDungeonSweep(dungeonID, sweepCount)
  if nil == dungeonID or nil == sweepCount then
    return
  end
  local butlerSystem = self:GetButlerSystem()
  if nil == butlerSystem then
    return
  end
  butlerSystem:DungeonSweepReq(dungeonID, sweepCount)
end

return s_CSM_HBSRGUI_ButlerRewardSystem
