local s_CSM_WPSUI_WantedPosterSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPSUI_WantedPosterSettlementUI:OnConstruct(waitingList)
  self.AudioIdTab = {14042}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnInitialize(waitingList)
  self.EndlessContentInfoGroupMap = {}
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.PlayerDetailDataModule = PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI : PlayerDetailSystem is nil")
    return
  end
  local WantedPosterEndlessContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPEndlessContent)
  for key, EndlessContentInfo in pairs(WantedPosterEndlessContentTable) do
    if not self.EndlessContentInfoGroupMap[EndlessContentInfo.GroupID] then
      self.EndlessContentInfoGroupMap[EndlessContentInfo.GroupID] = {}
    end
    self.EndlessContentInfoGroupMap[EndlessContentInfo.GroupID][#self.EndlessContentInfoGroupMap[EndlessContentInfo.GroupID] + 1] = EndlessContentInfo
  end
  for groupID, infoList in pairs(self.EndlessContentInfoGroupMap) do
    table.sort(infoList, function(a, b)
      if a.EndlessCountLowerBound ~= b.EndlessCountLowerBound then
        return a.EndlessCountLowerBound < b.EndlessCountLowerBound
      end
      return false
    end)
  end
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnActive()
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnClear(waitingList)
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnUnInitialize()
  if self.ObserverHandle then
    self.ObserverHandle:UnRegisterOnSystemFunctionDeActive(self.OnObtainItemsDeActiveHandle)
    self.ObserverHandle = nil
    self.OnObtainItemsDeActiveHandle = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetWantedPosterProgress()
  local CurProgress = 0
  local MaxProgress = 0
  if self.WantedPosterGameplayModule then
    local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
    if WantedStepInfo then
      CurProgress = WantedStepInfo.CurrentStepInfo.Step
      MaxProgress = WantedStepInfo.TotalStepProcess
    end
  end
  return CurProgress, MaxProgress
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetBlessInfo(BlessID)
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

function s_CSM_WPSUI_WantedPosterSettlementUI:SortBless(BlessTbl)
  local BlessConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable)
  if BlessConfig then
    table.sort(BlessTbl, function(a, b)
      local Quality_A = BlessConfig[a].BlessType
      local Quality_B = BlessConfig[b].BlessType
      if Quality_A == Quality_B then
        return a < b
      else
        return Quality_A > Quality_B
      end
    end)
  end
  return BlessTbl
end

