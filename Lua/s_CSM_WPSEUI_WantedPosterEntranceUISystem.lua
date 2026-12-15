local s_CSM_WPSEUI_WantedPosterEntranceUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RequestActitiyWantedPosterID = 101

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnConstruct(waitingList)
  self.OnEventEnterDataReady = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWeeklyCreditDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSnapShotChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChooseRewardFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMultiRewardActivityDataUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bEnterDataReady = false
  self.curAreaIndex = 0
  self.SelectedLevelIndex = 0
  self.SnapShotLevelIndex = 0
  self.LogicLayer = 1
  self.CurTeamTabType = self.SubModuleConfig.TeamTabType.Choose
  self.bWaitingTeamData = false
  self.MultiRewardActivityDataMap = {}
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnInitialize(waitingList)
  self.WantedPosterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable)
  self.WantedPosterEntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable)
  self.WantedPosterTalentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPTalentTable)
  local MonsterInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPEntryInfoMonster)
  local BattleInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPEntryInfoBattle)
  self.MonsterInfoCfgListByGroupID = {}
  for k, v in pairs(MonsterInfoTable or {}) do
    if not self.MonsterInfoCfgListByGroupID[v.GroupID] then
      self.MonsterInfoCfgListByGroupID[v.GroupID] = {}
    end
    table.insert(self.MonsterInfoCfgListByGroupID[v.GroupID], v)
  end
  self.BattleInfoCfgListByGroupID = {}
  for k, v in pairs(BattleInfoTable or {}) do
    if not self.BattleInfoCfgListByGroupID[v.GroupID] then
      self.BattleInfoCfgListByGroupID[v.GroupID] = {}
    end
    table.insert(self.BattleInfoCfgListByGroupID[v.GroupID], v)
  end
  self.WantedPosterEntranceTeamSystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterEntranceTeamSystem")
  if not self.WantedPosterEntranceTeamSystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceUISystem : WantedPosterEntranceTeamSystem is nil")
    return
  end
  self.WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  if self.WantedPosterEnterModule then
    self.OnChooseRewardSuccessResultHandle = self.WantedPosterEnterModule:RegisterChooseDropSuccessDelegate(self, self.OnChooseRewardSuccess)
  end
  self.WPSettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  if self.WPSettlementModule then
    self.WPSettlementConfirmResultHandle = self.WPSettlementModule:RegisterWPSettlementConfirmResult(self, self.OnSecondSettlementConfirmed)
  end
  self.WPTalentModule = self:GetOtherSubModule("WantedPosterTalent")
  self.WPCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  if self.WPCreditModule then
    self.WeeklyCreditDataChangedHandle = self.WPCreditModule:RegisterOnWeeklyCreditDataChanged(self, self.OnWeeklyCreditDataChange)
  end
  self.WPTeamSystem = self:GetSubModuleOtherSystem("WantedPosterEntranceTeamSystem")
  self.BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  self.MultiRewardActivityModule:RequestMultiRewardActivityData(_SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted, RequestActitiyWantedPosterID)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnActive()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnClear(waitingList)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnUnInitialize()
  if self.WPSettlementModule and self.WPSettlementConfirmResultHandle then
    self.WPSettlementModule:UnregisterWPSettlementConfirmResult(self.WPSettlementConfirmResultHandle)
    self.WPSettlementConfirmResultHandle = nil
  end
  if self.WantedPosterEnterModule and self.OnChooseRewardSuccessResultHandle then
    self.WantedPosterEnterModule:UnRegisterChooseDropSuccessDelegate(self.OnChooseRewardSuccessResultHandle)
    self.OnChooseRewardSuccessResultHandle = nil
  end
  if self.WPCreditModule and self.WeeklyCreditDataChangedHandle then
    self.WPCreditModule:UnRegisterOnWeeklyCreditDataChanged(self.WeeklyCreditDataChangedHandle)
    self.WeeklyCreditDataChangedHandle = nil
  end
  if self.OnSnapShotChanged then
    self.OnSnapShotChanged:RemoveAll()
    self.OnSnapShotChanged = nil
  end
  self.WantedPosterInfoList = {}
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnCoreTick(DeltaTime)
  self:TickWaitingTeamData()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:TickWaitingTeamData()
  if self.bWaitingTeamData and self.WantedPosterEntranceTeamSystem.bWantedTeamInfoRsp then
    self.bWaitingTeamData = false
    self:ShowAreaInfo(self.curAreaIndex)
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if not MultiRewardActivityPlayType or MultiRewardActivityPlayType ~= _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted then
    return
  end
  if not ErrorCode or 0 ~= ErrorCode then
    return
  end
  self.MultiRewardActivityDataMap[TargetID] = Data
  self.OnMultiRewardActivityDataUpdated:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsInMultiRewardActivity()
  if self:GetMultiRewardActivityData() == nil then
    return false
  end
  return true
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetMultiRewardActivityData()
  return self.MultiRewardActivityDataMap[RequestActitiyWantedPosterID]
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:TryReqWPData(GroupID, WaitingList)
  self.WantedPosterEnterModule:InitNetworkData(GroupID, WaitingList)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:InitWantedPosterInfo()
  self.WantedPosterInfoList = {}
  for id, wantedPosterInfo in pairs(self.WantedPosterTable) do
    if wantedPosterInfo.WantedMode == self.WantedMode and wantedPosterInfo.Group == self.WantedGroup then
      self.WantedPosterInfoList[#self.WantedPosterInfoList + 1] = {
        ID = wantedPosterInfo.ID,
        Name = wantedPosterInfo.Name,
        AssistCount = wantedPosterInfo.AssistCount,
        TreeID = wantedPosterInfo.TreeID,
        UnlockCondition = wantedPosterInfo.UnlockCondition,
        TreeItemID = self.WPTalentModule:GetTalentCostItem(wantedPosterInfo.TreeID)
      }
    end
  end
  table.sort(self.WantedPosterInfoList, function(a, b)
    local diffA = a.ID or 0
    local diffB = b.ID or 0
    return diffA < diffB
  end)
  for index, wantedPosterInfo in pairs(self.WantedPosterInfoList) do
    if self.SwitchWantedPosterID and self.SwitchWantedPosterID == wantedPosterInfo.ID and self.hasSwitchShowInfo then
      self.SwitchWantedPosterID = nil
      self.curAreaIndex = index
      break
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantedPosterInfoList()
  return self.WantedPosterInfoList or {}
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:SetLogicLayer(newLogicLayer)
  self.LogicLayer = newLogicLayer
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:ShowAreaInfo(AreaIndex)
  if not self.WantedPosterEntranceTeamSystem.bWantedTeamInfoRsp then
    self.bWaitingTeamData = true
    _SP.Logger.LogFormat("s_CSM_WPSEUI_WantedPosterEntranceUISystem:ShowAreaInfo failed bWantedTeamInfoRsp is false")
    return
  end
  self.LogicLayer = self.LogicLayer + 1
  self:RefreashAreaLevelInfo(AreaIndex)
  self.WantedPosterEntranceTeamSystem:RefreshWantedTeamInfo()
  self.ViewModel:OpenWidget("UMG_WPUI_Entrance_AreaInfo")
  self.ViewModel:OpenWidget("UMG_WPUI_Entrance_MultipleTeam")
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:HiddenAreaInfo()
  self.LogicLayer = self.LogicLayer - 1
  self.ViewModel:CloseWidget("UMG_WPUI_Entrance_AreaInfo")
  self.ViewModel:CloseWidget("UMG_WPUI_Entrance_MultipleTeam")
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:RefreashAreaLevelInfo(AreaIndex)
  self.curAreaIndex = AreaIndex
  self.AreaLevelInfoList = {}
  local wantedPosterID = self.WantedPosterInfoList[AreaIndex].ID
  for id, wantedPosterEntryInfo in pairs(self.WantedPosterEntryTable) do
    if wantedPosterEntryInfo.WantedPosterID == wantedPosterID then
      self.AreaLevelInfoList[#self.AreaLevelInfoList + 1] = {
        EntryID = id,
        Difficulty = wantedPosterEntryInfo.Difficulty,
        UnlockCondition = wantedPosterEntryInfo.UnlockCondition,
        FirstAwardDisplay = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(wantedPosterEntryInfo.FirstAward),
        UnlockBlessDisplay = wantedPosterEntryInfo.UnlockBlessDisplay,
        UnlockRelicDisplay = wantedPosterEntryInfo.UnlockRelicDisplay,
        ScoreDisplay = wantedPosterEntryInfo.ScoreDisplay,
        TalentPointDisplay = wantedPosterEntryInfo.TalentPointDisplay,
        ExpAwardDisplay = wantedPosterEntryInfo.ExpAwardDisplay,
        RecommendLevel = wantedPosterEntryInfo.RecommendLevel,
        InfoBattleGroup = wantedPosterEntryInfo.InfoBattleGroup,
        InfoMonsterGroup = wantedPosterEntryInfo.InfoMonsterGroup,
        InfoMonsterLevel = wantedPosterEntryInfo.InfoMonsterLevel,
        MaxWorldLevel = wantedPosterEntryInfo.MaxWorldLevel,
        OptionalAwardDisplay = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(wantedPosterEntryInfo.OptionalAward),
        bIsUnlock = self.WantedPosterEnterModule:IsEntryUnlocked(id),
        FinishCount = self.WantedPosterEnterModule:GetEntryFinishCount(id),
        NewUnlock = self.WantedPosterEnterModule:IsEntryUnlocked(id) and 0 == self.WantedPosterEnterModule:GetEntryFinishCount(id)
      }
    end
  end
  table.sort(self.AreaLevelInfoList, function(a, b)
    local diffA = a.Difficulty or 0
    local diffB = b.Difficulty or 0
    return diffA < diffB
  end)
  self:CheckSnapShot()
  if not self.hasSwitchShowInfo or 0 == self.SelectedLevelIndex then
    self.SelectedLevelIndex = self.bSnapShot and self.SnapShotLevelIndex or self:GetHighestLevelIndex()
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantePosterIdByEntryId(EntryIdArray)
  if not self.WantedPosterEntryTable then
    _SP.Logger.LogError("s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantePosterIdByEntryId can not get WantedPosterEntryTable!")
    return {}
  end
  local WantedPosterIdArray = {}
  local IsAddWantedPosterID = {}
  for k, v in pairs(EntryIdArray) do
    if self.WantedPosterEntryTable[v] then
      local WantedPosterID = self.WantedPosterEntryTable[v].WantedPosterID
      if not IsAddWantedPosterID[WantedPosterID] then
        WantedPosterIdArray[#WantedPosterIdArray + 1] = WantedPosterID
        IsAddWantedPosterID[WantedPosterID] = true
      end
    end
  end
  return WantedPosterIdArray
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantedPosterIdIndexByWantedPosterId(WantedPosterId)
  if not self.WantedPosterInfoList then
    _SP.Logger.LogError("s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantedPosterIdIndexByWantedPosterId can not get WantedPosterInfoList!")
    return
  end
  local Index = 1
  for id, wantedPosterEntryInfo in ipairs(self.WantedPosterInfoList) do
    if wantedPosterEntryInfo.ID == WantedPosterId then
      return Index
    end
    Index = Index + 1
  end
  _SP.Logger.LogError("s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWantedPosterIdIndexByWantedPosterId self.WantedPosterInfoList can not get WantedPosterId!")
  return nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:SetSelectedLevelIndex(Index)
  self.SelectedLevelIndex = Index
  self.WantedPosterEntranceTeamSystem:OnSelectedLevelChanged()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurAreaName()
  return self.WantedPosterInfoList[self.curAreaIndex].Name
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurAreaAssistCount()
  return self.WantedPosterInfoList[self.curAreaIndex].AssistCount
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurTreeID()
  local TreeIDList = self.WantedPosterEnterModule:GetWPTalentID(self.WantedGroup)
  return TreeIDList[1]
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurAreaTreeItemTransID()
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.WantedPosterInfoList[self.curAreaIndex].TreeItemID)
  return ItemUIInfo and ItemUIInfo.Name or nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurAreaWeeklyPointItemTransID()
  local P_WantedPosterConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  if not P_WantedPosterConfig or not P_WantedPosterConfig.CreditItemId then
    return nil
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, math.tointeger(tonumber(P_WantedPosterConfig.CreditItemId)))
  return ItemUIInfo and ItemUIInfo.Name or nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetAreaLevelInfoList()
  return self.AreaLevelInfoList or {}
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurLevelUnlockInfo()
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  local unlock_condition_id = curLevelInfo and curLevelInfo.UnlockCondition or nil
  if nil == unlock_condition_id then
    return nil, nil
  end
  local global_event_module = self:GetOtherSubModule("GlobalEvent")
  if nil ~= global_event_module then
    return global_event_module:GetUnlockConditionUnFinishDesc(unlock_condition_id, true)
  end
  local unlock_condition = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, unlock_condition_id)
  return unlock_condition and unlock_condition.UnFinishDesc or nil, nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsWPUnlock(wantedPosterID)
  return self.WantedPosterEnterModule:IsWantedPosterUnlocked(wantedPosterID)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurLevelUnlock()
  return self.AreaLevelInfoList[self.SelectedLevelIndex].bIsUnlock
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurLevelEntryID()
  return self.AreaLevelInfoList[self.SelectedLevelIndex].EntryID
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetNewSubLevelText()
  for i, v in ipairs(self.AreaLevelInfoList) do
    if v.NewUnlock then
      return self:Trans2Roman(v.Difficulty)
    end
  end
  return -1
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetTalentInfo()
  local TreeIDList = self.WantedPosterEnterModule:GetWPTalentID(self.WantedGroup)
  if TreeIDList[1] then
    local talentTableInfo = self.WantedPosterTalentTable[TreeIDList[1]]
    if talentTableInfo then
      local transID = talentTableInfo and talentTableInfo.Name or nil
      local maxNum, curNum = self.WPTalentModule:GetTalentNodeNum(TreeIDList[1])
      return maxNum, curNum, transID
    end
    return 0, 0, nil
  end
  return 0, 0, nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetWeeklyPointsInfo()
  local CreditSystem = self.WPCreditModule:GetSubModuleSystem("Credit")
  local CurPoints = CreditSystem:GetPlayerWeeklyCredit() or 0
  local MaxPoints = CreditSystem:GetPlayerWeeklyCreditMax() or 0
  return CurPoints, MaxPoints
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:CheckTalentMax()
  local TreeIDList = self.WantedPosterEnterModule:GetWPTalentID(self.WantedGroup)
  if TreeIDList[1] then
    local maxPoint, allPoint = self.WPTalentModule:GetTalentPointsFull(TreeIDList[1])
    return allPoint == maxPoint
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsTalentUnlock()
  local talentList = self.WantedPosterEnterModule:GetWPTalentID(self.WantedGroup)
  return self.WPTalentModule:IsTalentUnlock(talentList[1])
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsCreatureResearchUnlock()
  return true
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsWeeklyPointsUnlock()
  if self.WPCreditModule then
    return self.WPCreditModule:IsWeeklyCreditUnLock()
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:CheckWeeklyPointsMax()
  if self.WPCreditModule then
    return not self.WPCreditModule:IsWeeklyCreditReachMax()
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsWPHasNewSub()
  return self.WantedPosterEnterModule:IsWPHasNewSub(self.WantedPosterInfoList[self.curAreaIndex].ID)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnEnterDataReady()
  self:InitWantedPosterInfo()
  self.bEnterDataReady = true
  self.OnEventEnterDataReady:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsEnterDataReady()
  return self.bEnterDataReady
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetHighestLevelIndex()
  if not self.AreaLevelInfoList or 0 == #self.AreaLevelInfoList then
    return 1
  end
  local HighestDifficultyIndex = 1
  for i = 1, #self.AreaLevelInfoList do
    if self.AreaLevelInfoList[i].bIsUnlock and i > HighestDifficultyIndex then
      HighestDifficultyIndex = i
    end
  end
  return HighestDifficultyIndex
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetBlessInfo(BlessID)
  local BlessInfo = {}
  BlessInfo.NameID = -1
  BlessInfo.DescID = -1
  BlessInfo.MainIconID = 1
  BlessInfo.SubIconID = 1
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessID)
  if BlessUIConfig then
    BlessInfo.NameID = BlessUIConfig.Name
    BlessInfo.DescID = BlessUIConfig.Desc
    BlessInfo.MainIconID = BlessUIConfig.MainIconId
    BlessInfo.SubIconID = BlessUIConfig.SubIconId
  end
  local MainIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, BlessInfo.MainIconID)
  if MainIconConfig then
    BlessInfo.MainIconPath = MainIconConfig.IconPath
  end
  local SubIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, BlessInfo.SubIconID)
  if SubIconConfig then
    BlessInfo.SubIconPath = SubIconConfig.IconPath
  end
  local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
  if BlessConfig then
    BlessInfo.BlessType = BlessConfig.BlessType
  end
  return BlessInfo
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetRelicInfo(ID)
  local RelicInfo = {}
  local RelicA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, ID)
  if RelicA then
    RelicInfo.Quality = RelicA.Quality + 1
  else
    _SP.Logger.LogWarn("s_CSM_WPEUI_WantedPosterEnterUI: GetRelicInfo ID :" .. ID)
  end
  local RelicB = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, ID)
  if RelicB then
    RelicInfo.IconPath = RelicB.IconPath
  end
  return RelicInfo
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:AnalysisReward(InAwardList)
  local AwardList = {}
  for _, AwardInfo in pairs(InAwardList) do
    local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
    local AwardInfo = {}
    AwardInfo.ItemID = Array[1] or 1
    AwardInfo.Num = Array[2] or 1
    AwardList[#AwardList + 1] = AwardInfo
  end
  return AwardList
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetBattlePassData()
  local BattlePassID = self.WantedGroup and self.WantedPosterEnterModule:GetWPBattlePass(self.WantedGroup)
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  local DataInfo = {}
  if BattlePassID then
    DataInfo.Level = BattlePassModule:GetBattlePassLevel(BattlePassID)
    DataInfo.ClaimLevel = BattlePassModule:GetBattlePassClaimedRewardLevel(BattlePassID)
    DataInfo.CurExp = BattlePassModule:GetBattlePassLevelExp(BattlePassID)
    DataInfo.MaxExp = BattlePassModule:GetBattlePassLevelTotalExp(BattlePassID)
    DataInfo.MaxLevel = BattlePassModule:GetBattlePassMaxLevel(BattlePassID)
  else
    DataInfo.Level = 0
    DataInfo.ClaimLevel = 0
    DataInfo.CurExp = 0
    DataInfo.MaxExp = 0
    DataInfo.MaxLevel = 0
  end
  return DataInfo
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:CheckBattlePassMax()
  local BattlePassID = self.WantedGroup and self.WantedPosterEnterModule:GetWPBattlePass(self.WantedGroup)
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  if BattlePassID then
    local CurExp = BattlePassModule:GetBattlePassLevelExp(BattlePassID)
    local MaxExp = BattlePassModule:GetBattlePassLevelTotalExp(BattlePassID)
    return CurExp >= MaxExp
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetQualityColorByRewardName(Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  end
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig and WantedPosterQualityColorConfig.Color then
    LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
  end
  return LinearColor
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:CheckSnapShot()
  local wantedPosterID = self.WantedPosterInfoList[self.curAreaIndex].ID
  local SnapShot = self.WantedPosterEnterModule:GetSnapShot(wantedPosterID)
  if nil ~= SnapShot and 0 ~= SnapShot.EntryID then
    for i, v in ipairs(self.AreaLevelInfoList) do
      if v.EntryID == SnapShot.EntryID then
        self.SnapShotLevelIndex = i
        self.bSnapShot = true
        self.OnSnapShotChanged:Broadcast(self.bSnapShot)
        return
      end
    end
  end
  self.bSnapShot = false
  self.OnSnapShotChanged:Broadcast(self.bSnapShot)
  return
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetSnapShot()
  return self.bSnapShot
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:HandleSnapShot(LevelIndex)
  if self.bSnapShot and LevelIndex ~= self.SnapShotLevelIndex then
    local EntryName = _SP.MultiLanguageManager:GetLanguageTransData(self:GetCurAreaName())
    local RomaLevel = self:Trans2Roman(self.AreaLevelInfoList[self.SnapShotLevelIndex].Difficulty)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1910000141, nil, EntryName, RomaLevel)
    return true
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:HandleSnapShotCharacter()
  if self.bSnapShot then
    local EntryName = _SP.MultiLanguageManager:GetLanguageTransData(self:GetCurAreaName())
    local RomaLevel = self:Trans2Roman(self.AreaLevelInfoList[self.SnapShotLevelIndex].Difficulty)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1910000232, nil, EntryName, RomaLevel)
    return true
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:Trans2Roman(Num)
  if Num <= 0 or Num >= 4000 then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content : Trans2Roman Num is Over Range")
    return "I"
  end
  local RomanNumerals = {
    {1000, "M"},
    {900, "CM"},
    {500, "D"},
    {400, "CD"},
    {100, "C"},
    {90, "XC"},
    {50, "L"},
    {40, "XL"},
    {10, "X"},
    {9, "IX"},
    {5, "V"},
    {4, "IV"},
    {1, "I"}
  }
  local Result = ""
  for _, pair in ipairs(RomanNumerals) do
    local value, symbol = pair[1], pair[2]
    while Num >= value do
      Result = Result .. symbol
      Num = Num - value
    end
  end
  return Result
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:ShowCharacterList()
  self.LogicLayer = self.LogicLayer + 1
  self.ViewModel:OpenWidget("UMG_WPUI_Entrance_RoleList")
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:HiddenCharacterList()
  self.LogicLayer = self.LogicLayer - 1
  self.ViewModel:CloseWidget("UMG_WPUI_Entrance_RoleList")
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetSelectedLevelRewardsNum()
  local itemNumTable = {}
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  if not curLevelInfo then
    return itemNumTable
  end
  if curLevelInfo.OptionalAwardDisplay then
    for _, AwardInfo in pairs(curLevelInfo.OptionalAwardDisplay) do
      local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
      local ItemID = Array[1] or 1
      local Num = Array[2] or 1
      if not itemNumTable[ItemID] then
        itemNumTable[ItemID] = Num
      else
        itemNumTable[ItemID] = itemNumTable[ItemID] + Num
      end
    end
  end
  if not curLevelInfo.FinishCount or 0 == curLevelInfo.FinishCount then
    return itemNumTable
  end
  if curLevelInfo.FirstAwardDisplay then
    for _, AwardInfo in pairs(curLevelInfo.FirstAwardDisplay) do
      local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
      local ItemID = Array[1] or 1
      local Num = Array[2] or 1
      if not itemNumTable[ItemID] then
        itemNumTable[ItemID] = Num
      else
        itemNumTable[ItemID] = itemNumTable[ItemID] + Num
      end
    end
  end
  return itemNumTable
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:CheckBagFull()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    return PlayerDetailDataModule:CheckBagFull(self:GetSelectedLevelRewardsNum(), true)
  end
  return false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:ReqEnterWantedPoster()
  if self:CheckBagFull() then
    local Args = {
      title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014) or "",
      content = _SP.MultiLanguageManager:GetLanguageTransData(1970000035) or "",
      isNotShowClose = true
    }
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(Args)
    return
  end
  _SP.Logger.LogFormat("s_CSM_WPSEUI_WantedPosterEntranceUISystem:ReqIntoWantedPoster, AreaIndex = %s, LevelIndex = %s, EntryID = %s", self.curAreaIndex, self.SelectedLevelIndex, self:GetCurLevelEntryID())
  self.bEnteringWantedPoster = true
  self.WantedPosterEnterModule:RequestEnterWP(self:GetCurLevelEntryID())
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:ReqStopWantedPoster()
  local wantedPosterID = self.WantedPosterInfoList[self.curAreaIndex].ID
  local SnapShot = self.WantedPosterEnterModule:GetSnapShot(wantedPosterID)
  if not SnapShot then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceUISystem:ReqStopWantedPoster no SnapShot, Settlement failed")
    return
  end
  if self.WPSettlementModule then
    if not SnapShot.EntryStep or SnapShot.EntryStep <= 0 then
      self.WPSettlementModule:CloseWPSettlementConfirmPopup(true)
    else
      self.WPSettlementModule:OpenWPSettlementConfirmPopup(SnapShot.EntryID, SnapShot.EntryStep)
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnSecondSettlementConfirmed(bConfirmSettlement)
  if true == bConfirmSettlement then
    local wantedPosterID = self.WantedPosterInfoList[self.curAreaIndex].ID
    local SnapShot = self.WantedPosterEnterModule:GetSnapShot(wantedPosterID)
    if not SnapShot then
      _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnSecondSettlementConfirmed no SnapShot, Settlement failed")
      return
    end
    if self.WPSettlementModule then
      if not self.WPSettlementOverHandler then
        self.WPSettlementOverHandler = self.WPSettlementModule:RegisterSettlementOver(self, self.OnSettlementOver)
      end
      self.WPSettlementModule:RegisterSettlementUIClose(self, self.OnEndSettlement)
      self.WPSettlementModule:RequestOutsideWPSettlement(SnapShot.EntryID)
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnEndSettlement()
  self.WPSettlementModule:UnregisterSettlementUIClose()
  self:CheckSnapShot()
  self.WantedPosterEntranceTeamSystem:OnSelectedLevelChanged()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnSettlementOver()
  if self.WPSettlementOverHandler then
    self.WPSettlementModule:UnregisterSettlementOver(self.WPSettlementOverHandler)
    self.WPSettlementOverHandler = nil
  end
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_WPUI_Entrance_Panel")
  if Controller then
    Controller:InitStaticTrans()
  end
  self.WantedPosterEntranceTeamSystem:TryReqWantedTeamSingle()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:JumpToCharacterShow()
  local InstIDList = self.WantedPosterEntranceTeamSystem.TeamInfos
  if InstIDList[1] > 0 then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      InstID = InstIDList[1],
      TeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED,
      TeamIDList = {
        self:GetCurLevelEntryID()
      }
    }, "Full")
  else
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", nil, "Full")
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnWeeklyCreditDataChange()
  self.OnWeeklyCreditDataChanged:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCreatureIconPath(Name)
  return self.SubModuleConfig.IconPathList[Name]
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:SetInDragMode(bInDragMode)
  self.bInDragMode = bInDragMode
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsInDragMode()
  return self.bInDragMode or false
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:DragFromCharacterList(RoleID, CharacterSlot)
  self.DragRoleID = RoleID
  self.DragFrom = CharacterSlot
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:DragToCharacterList(CharacterSlot)
  self.DragTo = CharacterSlot
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:ClearDragTo()
  self.DragTo = nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:DragInCharacter()
  if not self.WPTeamSystem then
    return
  end
  if self.DragFrom and self.DragTo then
    self.WPTeamSystem:ExchangeRoleSlot(self.DragFrom, self.DragTo)
    self.WPTeamSystem:SaveTeamData()
  end
  self.DragGemID = nil
  self.DragFrom = nil
  self.DragTo = nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:NeedChooseReward()
  local CanChooseCount = self:GetMaxCanChooseRewardCount()
  if not CanChooseCount or CanChooseCount <= 0 then
    return false
  end
  return true
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetMaxCanChooseRewardCount()
  if not self.WantedPosterEnterModule then
    return 0
  end
  local EntryID = self:GetCurLevelEntryID()
  local MaxCount = self.WantedPosterEnterModule:GetChooseDropItemAll(EntryID)
  return MaxCount or 0
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:IsChooseReward()
  local RewardList = self:GetHasChooseRewardList()
  if not RewardList or #RewardList <= 0 then
    return false
  end
  return true
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetHasChooseRewardList()
  if not self.WantedPosterEnterModule then
    return {}
  end
  local EntryID = self:GetCurLevelEntryID()
  local IndexList = self.WantedPosterEnterModule:GetEntryChooseItems(EntryID) or {}
  table.sort(IndexList, function(a, b)
    if a ~= b then
      return a < b
    end
    return false
  end)
  local _, ItemInfoList = self.WantedPosterEnterModule:GetChooseDropItem(EntryID, IndexList)
  return ItemInfoList
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetNormalRewardList()
  local itemNumTable = {}
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  if not curLevelInfo then
    return itemNumTable
  end
  if curLevelInfo.OptionalAwardDisplay then
    for _, AwardInfo in pairs(curLevelInfo.OptionalAwardDisplay) do
      local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
      local ItemID = Array[1] or 1
      local Num = Array[2] or 1
      itemNumTable[#itemNumTable + 1] = {
        ItemID = tonumber(ItemID),
        ItemCount = tonumber(Num)
      }
    end
  end
  return itemNumTable
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OpenChooseRewardFrame()
  local EntryID = self:GetCurLevelEntryID()
  local ActiveParams = {}
  local _, RewardList = self.WantedPosterEnterModule:GetChooseDropItemAll(EntryID)
  ActiveParams.CanChooseRewardList = RewardList
  ActiveParams.HasChooseRewardIndexList = self.WantedPosterEnterModule:GetEntryChooseItems(EntryID)
  ActiveParams.CanChooseMaxCount = self:GetMaxCanChooseRewardCount()
  
  function ActiveParams.OnConfirmDelegate(IndexList)
    self:OnConfirmChooseReward(IndexList)
  end
  
  _SP.SystemFunctionController:SwitchMutexGroup("ChooseReward", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChooseReward", ActiveParams, false)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnConfirmChooseReward(IndexList)
  if not self.WantedPosterEnterModule then
    return
  end
  if not IndexList or #IndexList ~= self:GetMaxCanChooseRewardCount() then
    return
  end
  local EntryID = self:GetCurLevelEntryID()
  self.WantedPosterEnterModule:RequestChooseDropItem(EntryID, IndexList)
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:OnChooseRewardSuccess()
  self.OnChooseRewardFinished:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCharacterClientTableConfig(CharacterID)
  local C_CharacterClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  return C_CharacterClientTableRow or nil
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:HasCurLevelDetailInfo()
  local BattleInfoGroup = self:GetCurSelectLevelInfoBattleGroup()
  local MonsterInfoGroup = self:GetCurSelectLevelInfoMonsterGroup()
  if not BattleInfoGroup and not MonsterInfoGroup then
    return false
  end
  return true
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurSelectLevelInfoBattleGroup()
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  if not curLevelInfo then
    return
  end
  return curLevelInfo.InfoBattleGroup
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurSelectLevelInfoMonsterGroup()
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  if not curLevelInfo then
    return
  end
  return curLevelInfo.InfoMonsterGroup
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurSelectLevelMonsterLevel()
  local curLevelInfo = self.AreaLevelInfoList[self.SelectedLevelIndex]
  if not curLevelInfo then
    return
  end
  return curLevelInfo.InfoMonsterLevel
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetMonsterInfoCfgListByGroupID(GroupID)
  local OutList = {}
  if not self.MonsterInfoCfgListByGroupID then
    return OutList
  end
  local CfgList = self.MonsterInfoCfgListByGroupID[GroupID]
  for k, v in pairs(CfgList or {}) do
    OutList[#OutList + 1] = v
  end
  table.sort(OutList, function(a, b)
    if a.ID ~= b.ID then
      return a.ID < b.ID
    end
    return false
  end)
  return OutList
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetBattleInfoCfgListByGroupID(GroupID)
  local OutList = {}
  if not self.BattleInfoCfgListByGroupID then
    return OutList
  end
  local CfgList = self.BattleInfoCfgListByGroupID[GroupID]
  for k, v in pairs(CfgList or {}) do
    OutList[#OutList + 1] = v
  end
  table.sort(OutList, function(a, b)
    if a.ID ~= b.ID then
      return a.ID < b.ID
    end
    return false
  end)
  return OutList
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetFreeStaminaRemaining()
  if not self.WantedPosterEnterModule then
    return 0
  end
  if not self.WantedPosterEnterModule.GetFreeStaminaRemaining then
    return 0
  end
  return self.WantedPosterEnterModule:GetFreeStaminaRemaining() or 0
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetItemRareByMonsterID(MonsterID)
  if not self.BattleMonsterSubModule then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Blue
  end
  local MonsterTier = self.BattleMonsterSubModule:GetMonsterTypeByArcheTypeID(MonsterID)
  if MonsterTier == _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Gold
  elseif MonsterTier == _SP.DataManager.DataEnumTypeConfig.MonsterTier.Elite then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Purple
  else
    return _SP.DataManager.DataEnumTypeConfig.Rare.Blue
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:GetCurTeamTabType()
  return self.CurTeamTabType
end

function s_CSM_WPSEUI_WantedPosterEntranceUISystem:SetCurTeamTabType(TabType)
  self.CurTeamTabType = TabType
end

return s_CSM_WPSEUI_WantedPosterEntranceUISystem
