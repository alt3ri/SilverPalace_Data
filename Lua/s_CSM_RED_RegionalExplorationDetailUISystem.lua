local s_CSM_RED_RegionalExplorationDetailUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TrackShowType = {
  Show = 1,
  Detail = 2,
  ItemDetail = 3
}
local TrackShow_ButtonName = {
  Click_Reward = 1,
  Click_Type = 2,
  Click_Pre = 3,
  Click_Next = 4,
  Click_All = 5,
  Click_Close = 6
}
local RewardState = {
  Locked = 1,
  Finished = 2,
  Got = 3
}

function s_CSM_RED_RegionalExplorationDetailUISystem:OnConstruct(waitingList)
  self.IsGetRewardDelay = false
  self.GetRewardDelayTime = 0
  self.ShowType = TrackShowType
  self.ButtonName = TrackShow_ButtonName
  self.RewardState = RewardState
  self.missionInfo = {
    mission_id = 0,
    mission_progress = 0,
    mission_status = 0
  }
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnInitialize(waitingList)
  self.RegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionTable)
  self.SubRegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubRegionTable)
  self.SubRegionRewardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable)
  self.SubRegionRewardDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionRewardDataTable)
  self:InitRegionProgressTypeTable()
  self.RegionalExplorationDataModule = self:GetOtherSubModule("MapExplorationManger")
  if not self.RegionalExplorationDataModule then
    _SP.Logger.LogError("s_CSM_RET_RegionalExplorationTotalUISystem: MapExplorationManger is nil")
  end
  self.GetRewardHandle = self.RegionalExplorationDataModule:BindQueryRewardDelegate(self, self.OnGetReward)
  self.OnEventGetReward = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_RED_RegionalExplorationDetailUISystem:InitRegionProgressTypeTable()
  self.RegionProgressTypeRegistTable = {}
  local data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionProgressTypeRegistTable)
  for _, v in pairs(data) do
    if self.RegionProgressTypeRegistTable[v.RegistType] == nil then
      self.RegionProgressTypeRegistTable[v.RegistType] = {}
    end
    self.RegionProgressTypeRegistTable[v.RegistType] = v
  end
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnActive()
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnClear(waitingList)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnUnInitialize()
  if self.GetRewardHandle then
    self.RegionalExplorationDataModule:UnBindQueryRewardDelegate(self.GetRewardHandle)
    self.GetRewardHandle = nil
  end
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnCoreTick(DeltaTime)
  if self.IsGetRewardDelay then
    self.GetRewardDelayTime = self.GetRewardDelayTime + DeltaTime
    if self.GetRewardDelayTime > 0.5 then
      self.IsGetRewardDelay = false
      self.GetRewardDelayTime = 0
    end
  end
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetIndexBySubRegionID(SubRegionID)
  for i, v in ipairs(self.RegionTable[self.RegionID].SubRegionID) do
    if v == SubRegionID then
      return i
    end
  end
  return 1
end

function s_CSM_RED_RegionalExplorationDetailUISystem:SelectPreSubRegion()
  local newSubRegionIndex = self.SubRegionIndex - 1
  if newSubRegionIndex <= 0 then
    return false
  end
  local newSubRegionID = self.RegionTable[self.RegionID].SubRegionID[newSubRegionIndex]
  self.SubRegionIndex = newSubRegionIndex
  self.SubRegionID = newSubRegionID
  return true
end

function s_CSM_RED_RegionalExplorationDetailUISystem:SelectNextSubRegion()
  local newSubRegionIndex = self.SubRegionIndex + 1
  if newSubRegionIndex > #self.RegionTable[self.RegionID].SubRegionID then
    return false
  end
  local newSubRegionID = self.RegionTable[self.RegionID].SubRegionID[newSubRegionIndex]
  self.SubRegionIndex = newSubRegionIndex
  self.SubRegionID = newSubRegionID
  return true
end

function s_CSM_RED_RegionalExplorationDetailUISystem:CheckIsFirstSubRegion()
  return 1 == self.SubRegionIndex
end

