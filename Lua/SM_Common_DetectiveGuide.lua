local SM_Common_DetectiveGuide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContainerUI)
SM_Common_DetectiveGuide.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuide/SMC_Common_DetectiveGuide"):New()
SM_Common_DetectiveGuide.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuide/SL_Common_DetectiveGuide"):New()

function SM_Common_DetectiveGuide:OnConstruct()
end

function SM_Common_DetectiveGuide:OnInitialize(MainModuleConfig)
  self.ProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DetectiveGuide,
    WidgetName = "UMG_DetectiveGuideUI_MainPanel_V2"
  })
  self.DetectiveGuideSystem = self:GetSubModuleSystem("DetectiveGuide")
  self.DetectiveGuideDailyActivity = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  self.DailyActivitySystem = self.DetectiveGuideDailyActivity and self.DetectiveGuideDailyActivity:GetSubModuleSystem("DetectiveGuideDailyActivity")
end

function SM_Common_DetectiveGuide:OnUnInitialize()
end

function SM_Common_DetectiveGuide:OnSystemFunctionActive(Params, SystemFunctionType)
  if self.DetectiveGuideSystem then
    self.DetectiveGuideSystem:OnSystemFunctionActive(Params)
    self.ProxyHandle:OnSystemFunctionActiveFinish()
  end
end

function SM_Common_DetectiveGuide:OnSystemFunctionDeActive(Params, SystemFunctionType)
  local bJumpOut = _SP.SystemFunctionController:IsGroupJumpingOut("DetectiveGuide")
  if bJumpOut and self.DetectiveGuideSystem then
    local currentSystemFunctionType = self.DetectiveGuideSystem:GetCurShownSystemFunctionType()
    local isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
    self.DetectiveGuideDailyActivity = self:GetOtherSubModule("DetectiveGuideDailyActivity")
    if isDailyActivityTab and self.DetectiveGuideDailyActivity then
      self.DetectiveGuideDailyActivity:TrackDailyMission("button", "5", nil, {
        duration = tostring(self.DetectiveGuideDailyActivity:GetRemainingRefreshSeconds())
      })
    end
  end
  if self.DetectiveGuideSystem then
    self.DetectiveGuideSystem:OnSystemFunctionDeActive(Params)
    self.ProxyHandle:OnSystemFunctionDeActiveFinish()
  end
  self:TraceOnEnter_DetectiveGuideGameStage()
end

function SM_Common_DetectiveGuide:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  if self.DetectiveGuideSystem then
    self.DetectiveGuideSystem:OnSystemFunctionActive(Params)
  end
end

function SM_Common_DetectiveGuide:OnTabPreInitialize(tab_current, tab_before)
  if self.DetectiveGuideSystem and tab_current and tab_current.Name then
    self.DetectiveGuideSystem:OnTabPreInitialize(tonumber(tab_current.Name))
  end
end

function SM_Common_DetectiveGuide:OnTabPreActive(tab_current, tab_before)
  if self.DetectiveGuideSystem and tab_current and tab_current.Name then
    self.DetectiveGuideSystem:OnTabPreActive(tonumber(tab_current.Name))
  end
end

function SM_Common_DetectiveGuide:OnTabPostActive(tab_current, tab_before)
  local Controller_MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_DetectiveGuideUI_MainPanel_V2")
  if Controller_MainPanel then
    Controller_MainPanel:PlayAnimation("Switch")
  end
end

function SM_Common_DetectiveGuide:GetCurActiveParams()
  if self.DetectiveGuideSystem then
    return self.DetectiveGuideSystem.CurActiveParams
  end
end

function SM_Common_DetectiveGuide:IsGameStageOver()
  local NewbieModule = self:GetOtherSubModule("Newbie")
  if not NewbieModule or not NewbieModule:IsDataValid() then
    return false
  end
  local StageIDList = {}
  local RawNewbieStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieStageTable)
  if RawNewbieStageTable then
    for _, RawNewbieStageInfo in pairs(RawNewbieStageTable) do
      StageIDList[#StageIDList + 1] = RawNewbieStageInfo.ID
    end
  end
  for _, StageID in pairs(StageIDList) do
    local CurStageInfo = NewbieModule:GetNewbieStageInfoByID(StageID)
    if not CurStageInfo or not CurStageInfo.IsRewardGet then
      return false
    end
  end
  return true
end

function SM_Common_DetectiveGuide:ShouldJumpAtStart_Dungeon()
  return false
end

function SM_Common_DetectiveGuide:ShouldJumpAtStart_Abyss()
  return false
end

function SM_Common_DetectiveGuide:ShouldJumpAtStart_CharacterTutorial()
  local CharacterTutorialModule = self:GetOtherSubModule("DetectiveGuideCharacterTutorial")
  if CharacterTutorialModule then
    local System = CharacterTutorialModule:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
    if System then
      return System:ShouldJumpAtStart()
    end
  end
  return false
end

function SM_Common_DetectiveGuide:ShouldJumpAtStart_DailyActive()
  local DailyMissionsModule = self:GetOtherSubModule("DailyMissions")
  if not DailyMissionsModule then
    return false
  end
  local DailyMissionsInfo = DailyMissionsModule:GetDailyMissionsInfo()
  if DailyMissionsInfo and DailyMissionsInfo.SumActivePoint < 100 then
    return true
  end
  local DailyRewardInfoTable = DailyMissionsModule:GetDailyMissionsReward()
  for _, DailyRewardInfo in pairs(DailyRewardInfoTable) do
    if not DailyRewardInfo.IsGetReward then
      return true
    end
  end
  return false
end

function SM_Common_DetectiveGuide:TraceOnEnter_DetectiveGuideGameStage()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideGameStage")
  event_data.system_name = "2"
  event_data.red_dot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_DetectiveGuide) and "1" or "0"
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Guideline, _SP.TrackSystem.Config.SubCategoryType.Guideline, event_data)
end

return SM_Common_DetectiveGuide
