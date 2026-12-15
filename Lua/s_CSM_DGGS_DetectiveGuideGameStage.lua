local s_CSM_DGGS_DetectiveGuideGameStage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DGGS_DetectiveGuideGameStage:OnConstruct(waitingList)
  self.Stage_Max = 0
  self.Stage_Cur = 0
  self.CurEventCount_Sum = 0
  self.CurEventCount_Completed = 0
  self.CurStageRewardState = 1
  self.ItemListSorted = {}
  self.StageInfoSorted = {}
  self:PreInitStageInfo()
  self.RawNewbieTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieTable)
  local NewbieModule = self:GetOtherSubModule("Newbie")
  if not NewbieModule then
    _SP.Logger.LogWarn("s_CSM_DGGS_DetectiveGuideGameStage:OnConstruct NewbieModule not found")
    return
  end
  NewbieModule:InitNewbieNetwork(waitingList)
end

function s_CSM_DGGS_DetectiveGuideGameStage:OnInitialize(waitingList)
  self.DataModule_Newbie = self:GetOtherSubModule("Newbie")
  self.DataSys_Newbie = self.DataModule_Newbie:GetNewbieSystem()
end

function s_CSM_DGGS_DetectiveGuideGameStage:OnUnInitialize()
  self.DataModule_Newbie = nil
  self.DataSys_Newbie = nil
end

function s_CSM_DGGS_DetectiveGuideGameStage:OnActive()
  local NewbieModule = self:GetOtherSubModule("Newbie")
  if not NewbieModule or not NewbieModule:IsDataValid() then
    self:TryExitSystem()
    _SP.Logger.LogWarn("s_CSM_DGGS_DetectiveGuideGameStage:OnActive NewbieModule is invalid, skipping system load")
    return
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:PreInitStageInfo()
  local RawNewbieStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieStageTable)
  if RawNewbieStageTable then
    local Index = 0
    for _, RawNewbieStageInfo in pairs(RawNewbieStageTable) do
      Index = Index + 1
      self.StageInfoSorted[Index] = {
        StageId = RawNewbieStageInfo.ID,
        NameId = RawNewbieStageInfo.Name,
        Reward = RawNewbieStageInfo.Reward
      }
      self.Stage_Max = self.Stage_Max + 1
    end
    table.sort(self.StageInfoSorted, function(a, b)
      return a.StageId < b.StageId
    end)
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:IsGameStageOver()
  for i = 1, self.Stage_Max do
    local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(self.StageInfoSorted[i].StageId)
    if not CurStageInfo or not CurStageInfo.IsRewardGet then
      return false
    end
  end
  return true
end

function s_CSM_DGGS_DetectiveGuideGameStage:InitStageInfo()
  for i = 1, self.Stage_Max do
    local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(self.StageInfoSorted[i].StageId)
    if CurStageInfo and (not CurStageInfo.IsRewardGet or self.Stage_Max == i) then
      self.Stage_Cur = i
      self:UpdateCurStageInfo()
      break
    end
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:UpdateCurStageInfo(JudgeGoNextStage)
  if 0 == self.Stage_Cur then
    return false
  end
  local StageId = self.StageInfoSorted[self.Stage_Cur].StageId
  local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(StageId)
  if CurStageInfo then
    self.CurEventCount_Completed = CurStageInfo.Progress
    self.CurEventCount_Sum = CurStageInfo.Target
  end
  if JudgeGoNextStage and 2 ~= self.CurStageRewardState then
    self.CurStageRewardState = 2
    return true
  end
  local StageRewardState = self:GetStageRewardStateByStageId(StageId)
  self.CurStageRewardState = StageRewardState
  return false
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageRewardStateByStageId(StageId)
  local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(StageId)
  local CurStageRewardState = 1
  if CurStageInfo then
    if CurStageInfo.IsRewardGet then
      CurStageRewardState = 2
    elseif CurStageInfo.Progress >= CurStageInfo.Target and 0 ~= CurStageInfo.Target then
      CurStageRewardState = 0
    else
      CurStageRewardState = 1
    end
  end
  return CurStageRewardState
end

