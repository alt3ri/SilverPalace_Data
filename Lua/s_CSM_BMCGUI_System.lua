local s_CSM_BMCGUI_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ERewardType = {Free = 1, Charge = 2}
local AwardKeyList = {
  "FreeAwardList",
  "ChargeAwardList"
}
local AwardCountKeyList = {
  "FreeAwardCount",
  "ChargeAwardCount"
}

function s_CSM_BMCGUI_System:OnConstruct(waitingList)
  self.GradeParams = {}
end

function s_CSM_BMCGUI_System:OnInitialize(waitingList)
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.AllGradeRewardInfoList = {}
  self.AllGradeRewardIDList = {}
  self.SystemFunctionHandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BigMonthCardGradeUI
  })
  self.GradeSwitcherHandle = nil
end

function s_CSM_BMCGUI_System:OnInitializeNetworkData(waitingList)
end

function s_CSM_BMCGUI_System:OnActive()
end

function s_CSM_BMCGUI_System:OnClear(waitingList)
end

function s_CSM_BMCGUI_System:OnUnInitialize()
  self.SystemFunctionHandleProxy = nil
end

function s_CSM_BMCGUI_System:TryExitSystem()
  if self.SystemFunctionHandleProxy then
    local deActiveReason = ""
    local deActiveParams
    if self.SystemFunctionHandleProxy.SwitchHandle ~= nil and nil ~= self.SystemFunctionHandleProxy.SwitchHandle.Context then
      deActiveReason = self.SystemFunctionHandleProxy.SwitchHandle.Context.DeActiveReason
      deActiveParams = self.SystemFunctionHandleProxy.SwitchHandle.Context.DeActiveParams
    end
    self.SystemFunctionHandleProxy:TryExitSystem(deActiveReason, deActiveParams)
    self.SystemFunctionHandleProxy = nil
  end
end

function s_CSM_BMCGUI_System:OnSystemFunctionActive(Params, SystemFunctionType)
  local gradeParams = Params.ActiveParams.BigMonthCardGradeUI
  if gradeParams then
    self.GradeParams = gradeParams
  end
  self:GenAllGradeRewardInfoList()
  self.ParentSubModule:OpenWidget("UMG_BigMonthCardGrade_ObtainItemsUI")
  self.GradeSwitcherHandle = Params.SwitcherHandle
end

function s_CSM_BMCGUI_System:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ParentSubModule:CloseWidget("UMG_BigMonthCardGrade_ObtainItemsUI")
  local SwitcherHandle = Params and Params.SwitcherHandle or nil
  if not SwitcherHandle or SwitcherHandle ~= self.GradeSwitcherHandle then
    return
  end
  self.GradeSwitcherHandle = nil
  if nil ~= self.BigMonthCardModule then
    self.BigMonthCardModule:NotifyBigMonthCardGradeFinished(SwitcherHandle)
  end
end

function s_CSM_BMCGUI_System:ResetGradeInfo()
  self.AllGradeRewardInfoList = {}
  self.AllGradeRewardIDList = {}
end

function s_CSM_BMCGUI_System:GenAllGradeRewardInfoList()
  if not self.BigMonthCardModule then
    return nil, nil
  end
  local CirclePeriod, RewardItemSortIDList = 1, {}
  CirclePeriod = self.BigMonthCardModule:GetBigMonthCardCirclePeriod() or CirclePeriod
  local RewardItemSortKey = string.format("RewardItemSort%s", CirclePeriod)
  local RewardItemSortStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, RewardItemSortKey)
  if "string" == type(RewardItemSortStr) then
    local RewardItemSortStrs = _SP.SPUtil.split(RewardItemSortStr, "#") or {}
    for _, Value in ipairs(RewardItemSortStrs) do
      local ItemID = tonumber(Value)
      if ItemID then
        RewardItemSortIDList[#RewardItemSortIDList + 1] = ItemID
      end
    end
  end
  local RewardItemSortIndexMap = {}
  for Index, ItemID in ipairs(RewardItemSortIDList) do
    RewardItemSortIndexMap[ItemID] = Index
  end
  local AllGradeRewards = {}
  local BigMonthCardLevelData = self.BigMonthCardModule:GetBigMonthCardLevelData() or {}
  for _, LevelData in pairs(BigMonthCardLevelData) do
    for _, RewardType in pairs(ERewardType) do
      local AwardKey = AwardKeyList[RewardType] or ""
      local AwardList = LevelData[AwardKey] or {}
      local AwardCountKey = AwardCountKeyList[RewardType] or ""
      local AwardCountList = LevelData[AwardCountKey] or {}
      for i, AwardID in pairs(AwardList) do
        local ItemInfo = self.ItemTableReader:GetItemInfoById(AwardID) or {}
        if not AllGradeRewards[AwardID] then
          AllGradeRewards[AwardID] = {
            item_id = AwardID,
            item_rare = ItemInfo.Rare
          }
          AllGradeRewards[AwardID].count = (AllGradeRewards[AwardID].count or 0) + (AwardCountList[i] or 0)
        end
      end
    end
  end
  local AllGradeRewardInfoList = {}
  for _, RewardInfo in pairs(AllGradeRewards) do
    table.insert(AllGradeRewardInfoList, RewardInfo)
  end
  table.sort(AllGradeRewardInfoList, function(a, b)
    local aIndex, bIndex = RewardItemSortIndexMap[a.item_id], RewardItemSortIndexMap[b.item_id]
    if aIndex and bIndex then
      return aIndex < bIndex
    end
    if aIndex or bIndex then
      return nil ~= aIndex
    end
    if a.item_rare ~= b.item_rare then
      return (a.item_rare or 0) > (b.item_rare or 0)
    end
    return (a.item_id or 0) > (b.item_id or 0)
  end)
  local AllGradeRewardIDList = {}
  for _, RewardInfo in ipairs(AllGradeRewardInfoList) do
    table.insert(AllGradeRewardIDList, RewardInfo.item_id)
  end
  self.AllGradeRewardInfoList = AllGradeRewardInfoList
  self.AllGradeRewardIDList = AllGradeRewardIDList
end

function s_CSM_BMCGUI_System:GetAllGradeRewardInfoList()
  return self.AllGradeRewardInfoList, self.AllGradeRewardIDList
end

function s_CSM_BMCGUI_System:GetGradeParams()
  return self.GradeParams
end

return s_CSM_BMCGUI_System