function s_CSM_WPSUI_WantedPosterSettlementUI:RebuildBondTable(Bonds)
  local BondTable = {}
  for _, BondInfo in pairs(Bonds) do
    local BondConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, BondInfo.ID)
    local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, BondInfo.ID)
    local BondTemp = {}
    BondTemp.BondID = BondInfo.ID
    BondTemp.Point = BondInfo.Point
    BondTemp.Level = 0
    BondTemp.LevelPointList = {}
    BondTemp.BondType = 1
    if BondUIConfig then
      BondTemp.IconPath = BondUIConfig.IconPath
    end
    if BondConfig then
      BondTemp.BondType = BondConfig.BondType
      BondTemp.Level = 0
      BondTemp.LevelPointList = BondConfig.Bond or {}
      local Length = _SP.SPUtil.CountTableNum(BondTemp.LevelPointList)
      if Length > 0 then
        for i = 1, Length do
          if BondTemp.Point >= BondTemp.LevelPointList[i] then
            BondTemp.Level = i
          end
        end
      end
    end
    if BondTemp and BondTemp.Level and BondTemp.Level > 0 then
      BondTable[#BondTable + 1] = BondTemp
    end
  end
  table.sort(BondTable, function(a, b)
    if a.Level == b.Level then
      return a.BondID > b.BondID
    else
      return a.Level > b.Level
    end
  end)
  return BondTable
end

function s_CSM_WPSUI_WantedPosterSettlementUI:AnalysisWPID(EntryID)
  local EntryInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
  local WPInfo = {}
  WPInfo.ID = EntryID
  if EntryInfo then
    WPInfo.WantedPosterID = EntryInfo.WantedPosterID
    WPInfo.Difficulty = EntryInfo.Difficulty
    WPInfo.RecommendLevel = EntryInfo.RecommendLevel
  end
  local EntryMainInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WPInfo.WantedPosterID)
  if EntryMainInfo then
    WPInfo.Name = EntryMainInfo.Name or 1011100001
  end
  return WPInfo
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OpenObtainItemsPopup()
  local AwardFirst = self.SettlementInfo.AwardFirst
  if #AwardFirst > 0 then
    self.ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ObtainItems)
    if self.ObserverHandle then
      self.OnObtainItemsDeActiveHandle = self.ObserverHandle:RegisterOnSystemFunctionDeActive(self, self.OnObtainItemsDeActive)
    end
    local AwardTable = {}
    for _, v in pairs(AwardFirst) do
      local TempTable = {}
      TempTable.id = v.ItemID
      TempTable.num = v.ItemNum
      AwardTable[#AwardTable + 1] = TempTable
    end
    local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
    if nil ~= SystemFunctionController then
      SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", AwardTable, "ObtainItemsUI")
    end
  else
    self.ViewModel:OpenWidget("UMG_BW_WPUI_Settlement")
  end
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OnObtainItemsDeActive()
  self.ViewModel:OpenWidget("UMG_BW_WPUI_Settlement")
end

function s_CSM_WPSUI_WantedPosterSettlementUI:AnalysisReward(ID, HistoryUnlimitedNum)
  local AwardList = {}
  local StepInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterStepCountTable, ID)
  local AwardCountMap = {}
  local ItemIdListBySort = {}
  if StepInfo then
    for _, AwardInfo in ipairs(StepInfo.Award) do
      local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
      local ItemID = tonumber(Array[1] or 0)
      local ItemNum = tonumber(Array[2] or 0)
      AwardCountMap[ItemID] = (AwardCountMap[ItemID] or 0) + ItemNum
      ItemIdListBySort[#ItemIdListBySort + 1] = ItemID
    end
    if HistoryUnlimitedNum and HistoryUnlimitedNum > 0 then
      local EntryTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, StepInfo.EntryID)
      if EntryTableInfo and EntryTableInfo.EndlessContentGroup then
        for i = 1, HistoryUnlimitedNum do
          local EndlessContentInfo = self:GetEndlessContentInfoByBound(EntryTableInfo.EndlessContentGroup, i)
          if EndlessContentInfo then
            for _, AwardInfo in pairs(StepInfo.Award) do
              local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
              local ItemID = tonumber(Array[1] or 0)
              local ItemNum = tonumber(Array[2] or 0)
              AwardCountMap[ItemID] = (AwardCountMap[ItemID] or 0) + ItemNum
            end
          end
        end
      end
    end
  end
  for _, ItemID in ipairs(ItemIdListBySort) do
    local ItemNum = AwardCountMap[ItemID] or 0
    local ShowNum = self:GetItemShowNumber(ItemID, ItemNum)
    if ShowNum and ShowNum > 0 then
      local AwardInfo = {}
      AwardInfo.ItemID = ItemID
      AwardInfo.Num = ShowNum
      AwardList[#AwardList + 1] = AwardInfo
    end
  end
  return AwardList
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetEndlessContentInfoByBound(groupID, bound)
  local EndlessContentGroupInfoList = self.EndlessContentInfoGroupMap[groupID]
  local MaxContentInfo
  for _, info in ipairs(EndlessContentGroupInfoList or {}) do
    if bound >= info.EndlessCountLowerBound then
      MaxContentInfo = info
    end
  end
  return MaxContentInfo
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetItemShowNumber(ItemID, ItemCount)
  local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
  if not ItemInfo then
    return ItemCount
  end
  if ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddWantedCredit then
    local MaxCount = self:GetWantedPosterCreditCanHaveMaxCount()
    return math.min(ItemCount, MaxCount)
  elseif ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.WantedTalentPoint then
    local MaxCount = self:GetWantedPosterTalentCanHaveMaxCount(ItemInfo.Param and ItemInfo.Param[1] or 1, ItemCount)
    return math.min(ItemCount, MaxCount)
  elseif ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddBPExp then
    local MaxCount = self:GetBPExpCanHaveMaxCount(ItemInfo.Param and ItemInfo.Param[1] or 1001)
    return math.min(ItemCount, MaxCount)
  end
  return ItemCount
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetWantedPosterCreditCanHaveMaxCount()
  local WantedPosterCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  if WantedPosterCreditModule then
    local MaxCanHaveCount = WantedPosterCreditModule:GetCurrentWeeklyObtainableCredit()
    return MaxCanHaveCount
  end
  return 0
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetWantedPosterTalentCanHaveMaxCount(groupIndex, itemCount)
  local WantedPosterTalentModule = self:GetOtherSubModule("WantedPosterTalent")
  local WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterTalentModule and WantedPosterEnterModule then
    local TreeIDList = WantedPosterEnterModule:GetWPTalentID(groupIndex)
    if TreeIDList and TreeIDList[1] then
      local TalentID = TreeIDList[1]
      if not WantedPosterTalentModule:IsTalentUnlock(TalentID) then
        return itemCount
      end
      local maxPoint, allPoint = WantedPosterTalentModule:GetTalentPointsFull(TalentID)
      return maxPoint - allPoint
    end
  end
  return 0
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetBPExpCanHaveMaxCount(BattlePassID)
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  if BattlePassModule then
    if not BattlePassModule:IsInBattlePassTime(BattlePassID) then
      return 0
    end
    local MaxExp = BattlePassModule:GetBattlePassMaxExp(BattlePassID)
    local CurExp = BattlePassModule:GetBattlePassHasTotalExp(BattlePassID)
    return MaxExp - CurExp
  end
  return 0
end

function s_CSM_WPSUI_WantedPosterSettlementUI:SelectReChallenge()
  self.WantedPosterGameplayModule:ReChallenge()
  local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnter and self.SettlementInfo ~= nil then
    WantedPosterEnter:RequestEnterWP(self.SettlementInfo.EntryID)
  end
end

function s_CSM_WPSUI_WantedPosterSettlementUI:OpenSecondPopup()
  self.WantedPosterGameplayModule:EndGameplay()
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetCreatureInfo(ID)
  local SCGrowthID = 0
  local CreatureInfo = {}
  local CreatureInfoA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, ID)
  if CreatureInfoA then
    CreatureInfo.Quality = CreatureInfoA.Quality
    SCGrowthID = CreatureInfoA.SilverCreatureID
  else
    _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI: GetCreatureInfo CreatureID :" .. ID)
  end
  local CreatureInfoC = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, SCGrowthID)
  if CreatureInfoC then
    CreatureInfo.IconPath_S = CreatureInfoC.IconPath
    CreatureInfo.IconPath_M = CreatureInfoC.IconPathMiddle
    CreatureInfo.IconPath_L = CreatureInfoC.ModelPath
  end
  return CreatureInfo
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetRelicInfo(ID)
  local RelicInfo = {}
  local RelicA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, ID)
  if RelicA then
    RelicInfo.Quality = RelicA.Quality + 1
  else
    _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI: GetRelicInfo ID :" .. ID)
  end
  local RelicB = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, ID)
  if RelicB then
    RelicInfo.IconPath = RelicB.IconPath
  end
  return RelicInfo