function s_CSM_DGGS_DetectiveGuideGameStage:InitItemListInfo()
  self.ItemListSorted = {}
  if 0 == self.Stage_Cur then
    return
  end
  local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(self.StageInfoSorted[self.Stage_Cur].StageId)
  if CurStageInfo and CurStageInfo.NewbieIDList then
    local Index = 0
    for k, P_NewbieTableId in pairs(CurStageInfo.NewbieIDList) do
      Index = Index + 1
      self.ItemListSorted[Index] = {
        ItemId = P_NewbieTableId,
        RewardState = 1,
        ProgressNumStr = ""
      }
      local NewbieInfo = self.DataModule_Newbie:GetNewbieInfoByID(P_NewbieTableId)
      if NewbieInfo.IsRewardGet then
        self.ItemListSorted[Index].RewardState = 2
        local ProgressNumStrTab = {
          tostring(NewbieInfo.Target),
          "/",
          tostring(NewbieInfo.Target)
        }
        self.ItemListSorted[Index].ProgressNumStr = table.concat(ProgressNumStrTab)
      else
        if NewbieInfo.bFinished then
          self.ItemListSorted[Index].RewardState = 0
        end
        local ProgressNumStrTab = {
          tostring(NewbieInfo.Progress),
          "/",
          tostring(NewbieInfo.Target)
        }
        self.ItemListSorted[Index].ProgressNumStr = table.concat(ProgressNumStrTab)
      end
    end
    table.sort(self.ItemListSorted, function(a, b)
      if a.RewardState == b.RewardState then
        return a.ItemId < b.ItemId
      else
        return a.RewardState < b.RewardState
      end
    end)
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:UpdateItemListInfo()
  local Changed_IndexList = {}
  local NeedSort = false
  if 0 == self.Stage_Cur then
    return Changed_IndexList
  end
  local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(self.StageInfoSorted[self.Stage_Cur].StageId)
  if CurStageInfo and CurStageInfo.NewbieIDList then
    local Index = 0
    for k, P_NewbieTableId in pairs(CurStageInfo.NewbieIDList) do
      Index = Index + 1
      local NewbieInfo = self.DataModule_Newbie:GetNewbieInfoByID(P_NewbieTableId)
      local NewRewardState = 1
      local NewProgressNumStr = ""
      if NewbieInfo.IsRewardGet then
        NewRewardState = 2
      else
        if NewbieInfo.bFinished then
          NewRewardState = 0
        end
        do
          local ProgressNumStrTab = {
            tostring(NewbieInfo.Progress),
            "/",
            tostring(NewbieInfo.Target)
          }
          NewProgressNumStr = table.concat(ProgressNumStrTab)
        end
      end
      for SortedIndex, SortedVal in pairs(self.ItemListSorted) do
        if SortedVal.ItemId == P_NewbieTableId then
          if self.ItemListSorted[SortedIndex].RewardState ~= NewRewardState or self.ItemListSorted[SortedIndex].ProgressNumStr ~= NewProgressNumStr then
            NeedSort = NeedSort or self.ItemListSorted[SortedIndex].RewardState ~= NewRewardState
            self.ItemListSorted[SortedIndex].RewardState = NewRewardState
            self.ItemListSorted[SortedIndex].ProgressNumStr = NewProgressNumStr
            table.insert(Changed_IndexList, SortedIndex)
          end
          break
        end
      end
    end
  end
  return Changed_IndexList, NeedSort
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageInfo()
  return self.Stage_Max, self.Stage_Cur, self.CurEventCount_Sum, self.CurEventCount_Completed, self.CurStageRewardState
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageRewardState()
  return self.CurStageRewardState
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageNameId()
  if 0 == self.Stage_Cur then
    return 0
  end
  return self.StageInfoSorted[self.Stage_Cur].NameId
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageRewardCount()
  if 0 == self.Stage_Cur then
    return 0
  end
  return #self.StageInfoSorted[self.Stage_Cur].Reward
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetStageRewardInfoByListIndex(listIndex)
  if 0 == self.Stage_Cur then
    return nil
  end
  local RewardTabStr = self.StageInfoSorted[self.Stage_Cur].Reward[listIndex]
  if RewardTabStr then
    local IdStr, NumStr = self:SplitRewardStrKeyValue(RewardTabStr)
    local IdNum = tonumber(IdStr)
    return IdNum, NumStr
  end
  return nil
