local s_CSM_AchievementUI_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AchievementUI_List:OnConstruct(waitingList)
  self.CurItemIndexNLv1 = 1
  self.CurItemIndexNLv2 = 1
  self.CurPrimaryTabIndex = 1
  self.CurItemIdSortLv2 = {}
  self.CurItemIdSortLv3 = {}
  self.C_AchievementGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AchievementGroupTable)
  self.P_AchievementGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementGroupTable)
  self.C_AchievementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AchievementTable)
  self.P_AchievementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementTable)
end

function s_CSM_AchievementUI_List:OnInitialize(waitingList)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.AchievementListUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SysControlHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SysControlHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Data_Module = self:GetOtherSubModule("Achievement")
  self.SysAchievementMainUI = self.ParentSubModule:GetSubModuleSystem("AchievementMainUISys")
end

function s_CSM_AchievementUI_List:OnActive()
end

function s_CSM_AchievementUI_List:OnClear(waitingList)
end

function s_CSM_AchievementUI_List:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionLoad()
    self.SysControlHandle:UnRegisterOnSystemFunctionUnLoad()
    self.SysControlHandle = nil
  end
end

function s_CSM_AchievementUI_List:OnSystemFuncActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.OpenAchievementListUI and _SP.SPUtil.CountTableNum(Params.ActiveParams.OpenAchievementListUI) > 0 then
    self.CurItemIndexNLv1 = Params.ActiveParams.OpenAchievementListUI.ItemIndexN
  else
    self:TryExitSystem()
    return
  end
  self:InitData()
  self.ParentSubModule:OpenWidget("UMG_Achievement_List")
end

function s_CSM_AchievementUI_List:GetCurItemIdSortLv2()
  return self.CurItemIdSortLv2
end