end

function s_CSM_WPSUI_WantedPosterSettlementUI:SortRelic(RelicTbl)
  local RelicConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable)
  if RelicConfig then
    table.sort(RelicTbl, function(a, b)
      local Quality_A = RelicConfig[a].Quality
      local Quality_B = RelicConfig[b].Quality
      if Quality_A == Quality_B then
        return a < b
      else
        return Quality_A > Quality_B
      end
    end)
  end
  return RelicTbl
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetQualityColorByRewardName(RewardName, Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if "Bless" == RewardName or "Relic" == RewardName then
    if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
    end
  elseif "Creature" == RewardName then
    if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Green
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
    end
  elseif "Bond" == RewardName then
    CurWantedPosterQualityColor = Quality
  end
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig then
    if "Bond" == RewardName then
      if WantedPosterQualityColorConfig.BondColor then
        LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.BondColor .. "FF")
      end
    elseif WantedPosterQualityColorConfig.Color then
      LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
    end
  end
  return LinearColor
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetCharacterInfoList()
  local CharacterInfoList = {}
  if self.SettlementInfo and self.SettlementInfo.CharacterInstIDs then
    for _, InstID in pairs(self.SettlementInfo.CharacterInstIDs) do
      local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
      if RoleInfo and InstID > 0 then
        local CharacterInfo = {
          ID = RoleInfo.character_id,
          RareType = RoleInfo.Rare_Type
        }
        table.insert(CharacterInfoList, CharacterInfo)
      else
        _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI:GetCharacterInfoList() RoleInfo is nil,InstID is", InstID)
      end
    end
  else
    _SP.Logger.LogWarn("s_CSM_WPSUI_WantedPosterSettlementUI:GetCharacterInfoList() SettlementInfo is nil")
  end
  return CharacterInfoList
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetGemInfoList()
  local GemInfoList = {}
  if self.SettlementInfo and self.SettlementInfo.Resource and self.SettlementInfo.Resource.Gems then
    local GemDataList = self.SettlementInfo.Resource.Gems
    for _, GemData in pairs(GemDataList) do
      local GemInfo = {
        ID = GemData.ID,
        Level = GemData.Level
      }
      table.insert(GemInfoList, GemInfo)
    end
  end
  return GemInfoList