end

function s_CSM_DGGS_DetectiveGuideGameStage:SplitRewardStrKeyValue(rewardTabStr)
  local pos = string.find(rewardTabStr, "=")
  if pos then
    return string.sub(rewardTabStr, 1, pos - 1), string.sub(rewardTabStr, pos + 1)
  else
    return rewardTabStr, ""
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetCurStagePercent()
  if 0 == self.CurEventCount_Sum then
    return 0
  end
  return self.CurEventCount_Completed / self.CurEventCount_Sum
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetItemListSortedCount()
  return #self.ItemListSorted
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetEventItemInfoByListIndex(listIndex)
  if not self.ItemListSorted[listIndex] then
    _SP.Logger.LogWarn("s_CSM_DGGS_DetectiveGuideGameStage:GetEventItemInfoByListIndex invalid index:" .. listIndex)
    return nil
  end
  local EventItemTabId = self.ItemListSorted[listIndex].ItemId
  return self.ItemListSorted[listIndex], self.RawNewbieTable[EventItemTabId]
end

function s_CSM_DGGS_DetectiveGuideGameStage:IsItemRewardAvailableByIndexN(IndexN)
  return 0 == self.ItemListSorted[IndexN].RewardState
end

function s_CSM_DGGS_DetectiveGuideGameStage:ReqShowPreviousStageInfo()
  if self.Stage_Cur > 1 then
    self.Stage_Cur = self.Stage_Cur - 1
    self:UpdateCurStageInfo()
    return true
  else
    return false
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:ReqShowNextStageInfo()
  if self.Stage_Cur < self.Stage_Max then
    local NextStageIndex = self.Stage_Cur + 1
    local StageId = self.StageInfoSorted[NextStageIndex].StageId
    local CurStageInfo = self.DataModule_Newbie:GetNewbieStageInfoByID(StageId)
    if CurStageInfo.bUnlocked then
      self.Stage_Cur = NextStageIndex
      self:UpdateCurStageInfo()
      return true
    else
      local StageInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_NewbieStageTable, StageId)
      if StageInfo and StageInfo.UnFinishDesc then
        local PopupModule = self:GetOtherSubModule("Popup")
        if PopupModule then
          PopupModule:ShowToastWidgetByID(StageInfo.UnFinishDesc)
        end
      end
    end
  end
  return false
end

function s_CSM_DGGS_DetectiveGuideGameStage:ReqReceiveStageRewards()
  if 0 == self.CurStageRewardState then
    self.DataModule_Newbie:RequestClaimNewbieStageReward(self.StageInfoSorted[self.Stage_Cur].StageId)
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:ReqReceiveEventRewards(EventIndex)
  local EventInfo = self.ItemListSorted[EventIndex]
  if EventInfo and 0 == EventInfo.RewardState then
    self.DataModule_Newbie:RequestClaimNewbieEventReward(EventInfo.ItemId)
  end
end

function s_CSM_DGGS_DetectiveGuideGameStage:HasClaimableStageReward()
  return 0 == self.CurStageRewardState
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetCurStageId()
  if 0 == self.Stage_Cur then
    return nil
  end
  return self.StageInfoSorted[self.Stage_Cur].StageId
end

function s_CSM_DGGS_DetectiveGuideGameStage:GetClaimableEventRewardList()
  local Result = {}
  for _, ItemInfo in pairs(self.ItemListSorted) do
    if 0 == ItemInfo.RewardState then
      table.insert(Result, ItemInfo.ItemId)
    end
  end
  return Result
end

function s_CSM_DGGS_DetectiveGuideGameStage:TryExitSystem()
  _SP.Logger.Log("s_CSM_DGGS_DetectiveGuideGameStage:TryExitSystem")
  local SwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.SystemFunctionController.Config.SystemFunctionType.DetectiveGuide)
  if SwitcherHandle then
    SwitcherHandle:OnSystemExit()
    _SP.Logger.Log("s_CSM_DGGS_DetectiveGuideGameStage:TryExitSystem success")
  end
end

return s_CSM_DGGS_DetectiveGuideGameStage
