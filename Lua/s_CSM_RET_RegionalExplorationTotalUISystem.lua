local s_CSM_RET_RegionalExplorationTotalUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RET_RegionalExplorationTotalUISystem:OnConstruct(waitingList)
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnInitialize(waitingList)
  self.ZoneTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ZoneTable)
  self.RegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionTable)
  self.SubRegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubRegionTable)
  self.RegionalExplorationDataModule = self:GetOtherSubModule("MapExplorationManger")
  if not self.RegionalExplorationDataModule then
    _SP.Logger.LogError("s_CSM_RET_RegionalExplorationTotalUISystem: MapExplorationManger is nil")
  end
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnActive()
  if not self.curAreaID then
    self.curAreaID = 100001
    self.curRegionID = self.ZoneTable[self.curAreaID].RegionID[1]
  end
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnClear(waitingList)
  self.curAreaID = nil
  self.curRegionID = nil
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnUnInitialize()
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnAreaChanged(areaID)
  if self.curAreaID == areaID then
    return
  end
  self.curAreaID = areaID
  self.curRegionID = self.ZoneTable[self.curAreaID].RegionID[1]
  local RegionalExplorationTotal_Main = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_RegionalExplorationTotal_Main")
  if not RegionalExplorationTotal_Main then
    return
  end
  RegionalExplorationTotal_Main:OnAreaChanged()
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OnRegionChanged(regionID)
  if self.curRegionID == regionID then
    return
  end
  self.curRegionID = regionID
  local RegionalExplorationTotal_Main = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_RegionalExplorationTotal_Main")
  if not RegionalExplorationTotal_Main then
    return
  end
  RegionalExplorationTotal_Main:OnRegionChanged()
end

function s_CSM_RET_RegionalExplorationTotalUISystem:OpenSubRegionDetailUI(subRegionID, subRegionIndex)
  _SP.Logger.LogFormat("s_CSM_RET_RegionalExplorationTotalUISystem:OpenSubRegionDetailUI AreaID = %d, RegionID = %d, SubRegionID = %d, SubRegionIndex = %d", self.curAreaID, self.curRegionID, subRegionID, subRegionIndex)
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("RegionalExplorationDetail", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
    RegionID = self.curRegionID,
    SubRegionID = subRegionID,
    SubRegionIndex = subRegionIndex
  }, false)
end

function s_CSM_RET_RegionalExplorationTotalUISystem:GetRegionInfo(RegionID)
  local regionInfo = {}
  regionInfo.tableData = self.RegionTable[RegionID]
  if not regionInfo.tableData then
    _SP.Logger.LogError("s_CSM_RET_RegionalExplorationTotalUISystem:GetRegionData RegionTable RegionID = %d is nil", RegionID)
  end
  local regionData = self.RegionalExplorationDataModule:GetRegionData(RegionID)
  if not regionData then
    regionInfo.isLocked = true
    regionInfo.hasUngetReward = false
  else
    regionInfo.isLocked = false
    regionInfo.hasUngetReward = false
    for _, subRegionObj in pairs(regionData) do
      local subRegionID = subRegionObj and subRegionObj.SubregionID
      if subRegionID then
        local progressValue = subRegionObj.ProgressValue or {}
        local dataModule = self.RegionalExplorationDataModule
        local finishedNum = dataModule:GetReachedRewardTierCount(subRegionID, subRegionObj.ProgressPercent)
        if finishedNum > #progressValue then
          _SP.Logger.Log(string.format("\229\140\186\229\159\159 %d \228\184\173\231\154\132\229\173\144\229\140\186\229\159\159 %d \230\156\137\230\156\170\233\162\134\229\143\150\229\165\150\229\138\177", RegionID, subRegionID))
          regionInfo.hasUngetReward = true
          break
        end
      end
    end
  end
  return regionInfo
end

function s_CSM_RET_RegionalExplorationTotalUISystem:GetSubRegionInfo(SubRegionID)
  local subRegionInfo = {}
  subRegionInfo.tableData = self.SubRegionTable[SubRegionID]
  if not subRegionInfo.tableData then
    _SP.Logger.LogError("s_CSM_RET_RegionalExplorationTotalUISystem:GetSubRegionData SubRegionTable SubRegionID = %d is nil", SubRegionID)
  end
  local subRegionData = self.RegionalExplorationDataModule:GetSubRegionData(self.curRegionID, SubRegionID)
  if not subRegionData then
    subRegionInfo.isLocked = true
    subRegionInfo.hasUngetReward = false
    subRegionInfo.ProgressPercent = 0
  else
    subRegionInfo.isLocked = false
    local progressValue = subRegionData.ProgressValue or {}
    local dataModule = self.RegionalExplorationDataModule
    local finishedNum = dataModule:GetReachedRewardTierCount(SubRegionID, subRegionData.ProgressPercent)
    subRegionInfo.hasUngetReward = finishedNum > #progressValue
    subRegionInfo.ProgressPercent = subRegionData.ProgressPercent
  end
  return subRegionInfo
end

function s_CSM_RET_RegionalExplorationTotalUISystem:RegionHasClaimedReward(RegionID)
  return self.RegionalExplorationDataModule:RegionHasClaimedReward(RegionID)
end

function s_CSM_RET_RegionalExplorationTotalUISystem:GetCurAreaInfo()
  return self.ZoneTable[self.curAreaID]
end

function s_CSM_RET_RegionalExplorationTotalUISystem:ConcatIconPath(IconName, iconType)
  if not IconName or "" == IconName then
    return false, ""
  end
  if "right" == iconType then
    return true, table.concat({
      "/Game/UI/Common/Atlas/Icon/RegionalExploration/MapPreview/",
      IconName,
      ".",
      IconName
    })
  elseif "left" == iconType then
    return true, table.concat({
      "/Game/UI/Common/Atlas/Icon/RegionalExploration/Tab/",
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

return s_CSM_RET_RegionalExplorationTotalUISystem
