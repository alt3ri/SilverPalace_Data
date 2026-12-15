local SM_Common_DetectiveGuideGameStage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideGameStage.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideGameStage/SMC_Common_DetectiveGuideGameStage"):New()
SM_Common_DetectiveGuideGameStage.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideGameStage/SL_Common_DetectiveGuideGameStage"):New()

function SM_Common_DetectiveGuideGameStage:OnConstruct()
  self:SetTabWidgetName("UMG_DetectiveGuide_GameStage")
end

function SM_Common_DetectiveGuideGameStage:OnInitialize(MainModuleConfig)
end

function SM_Common_DetectiveGuideGameStage:OnUnInitialize()
end

function SM_Common_DetectiveGuideGameStage:OnTabActive(tab_current, tab_before)
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  self:OnTabActiveFinish()
  local GuideModule = self:GetOtherSubModule("DetectiveGuide")
  if GuideModule then
    local DetectiveGuideSystem = GuideModule:GetSubModuleSystem("DetectiveGuide")
    if DetectiveGuideSystem.CurActiveParams and DetectiveGuideSystem.CurActiveParams.SystemJump then
      self:TrackOnStageExposure("3")
    elseif DetectiveGuideSystem.CurActiveParams and DetectiveGuideSystem.CurActiveParams.bIsDailyActivityAutoJump then
      self:TrackOnStageExposure("1")
    else
      self:TrackOnStageExposure("2")
    end
  end
end

function SM_Common_DetectiveGuideGameStage:OnTabDeActive(tab_current, tab_next)
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

function SM_Common_DetectiveGuideGameStage:TrackOnStageExposure(source)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local red_dot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_DetectiveGuide)
  local SysGuideGameStage = self:GetSubModuleSystem("DetectiveGuideGameStage")
  local Stage_Max, Stage_Cur, _, CurEventCount_Completed, CurStageRewardState = SysGuideGameStage:GetStageInfo()
  local StageId = SysGuideGameStage:GetCurStageId() or 0
  local process_event_ids = {}
  local done_process_event_ids = {}
  local ItemCount = SysGuideGameStage:GetItemListSortedCount()
  for i = 1, ItemCount do
    local EventItemInfo, _ = SysGuideGameStage:GetEventItemInfoByListIndex(i)
    if EventItemInfo then
      if 2 == EventItemInfo.RewardState then
        table.insert(done_process_event_ids, tostring(EventItemInfo.ItemId))
      elseif 0 == EventItemInfo.RewardState then
        table.insert(process_event_ids, tostring(EventItemInfo.ItemId))
      end
    end
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideGameStage")
  event_data.stage_id = StageId
  event_data.process = tostring(CurEventCount_Completed) .. "_" .. tostring(SysGuideGameStage.CurEventCount_Sum)
  event_data.source = tostring(source)
  event_data.red_dot = tostring(red_dot)
  event_data.process_event_id = table.concat(process_event_ids, ",") or ""
  event_data.done_process_event_id = table.concat(done_process_event_ids, ",") or ""
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Process_Event, _SP.TrackSystem.Config.SubCategoryType.Event_Stage_Exposure, event_data)
end

return SM_Common_DetectiveGuideGameStage
