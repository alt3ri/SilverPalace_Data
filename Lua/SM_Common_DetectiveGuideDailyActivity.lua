local SM_Common_DetectiveGuideDailyActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideDailyActivity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideDailyActivity/SMC_Common_DetectiveGuideDailyActivity"):New()
SM_Common_DetectiveGuideDailyActivity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideDailyActivity/SL_Common_DetectiveGuideDailyActivity"):New()
local redDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DailyActivity_DetectiveGuide_Tab

function SM_Common_DetectiveGuideDailyActivity:OnInitialize(MainModuleConfig)
  self:SetTabWidgetName("UMG_DetectiveGuide_DailyActive_Main")
  self.DailyMissions = self:GetOtherSubModule("DailyMissions")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.DetectiveGuide = self:GetOtherSubModule("DetectiveGuide")
  self.DetectiveGuideSystem = self.DetectiveGuide and self.DetectiveGuide:GetSubModuleSystem("DetectiveGuide")
  self.DailyMissionsSystem = self.DailyMissions and self.DailyMissions:GetSubModuleSystem("DailyMissions")
  self.DailyActivitySystem = self:GetSubModuleSystem("DetectiveGuideDailyActivity")
end

function SM_Common_DetectiveGuideDailyActivity:OnUnInitialize()
end

function SM_Common_DetectiveGuideDailyActivity:OnTabActive(tab_current, tab_before)
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  if tab_before then
    self:TrackDailyMission("Exposure", nil, nil, {source = "2"})
  end
  self:OnTabActiveFinish()
end

function SM_Common_DetectiveGuideDailyActivity:GetRemainingRefreshSeconds()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return 0
  end
  local refreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
  local now = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local remain = refreshTime - now
  return math.max(remain, 0)
end

function SM_Common_DetectiveGuideDailyActivity:GetReceivedDailyRewardInfoList()
  local claimedIds = {}
  local rewardList = self.DailyActivitySystem:GetDailyRewardInfoList()
  for _, reward in ipairs(rewardList) do
    if reward.IsGetReward then
      table.insert(claimedIds, reward.ID)
    end
  end
  return claimedIds
end

function SM_Common_DetectiveGuideDailyActivity:TrackDailyMission(trackType, buttonName, status, extraData)
  local DailyMissionActionID = _SP.TrackSystem:UpdateActionID("Daily_Mission")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = DailyMissionActionID
  local category, subCategory
  if not self.DailyActivitySystem then
    self.DailyActivitySystem = self:GetSubModuleSystem("DetectiveGuideDailyActivity")
  end
  if not self.DailyMissions then
    self.DailyMissions = self:GetOtherSubModule("DailyMissions")
  end
  if not self.DailyMissionsSystem then
    self.DailyMissionsSystem = self.DailyMissions and self.DailyMissions:GetSubModuleSystem("DailyMissions")
  end
  if not self.RedDotUIModule then
    self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  end
  if "Guideline" == trackType then
    category = "Guideline"
    subCategory = "Guideline"
    local bHaveRed
    if self.RedDotUIModule then
      bHaveRed = self.RedDotUIModule:IsRedDotActive(redDotType)
    end
    event_data.red_point = bHaveRed and "1" or "0"
    event_data.system_name = "1"
  elseif "Exposure" == trackType then
    category = "Mission_Daily"
    subCategory = "Mission_Daily_Exposure"
    event_data.activity_num = self.DailyMissionsSystem and self.DailyMissionsSystem:GetAllActivePoint()
    event_data.duration = tostring(self:GetRemainingRefreshSeconds())
    local reward_tier_ids = self.DailyActivitySystem and self.DailyActivitySystem:GetClaimedRewardIdList()
    event_data.reward_tier_ids = reward_tier_ids and table.concat(reward_tier_ids, "_") or ""
    event_data.reward_tier_id = self.DailyActivitySystem and self.DailyActivitySystem:GetMaxUnlockedRewardId() or ""
    local bHaveRed
    if self.RedDotUIModule then
      bHaveRed = self.RedDotUIModule:IsRedDotActive(redDotType)
    end
    event_data.red_point = bHaveRed and "1" or "0"
  elseif "button" == trackType then
    category = "Mission_Daily"
    subCategory = "Mission_Daily_Click"
    event_data.button_name = buttonName
    event_data.duration = tostring(self:GetRemainingRefreshSeconds())
    if status then
      event_data.status = status
    end
  else
    _SP.Logger.LogError("SM_Common_DetectiveGuideDailyActivity:TrackDailyMission trackType type is error! trackType:%s", trackType)
    return
  end
  if extraData then
    for k, v in pairs(extraData) do
      event_data[k] = v
    end
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType[category], config.SubCategoryType[subCategory], event_data)
end

function SM_Common_DetectiveGuideDailyActivity:OnTabDeActive(tab_current, tab_next)
  if tab_next and tab_current and tab_current.SubModuleName == self.SubModuleName then
    self:TrackDailyMission("button", "6")
  end
  local GlobalFloatingPrompt = self:GetOtherSubModule("GlobalFloatingPrompt")
  local FloatingWindowSystem = GlobalFloatingPrompt and GlobalFloatingPrompt:GetSubModuleSystem("FloatingWindowSystem")
  local FloatingWindowViewModel = FloatingWindowSystem and FloatingWindowSystem.ViewModel
  local MenuAnchor = FloatingWindowViewModel and FloatingWindowViewModel:GetWidgetLuaObject("UMG_GFP_SuspensionPrompt")
  local ItemController = MenuAnchor and MenuAnchor.MenuAnchorController and MenuAnchor:GetNowItemController()
  if ItemController and ItemController.ParentSubModule == self and ItemController.WidgetName == "UMG_DetectiveGuide_DailyActive_Reward_Popup" then
    MenuAnchor:HideItem()
    MenuAnchor:ForceFinishHide(false)
  end
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

return SM_Common_DetectiveGuideDailyActivity