end

function s_CSM_WPSUI_WantedPosterSettlementUI:InitData(SettlementInfo)
  self.SettlementInfo = SettlementInfo
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetTalentPointInfo()
  if self.SettlementInfo and self.SettlementInfo.EntryID then
    local EntryID = self.SettlementInfo.EntryID
    local EntryConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
    local WantedPosterID = EntryConfig.WantedPosterID
    local WantedPosterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WantedPosterID)
    local TreeID = WantedPosterConfig.TreeID
    local TreeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPTalentTable, TreeID)
    local ItemID = TreeConfig.ItemID
    local TalentPointInfo = {
      ItemID = ItemID,
      Count = self.SettlementInfo.TalentPoint
    }
    return TalentPointInfo
  end
  return nil
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetCurWPWeeklyPoints()
  local WPCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  if not WPCreditModule then
    return nil, nil
  end
  local CurWPWeeklyCredit = WPCreditModule:GetCurWPWeeklyCredit()
  return CurWPWeeklyCredit
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetPlayerWeeklyCredit()
  local WPCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  if not WPCreditModule then
    return nil, nil
  end
  local PlayerWeeklyCreditMax = WPCreditModule:GetPlayerWeeklyCreditMax()
  local PlayerWeeklyCredit = WPCreditModule:GetPlayerWeeklyCredit()
  return PlayerWeeklyCreditMax, PlayerWeeklyCredit
end

function s_CSM_WPSUI_WantedPosterSettlementUI:GetCreatureIconPath(Name)
  return self.SubModuleConfig.IconPathList[Name]
end

function s_CSM_WPSUI_WantedPosterSettlementUI:SortGemInfo(GemTbl)
  local GemConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  if GemConfig then
    table.sort(GemTbl, function(a, b)
      local ConfigA = GemConfig[a.ID]
      local ConfigB = GemConfig[b.ID]
      if not ConfigA or not ConfigB then
        return true
      end
      local Quality_A = ConfigA.SortID
      local Quality_B = ConfigB.SortID
      if Quality_A == Quality_B then
        return a.ID < b.ID
      else
        return Quality_A < Quality_B
      end
    end)
  end
  return GemTbl
end

return s_CSM_WPSUI_WantedPosterSettlementUI