function s_CSM_RED_RegionalExplorationDetailUISystem:CheckIsLastSubRegion()
  return self.SubRegionIndex == #self.RegionTable[self.RegionID].SubRegionID
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ShowPOIDetail(Type)
  self.curPOIType = Type
  self.ViewModel:OpenWidget("UMG_RegionalExplorationDetail_Popup")
  self:MakeFunctionalTrack(self.ShowType.ItemDetail, nil, nil)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetSubRegionDetailInfo()
  local SubRegionDetailDetailInfoTable = {}
  SubRegionDetailDetailInfoTable.RegionTransID = self.RegionTable[self.RegionID].RegionName
  SubRegionDetailDetailInfoTable.SubRegionTransID = self.SubRegionTable[self.SubRegionID].SubRegionName
  SubRegionDetailDetailInfoTable.IconPath = self.SubRegionTable[self.SubRegionID].RegionIcon
  local subRegionData = self.RegionalExplorationDataModule:GetSubRegionData(self.RegionID, self.SubRegionID)
  SubRegionDetailDetailInfoTable.ProgressPercent = 0
  SubRegionDetailDetailInfoTable.RewardList = {
    RewardState.Locked,
    RewardState.Locked,
    RewardState.Locked,
    RewardState.Locked
  }
  if subRegionData then
    SubRegionDetailDetailInfoTable.ProgressPercent = subRegionData.ProgressPercent
    local dataModule = self.RegionalExplorationDataModule
    local finishedReward = dataModule:GetReachedRewardTierCount(self.SubRegionID, subRegionData.ProgressPercent)
    for i = 1, finishedReward do
      SubRegionDetailDetailInfoTable.RewardList[i] = RewardState.Finished
    end
    local progressValue = subRegionData.ProgressValue or {}
    for k, v in ipairs(progressValue) do
      SubRegionDetailDetailInfoTable.RewardList[k] = RewardState.Got
    end
    SubRegionDetailDetailInfoTable.SequenceList = subRegionData.SubRegionPrograssData
  end
  return SubRegionDetailDetailInfoTable
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetRewardDropList(RewardDropID)
  if not RewardDropID then
    return {}
  end
  local FixedDropTable = self.SubRegionRewardDataTable[RewardDropID]
  if not FixedDropTable then
    return {}
  end
  if _SP.SPUtil.CountTableNum(FixedDropTable.RewardlD) <= 0 then
    return {}
  end
  local DropIDTab = {}
  for index, RewardID in pairs(FixedDropTable.RewardlD) do
    local num = FixedDropTable.RewardNum[index]
    DropIDTab[#DropIDTab + 1] = {RewardID, num}
  end
  return DropIDTab
end

function s_CSM_RED_RegionalExplorationDetailUISystem:PopupRewardDetail(RewardIDlist, CurClickIndex, RewardNumList)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Popup : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = RewardIDlist,
    CurClickIndex = CurClickIndex,
    ItemNumList = RewardNumList
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ClickRewardButton(RewardIndex)
  if self.IsGetRewardDelay then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: ClickRewardButton IsGetRewardDelay")
    return
  end
  self.IsGetRewardDelay = true
  self.GetRewardDelayTime = 0
  local SubRegionDetailInfo = self:GetSubRegionDetailInfo()
  local RewardStateList = SubRegionDetailInfo.RewardList
  if RewardStateList[RewardIndex] == RewardState.Finished then
    self:GetReward(RewardIndex)
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: GetReward RewardIndex = %d", RewardIndex)
  else
    self:ShowRewardDetail(RewardIndex)
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: ShowRewardDetail RewardIndex = %d", RewardIndex)
  end
  self:MakeFunctionalTrack(self.ShowType.Detail, self.ButtonName.Click_Reward, nil)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetDropInfoByRewardIndex(RewardIndex)
  local SubRegionReward = self.SubRegionRewardTable[self.SubRegionID]
  if not SubRegionReward then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: ShowRewardDetail SubRegionRewardTable SubRegionID %d is nil", self.SubRegionID)
    return
  end
  local RewardList = SubRegionReward.Reward
  local RewardID = 0
  for i = 1, #RewardList do
    if i == RewardIndex then
      RewardID = RewardList[i]
    end
  end
  if not RewardID then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: GetDropInfoByRewardIndex RewardID By RewardIndex %d is nil", RewardIndex)
    return false, {}
  end
  local RewardDropList = self:GetRewardDropList(RewardID)
  if 0 == #RewardDropList then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: GetDropInfoByRewardIndex RewardDropList By RewardDropID is nil")
    return false, RewardDropList
  end
  return true, RewardDropList
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetProcessRewardID(RewardIndex)
  local SubRegionReward = self.SubRegionRewardTable[self.SubRegionID]
  if not SubRegionReward then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: ShowRewardDetail SubRegionRewardTable SubRegionID %d is nil", self.SubRegionID)
    return 0
  end
  local RewardList = SubRegionReward.Reward
  return RewardList[RewardIndex] or 0
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ShowRewardDetail(RewardIndex)
  local bGet, RewardDropList = self:GetDropInfoByRewardIndex(RewardIndex)
  if not bGet then
    return
  end
  local RewardIDlist, RewardNumList = {}, {}
  for _, Info in pairs(RewardDropList) do
    RewardIDlist[#RewardIDlist + 1] = Info[1]
    RewardNumList[#RewardNumList + 1] = Info[2]
  end
  self:PopupRewardDetail(RewardIDlist, 1, RewardNumList)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetDropInfoByDropID(DropID)
  local RewardDropList = self:GetRewardDropList(DropID)
  if 0 == #RewardDropList then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem: GetDropInfoByDropID RewardDropList By DropID  is nil")
    return false, RewardDropList
  end
  return true, RewardDropList
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ShowDropDetail(DropID)
  local bGet, RewardDropList = self:GetDropInfoByDropID(DropID)
  if not bGet then
    return
  end
  local RewardIDlist, RewardNumList = {}, {}
  for _, Info in pairs(RewardDropList) do
    RewardIDlist[#RewardIDlist + 1] = Info[1]
    RewardNumList[#RewardNumList + 1] = Info[2]
  end
  self:PopupRewardDetail(RewardIDlist, 1, RewardNumList)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetSubRegionNum()
  return #self.RegionTable[self.RegionID].SubRegionID
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetReward(RewardIndex)
  self.RegionalExplorationDataModule:RequestReward(self.SubRegionID)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:OnGetReward(ret, SubRegionID, ProgressValue)
  if 0 ~= ret then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem:OnGetReward ret = %d", ret)
    return
  end
  if SubRegionID ~= self.SubRegionID then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem:OnGetReward SubRegionID = %d is not equal self.SubRegionID = %d", SubRegionID, self.SubRegionID)
    return
  end
  self:TrackStageDone(ProgressValue)
  self.OnEventGetReward:ExecuteIfBind(ProgressValue)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ShowRewardInfo(newGetReward)
  if newGetReward == {} then
    return
  end
  local RewardItems = {}
  for k, v in ipairs(newGetReward) do
    local bGet, RewardDropList = self:GetDropInfoByRewardIndex(v)
    if bGet then
      for _, Info in pairs(RewardDropList) do
        if not RewardItems[Info[1]] then
          RewardItems[Info[1]] = {
            id = Info[1],
            num = 0
          }
        end
        if not RewardItems[Info[1]].num then
          RewardItems[Info[1]].id = Info[1]
          RewardItems[Info[1]].num = 0
        end
        RewardItems[Info[1]].num = RewardItems[Info[1]].num + Info[2]
      end
    end
  end
  local ResortRewardItems = {}
  for k, v in pairs(RewardItems) do
    ResortRewardItems[#ResortRewardItems + 1] = v
  end
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIList()
  return self.RegionalExplorationDataModule:GetSubRegionTotalRegisterType(self.SubRegionID)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIInfo(POIType)
  local subRegionPOIInfo = {}
  subRegionPOIInfo.tableData = self.RegionProgressTypeRegistTable[POIType]
  if not subRegionPOIInfo.tableData then
    _SP.Logger.LogError("s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIInfo RegionProgressTypeRegistTable POIType = %d is nil", POIType)
  end
  local subRegionData = self.RegionalExplorationDataModule:GetSubRegionData(self.RegionID, self.SubRegionID)
  if not subRegionData then
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIInfo GetSubRegionData RegionID = %d SubRegionID = %d is nil", self.RegionID, self.SubRegionID)
    subRegionPOIInfo.ProgressPercent = 0
    subRegionPOIInfo.TotalParam = 0
    subRegionPOIInfo.NeedParam = self.RegionalExplorationDataModule:GetSubRegionTotalSecequenceNumByType(self.SubRegionID, POIType)
  else
    local subRegionPOIData = subRegionData.SubRegionProgressData[POIType]
    if not subRegionPOIData then
      _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIInfo SubRegionProgressData POIType = %d is nil", POIType)
      subRegionPOIInfo.ProgressPercent = 0
      subRegionPOIInfo.TotalParam = 0
      subRegionPOIInfo.NeedParam = self.RegionalExplorationDataModule:GetSubRegionTotalSecequenceNumByType(self.SubRegionID, POIType)
    else
      subRegionPOIInfo.ProgressPercent = math.floor(subRegionPOIData.ProgressPercent)
      subRegionPOIInfo.TotalParam = subRegionPOIData.TotalParam
      subRegionPOIInfo.NeedParam = subRegionPOIData.NeedParam
    end
  end
  return subRegionPOIInfo
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetSinglePOIDetailInfo(POIType)
  local subRegionPOIInfo = {}
  subRegionPOIInfo.tableData = self.RegionProgressTypeRegistTable[POIType]
  if not subRegionPOIInfo.tableData then
    _SP.Logger.LogError("s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIDetailInfo RegionProgressTypeRegistTable POIType = %d is nil", POIType)
  end
  local subRegionData = self.RegionalExplorationDataModule:GetSubRegionData(self.RegionID, self.SubRegionID)
  if subRegionData and subRegionData.SubRegionProgressData and subRegionData.SubRegionProgressData[POIType] then
    subRegionPOIInfo.POIData = subRegionData.SubRegionProgressData[POIType]
  else
    _SP.Logger.LogFormat("s_CSM_RED_RegionalExplorationDetailUISystem:GetPOIDetailInfo GetSubRegionData RegionID = %d SubRegionID = %d is nil", self.RegionID, self.SubRegionID)
    subRegionPOIInfo.POIData = {}
  end
  return subRegionPOIInfo
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetPOINameID()
  return self.RegionProgressTypeRegistTable[self.curPOIType].TypeName
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetSubRegionTotalSecequenceByCurType()
  return self.RegionalExplorationDataModule:GetSubRegionTotalSecequenceByType(self.SubRegionID, self.curPOIType)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetRegionProgressTable()
  local subRegionConfigTable = self.RegionalExplorationDataModule:GetSubRegionConfigTableByID(self.SubRegionID)
  if subRegionConfigTable and subRegionConfigTable.SequenceID then
    return subRegionConfigTable.SequenceID
  end
  return {}
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetRegionSequenceTable(sequenceID)
  return self.RegionalExplorationDataModule:GetSubRegionSequenceConfigTableByID(self.SubRegionID, sequenceID)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetRegionSequenceUITable(sequenceID)
  return self.RegionalExplorationDataModule:GetSubRegionRegionSequenceUIConfigTableByID(self.SubRegionID, sequenceID)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:GetSubRegionBackgroundIconName()
  return self.SubRegionTable[self.SubRegionID].RegionBgIcon
end

function s_CSM_RED_RegionalExplorationDetailUISystem:ConcatIconPath(IconName, iconType)
  if not IconName or "" == IconName then
    return false, ""
  end
  if "icon" == iconType then
    return true, table.concat({
      "/Game/UI/Common/Atlas/Icon/POITask/",
      IconName,
      ".",
      IconName
    })
  elseif "navi" == iconType then
    return true, table.concat({
      "/Game/UI/Common/Atlas/Icon/Navigation_Hud/",
      IconName,
      ".",
      IconName
    })
  elseif "bg" == iconType then
    return true, table.concat({
      "/Game/UI/Common/Atlas/Icon/Loading/",
      IconName,
      ".",
      IconName
    })
  end
  return true, table.concat({
    "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RegionalExploration/",
    IconName,
    ".",
    IconName
  })
end

local TrackActionName = "RegionProcess"

function s_CSM_RED_RegionalExplorationDetailUISystem:TrackStageDone(ProgressValue)
  if not ProgressValue or 0 == #ProgressValue then
    return
  end
  local config = _SP.TrackSystem.Config
  for _, v in ipairs(ProgressValue) do
    local index = self.RegionalExplorationDataModule:GetRewardTierIndex(self.SubRegionID, v)
    local stageid = index and self:GetProcessRewardID(index) or 0
    if stageid > 0 then
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.zone_id = tostring(self.RegionalExplorationDataModule:GetZoneIDByRegionID(self.RegionID))
      event_data.region_id = tostring(self.RegionID)
      event_data.sub_region_id = tostring(self.SubRegionID)
      event_data.stage_id = tostring(stageid)
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.RegionProcess, config.SubCategoryType.RegionProcess_Stage_Done, event_data)
    end
  end
end

function s_CSM_RED_RegionalExplorationDetailUISystem:MakeFunctionalTrack(showType, ButtonName, missionInfo)
  local config = _SP.TrackSystem.Config
  local event_data = self:MakeEventData(showType, ButtonName, missionInfo)
  local subCategoryType = config.SubCategoryType.RegionProcess_List_Exposure
  if showType == TrackShowType.ItemDetail then
    subCategoryType = config.SubCategoryType.RegionProcess_List_Detail
  elseif showType == TrackShowType.Detail then
    subCategoryType = config.SubCategoryType.RegionProcess_List
  else
    subCategoryType = config.SubCategoryType.RegionProcess_List_Exposure
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.RegionProcess, subCategoryType, event_data)
end

function s_CSM_RED_RegionalExplorationDetailUISystem:MakeEventData(showType, ButtonName, missionInfo)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = tostring(_SP.TrackSystem:GetActionID(TrackActionName) or 0)
  if missionInfo then
    self.missionInfo.mission_id = missionInfo.mission_id or 0
    self.missionInfo.mission_progress = missionInfo.mission_progress or 0
    self.missionInfo.mission_status = 0
  end
  local info = self:GetSubRegionDetailInfo()
  if showType == TrackShowType.Show then
    event_data.source = "1"
    event_data.progress = string.format("%.2f", info.ProgressPercent or 0)
    event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(TrackActionName))
  end
  event_data.sub_region_id = tostring(self.SubRegionID)
  event_data.region_id = tostring(self.RegionID)
  event_data.zone_id = tostring(self.RegionalExplorationDataModule:GetZoneIDByRegionID(self.RegionID))
  local rewardIndex = 0
  local stageList = {}
  local redPoint = 0
  for k, v in ipairs(info.RewardList) do
    if v == RewardState.Finished then
      rewardIndex = k
      local stageid = self:GetProcessRewardID(k)
      if stageid > 0 then
        stageList[#stageList + 1] = stageid
      end
    end
  end
  if rewardIndex > 0 then
    redPoint = 1
  end
  if showType == TrackShowType.Show then
    event_data.stage_id = "0"
    if rewardIndex > 0 then
      event_data.stage_id = tostring(self:GetProcessRewardID(rewardIndex))
    end
    event_data.stage_ids = "[]"
    if #stageList > 0 then
      local parts = {}
      for _, v in ipairs(stageList) do
        parts[#parts + 1] = tostring(v)
      end
      event_data.stage_ids = "[" .. table.concat(parts, ",") .. "]"
    end
  end
  if showType == TrackShowType.Detail and ButtonName then
    event_data.button_name = tostring(ButtonName)
    if ButtonName == self.ButtonName.Click_Reward then
      if #stageList > 0 then
        local parts = {}
        for _, v in ipairs(stageList) do
          parts[#parts + 1] = tostring(v)
        end
        event_data.stage_id = "[" .. table.concat(parts, ",") .. "]"
      else
        event_data.stage_id = "[]"
      end
      event_data.red_dot = tostring(redPoint)
    elseif ButtonName == self.ButtonName.Click_Type then
      if missionInfo then
        event_data.mission_id = "[" .. tostring(self.missionInfo.mission_id) .. "]"
        event_data.mission_progress = tostring(self.missionInfo.mission_progress)
      end
      event_data.red_dot = tostring(redPoint)
    end
  end
  if showType == TrackShowType.ItemDetail then
    event_data.mission_id = tostring(self.missionInfo.mission_id)
    event_data.mission_progress = tostring(self.missionInfo.mission_progress)
    event_data.status = "1"
    if self.missionInfo.mission_progress < 100 then
      event_data.status = "2"
    end
  end
  return event_data
end

return s_CSM_RED_RegionalExplorationDetailUISystem