function s_CSM_AchievementUI_List:GetAllIdSortLv2()
  self.AllIdSortLv2 = {}
  local LevelOneIDs = self.SysAchievementMainUI:GetLevelOneIdSort()
  for _, ItemIdLv1 in pairs(LevelOneIDs) do
    local LevelOneInfo = self.Data_Module:GetCategoryInfo(ItemIdLv1)
    if LevelOneInfo then
      local IDSortList = LevelOneInfo.AchievementGroupList
      if IDSortList then
        table.move(IDSortList, 1, #IDSortList, #self.AllIdSortLv2 + 1, self.AllIdSortLv2)
      end
    end
  end
  return self.AllIdSortLv2
end

function s_CSM_AchievementUI_List:OnSystemFuncDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_Achievement_List")
end

function s_CSM_AchievementUI_List:OnSystemFunctionLoad(Params, WaitingList)
end

function s_CSM_AchievementUI_List:OnSystemFunctionUnLoad(Params)
end

function s_CSM_AchievementUI_List:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_AchievementUI_List:InitData()
end

function s_CSM_AchievementUI_List:GetListNameLv1()
  return self.SysAchievementMainUI:GetTitleItemNameByIndexN(self.CurItemIndexNLv1)
end

function s_CSM_AchievementUI_List:GetListIconPathLv1(IndexN)
  return self.SysAchievementMainUI:GetTitleItemIconPathByIndexN(IndexN)
end

function s_CSM_AchievementUI_List:GetListCountLv1()
  local LevelOneTab = self.SysAchievementMainUI:GetLevelOneIdSort()
  return #LevelOneTab
end

function s_CSM_AchievementUI_List:GetListCountLv2()
  self.CurItemIndexNLv2 = 0
  self.CurItemIdSortLv2 = {}
  local ItemCount = 0
  local LevelOneTab = self.SysAchievementMainUI:GetLevelOneIdSort()
  local ItemIdLv1 = LevelOneTab[self.CurItemIndexNLv1]
  local LevelOneInfo = self.Data_Module:GetCategoryInfo(ItemIdLv1)
  if LevelOneInfo then
    ItemCount = #LevelOneInfo.AchievementGroupList
    if ItemCount > 0 then
      for i = 1, ItemCount do
        self.CurItemIdSortLv2[i] = LevelOneInfo.AchievementGroupList[i]
      end
      table.sort(self.CurItemIdSortLv2, function(a, b)
        return self.C_AchievementGroupTable[a].Sort < self.C_AchievementGroupTable[b].Sort
      end)
      self.CurItemIndexNLv2 = 1
    end
  end
  return ItemCount
end

function s_CSM_AchievementUI_List:GetListCountLv3()
  self.CurItemIdSortLv3 = {}
  local GroupItemId = self.CurItemIdSortLv2[self.CurItemIndexNLv2]
  local LevelTwoInfo = self.Data_Module:GetGroupInfo(GroupItemId)
  if not LevelTwoInfo then
    return 0
  end
  local ItemCount = #LevelTwoInfo.AchievementList
  if ItemCount > 0 then
    local TabIndex = 0
    for i = 1, ItemCount do
      local P_AchievementTableId = LevelTwoInfo.AchievementList[i]
      local P_AchievementTableInfo = self.P_AchievementTable[P_AchievementTableId]
      local LevelThreeInfo = self.Data_Module:GetAchievementInfo(P_AchievementTableId)
      if P_AchievementTableInfo and (P_AchievementTableInfo.Visibility ~= _SP.DataManager.DataEnumTypeConfig.AchievementVis.Hidden or LevelThreeInfo.Total <= LevelThreeInfo.Progress) then
        TabIndex = TabIndex + 1
        self.CurItemIdSortLv3[TabIndex] = P_AchievementTableId
      end
    end
    ItemCount = TabIndex
    table.sort(self.CurItemIdSortLv3, function(a, b)
      local AInfo = self.Data_Module:GetAchievementInfo(a)
      local BInfo = self.Data_Module:GetAchievementInfo(b)
      if AInfo and BInfo and self.C_AchievementTable[a] and self.C_AchievementTable[b] then
        if AInfo.bRewardGet ~= BInfo.bRewardGet then
          return BInfo.bRewardGet
        end
        local A_IsFinished = AInfo.Total <= AInfo.Progress
        local B_IsFinished = BInfo.Total <= BInfo.Progress
        if A_IsFinished ~= B_IsFinished then
          return A_IsFinished
        end
        return self.C_AchievementTable[a].Sort < self.C_AchievementTable[b].Sort
      else
        return true
      end
    end)
  end
  return ItemCount
end

function s_CSM_AchievementUI_List:GetLv3InfoByIndex2(GroupItemId)
  local CurtLv3Info = {}
  if not GroupItemId or "" == GroupItemId then
    return CurtLv3Info
  end
  local LevelTwoInfo = self.Data_Module:GetGroupInfo(GroupItemId)
  if not LevelTwoInfo then
    return 0
  end
  local ItemCount = #LevelTwoInfo.AchievementList
  if ItemCount > 0 then
    local TabIndex = 0
    for i = 1, ItemCount do
      local P_AchievementTableId = LevelTwoInfo.AchievementList[i]
      local P_AchievementTableInfo = self.P_AchievementTable[P_AchievementTableId]
      local LevelThreeInfo = self.Data_Module:GetAchievementInfo(P_AchievementTableId)
      if P_AchievementTableInfo and (P_AchievementTableInfo.Visibility ~= _SP.DataManager.DataEnumTypeConfig.AchievementVis.Hidden or LevelThreeInfo.Total <= LevelThreeInfo.Progress) then
        TabIndex = TabIndex + 1
        CurtLv3Info[TabIndex] = P_AchievementTableId
      end
    end
    ItemCount = TabIndex
    table.sort(CurtLv3Info, function(a, b)
      local AInfo = self.Data_Module:GetAchievementInfo(a)
      local BInfo = self.Data_Module:GetAchievementInfo(b)
      if AInfo and BInfo and self.C_AchievementTable[a] and self.C_AchievementTable[b] then
        if AInfo.bRewardGet ~= BInfo.bRewardGet then
          return BInfo.bRewardGet
        end
        local A_IsFinished = AInfo.Total <= AInfo.Progress
        local B_IsFinished = BInfo.Total <= BInfo.Progress
        if A_IsFinished ~= B_IsFinished then
          return A_IsFinished
        end
        return self.C_AchievementTable[a].Sort < self.C_AchievementTable[b].Sort
      else
        return true
      end
    end)
  end
  return CurtLv3Info
end

function s_CSM_AchievementUI_List:GetItemInfoByIndexNLv2(IndexN, LosseMatch, IsTopLevelMenuOnly)
  local ItemInfo = {}
  local ItemId
  if IsTopLevelMenuOnly then
    ItemId = self.AllIdSortLv2[IndexN]
  else
    ItemId = self.CurItemIdSortLv2[IndexN]
  end
  local LevelTwoInfo = self.Data_Module:GetGroupInfo(ItemId)
  if LevelTwoInfo then
    local C_Info = self.C_AchievementGroupTable[ItemId]
    local P_Info = self.P_AchievementGroupTable[ItemId]
    if C_Info then
      ItemInfo.NameId = C_Info.Name
      ItemInfo.IconPath = C_Info.Icon
    end
    if P_Info then
      ItemInfo.hasReward = P_Info.Reward ~= nil
    end
    local PercentInt = 0
    if LevelTwoInfo.Total > 0 then
      PercentInt = math.floor(LevelTwoInfo.Progress * 100 / LevelTwoInfo.Total)
      if PercentInt > 100 then
        PercentInt = 100
      end
    end
    ItemInfo.PercentStr = tostring(PercentInt) .. "%"
    if LosseMatch or self.CurItemIndexNLv2 == IndexN then
      if C_Info then
        ItemInfo.DescId = C_Info.Content
      end
      if P_Info and P_Info.Reward then
        ItemInfo.RewardStr = P_Info.Reward[1]
      end
      ItemInfo.PercentNum = PercentInt / 100
      if LevelTwoInfo.FinishTime and LevelTwoInfo.FinishTime > 0 then
        ItemInfo.FinishTime = self:GetFinishTimeStrByInt(LevelTwoInfo.FinishTime)
      end
      ItemInfo.bRewardGet = LevelTwoInfo.bRewardGet or false
    end
  end
  return ItemInfo
end

function s_CSM_AchievementUI_List:GetItemChangedInfoByIdsLv2(ItemIdTab)
  local TempTab = {}
  local ChangedInfo = {}
  for IndexN, Id in pairs(self.CurItemIdSortLv2) do
    TempTab[Id] = IndexN
  end
  for Index, Id in pairs(ItemIdTab) do
    ChangedInfo[Index] = {
      IndexN = TempTab[Id]
    }
    local LevelTwoInfo = self.Data_Module:GetGroupInfo(Id)
    if LevelTwoInfo then
      local PercentInt = 0
      if LevelTwoInfo.Total > 0 then
        PercentInt = math.floor(LevelTwoInfo.Progress * 100 / LevelTwoInfo.Total)
        if PercentInt > 100 then
          PercentInt = 100
        end
      end
      ChangedInfo[Index].PercentStr = tostring(PercentInt) .. "%"
      if self.CurItemIndexNLv2 == TempTab[Id] then
        ChangedInfo[Index].PercentNum = PercentInt / 100
        ChangedInfo[Index].bRewardGet = LevelTwoInfo.bRewardGet or false
        if LevelTwoInfo.FinishTime and LevelTwoInfo.FinishTime > 0 then
          ChangedInfo[Index].FinishTime = self:GetFinishTimeStrByInt(LevelTwoInfo.FinishTime)
        end
        if self.P_AchievementGroupTable then
          local P_Info = self.P_AchievementGroupTable[Id]
          ChangedInfo[Index].hasReward = P_Info.Reward ~= nil
        end
      end
    end
  end
  return ChangedInfo
end

function s_CSM_AchievementUI_List:GetItemChangedInfoByIdsLv3(ItemIdTab)
  local TempTab = {}
  local ChangedInfo = {}
  for IndexN, Id in pairs(self.CurItemIdSortLv3) do
    TempTab[Id] = IndexN
  end
  for Index, Id in pairs(ItemIdTab) do
    ChangedInfo[Index] = {
      IndexN = TempTab[Id]
    }
    local LevelThreeInfo = self.Data_Module:GetAchievementInfo(Id)
    if LevelThreeInfo then
      if LevelThreeInfo.Progress < LevelThreeInfo.Total then
        local ProgressTab = {
          "",
          "/",
          ""
        }
        ProgressTab[1] = tostring(LevelThreeInfo.Progress)
        ProgressTab[3] = tostring(LevelThreeInfo.Total)
        ChangedInfo[Index].ProgressText = table.concat(ProgressTab)
      elseif LevelThreeInfo.FinishTime and LevelThreeInfo.FinishTime > 0 then
        ChangedInfo[Index].FinishTime = self:GetFinishTimeStrByInt(LevelThreeInfo.FinishTime)
      end
      ChangedInfo[Index].bRewardGet = LevelThreeInfo.bRewardGet
    end
  end
  return ChangedInfo
end

function s_CSM_AchievementUI_List:GetItemInfoByIndexNLv3(IndexN)
  local ItemId = self.CurItemIdSortLv3[IndexN]
  return self:GetItemInfoByAchieveID(ItemId)
end

function s_CSM_AchievementUI_List:GetItemInfoByAchieveID(AchieveID)
  local ItemInfo = {}
  local LevelThreeInfo = self.Data_Module:GetAchievementInfo(AchieveID)
  if LevelThreeInfo then
    local C_Info = self.C_AchievementTable[AchieveID]
    local P_Info = self.P_AchievementTable[AchieveID]
    if C_Info then
      ItemInfo.NameId = C_Info.Name
      ItemInfo.DescId = C_Info.Content
    end
    if P_Info and P_Info.Reward then
      ItemInfo.RewardStr = P_Info.Reward[1]
      local CheckKey = "LowRareAchievementIcon"
      if P_Info.Rare == _SP.DataManager.DataEnumTypeConfig.AchievementRare.High then
        CheckKey = "HighRareAchievementIcon"
      elseif P_Info.Rare == _SP.DataManager.DataEnumTypeConfig.AchievementRare.Middle then
        CheckKey = "MiddleRareAchievementIcon"
      end
      ItemInfo.IconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AchievementConfigTable, CheckKey) or ""
    end
    if LevelThreeInfo.FinishTime and LevelThreeInfo.FinishTime > 0 then
      ItemInfo.FinishTime = self:GetFinishTimeStrByInt(LevelThreeInfo.FinishTime)
    else
      local ProgressTab = {
        "",
        "/",
        ""
      }
      if P_Info.SubType == _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_CharacterFollowMinute then
        ProgressTab[1] = tostring(LevelThreeInfo.Progress // 60)
      else
        ProgressTab[1] = tostring(LevelThreeInfo.Progress)
      end
      ProgressTab[3] = tostring(LevelThreeInfo.Total)
      ItemInfo.ProgressText = table.concat(ProgressTab)
    end
    ItemInfo.DescNum = LevelThreeInfo.Total
    ItemInfo.bRewardGet = LevelThreeInfo.bRewardGet
    ItemInfo.AchieveID = AchieveID
  end
  return ItemInfo
end

function s_CSM_AchievementUI_List:GetItemIndexNLv1()
  return self.CurItemIndexNLv1
end

function s_CSM_AchievementUI_List:GetItemIndexNLv2()
  return self.CurItemIndexNLv2
end

function s_CSM_AchievementUI_List:GetItemIdByIndexNLv3(IndexN)
  return self.CurItemIdSortLv3[IndexN]
end

function s_CSM_AchievementUI_List:GetLevelOneIdByIndexN(IndexN)
  local LevelOneTab = self.SysAchievementMainUI:GetLevelOneIdSort()
  return LevelOneTab[IndexN]
end

function s_CSM_AchievementUI_List:GetLevelTwoIdByIndexN(IndexN)
  return self.CurItemIdSortLv2[IndexN]
end

function s_CSM_AchievementUI_List:GetLevelThreeIdByIndexN(IndexN)
  return self.CurItemIdSortLv3[IndexN]
end

function s_CSM_AchievementUI_List:SetItemIndexNLv1(IndexN)
  self.CurItemIndexNLv1 = IndexN
end

function s_CSM_AchievementUI_List:SetItemIndexNLv2(IndexN)
  self.CurItemIndexNLv2 = IndexN
end

function s_CSM_AchievementUI_List:SetPrimaryTabIndex(IndexN)
  self.CurPrimaryTabIndex = IndexN
end

function s_CSM_AchievementUI_List:GetPrimaryTabIndex()
  if not self.CurPrimaryTabIndex then
    self.CurPrimaryTabIndex = 1
  end
  return self.CurPrimaryTabIndex
end

function s_CSM_AchievementUI_List:ReqClaimAchievementLv2()
  local ItemId = self.CurItemIdSortLv2[self.CurItemIndexNLv2]
  if ItemId then
    local GroupList = {ItemId}
    self.Data_Module:ReqClaimAchievement(GroupList, nil)
  end
end

function s_CSM_AchievementUI_List:ReqClaimAchievementByIndexNLv3(AchievementId)
  if AchievementId then
    local TaskList = {AchievementId}
    self.Data_Module:ReqClaimAchievement(nil, TaskList)
  end
end

function s_CSM_AchievementUI_List:GetFinishTimeStrByInt(FinishTime)
  if FinishTime > 2147483647 then
    return ""
  end
  local dateTime = os.date("*t", FinishTime)
  return string.format("%d/%02d/%02d", dateTime.year, dateTime.month, dateTime.day)
end

function s_CSM_AchievementUI_List:TrackOnAchievementDetailClick(ButtonName, CategoryID, GroupID, AchievementID)
  _SP.Logger.LogFormat("s_CSM_AchievementUI_List:TrackOnAchievementDetailClick: ButtonName: %s, CategoryID: %s, GroupID: %s, AchievementID: %s", ButtonName, CategoryID, GroupID, AchievementID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Achievement_Detail")
  event_data.button_name = ButtonName
  if "1" == ButtonName or "2" == ButtonName or "3" == ButtonName or "6" == ButtonName then
    event_data.primary_achievement_id = tostring(CategoryID or "0")
    local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
    local bHasRedDot = false
    if RedDotUIModule then
      if "1" == ButtonName then
        if CategoryID then
          bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_1, CategoryID)
        end
      elseif "2" == ButtonName then
        if GroupID then
          bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_2, GroupID)
        end
      elseif "3" == ButtonName then
        if AchievementID then
          bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem, AchievementID)
        end
      elseif "6" == ButtonName and GroupID then
        bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_2_RewardItem, GroupID)
      end
    end
    event_data.red_dot = bHasRedDot and "1" or "0"
  end
  if "2" == ButtonName or "3" == ButtonName or "6" == ButtonName then
    event_data.achievement_group_id = tostring(GroupID or "0")
  end
  if "3" == ButtonName then
    event_data.achievement_id = tostring(AchievementID or "0")
  end
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Achievement, _SP.TrackSystem.Config.SubCategoryType.Achievement_Detail, event_data)
end

return s_CSM_AchievementUI_List
