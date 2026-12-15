local s_WP_WPM_BigMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPM_BigMap:OnConstruct(waitingList)
  self.BigMapActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BigMapUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TagType2GetName = {
    [_SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC] = self.GetEventName
  }
  self.AudioIdTab = {14045, 14058}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_WPM_BigMap:OnInitialize(waitingList)
  self.MapSubModule = self:GetOtherSubModule("WantedMap")
  self:InitMapTagTable()
  self.CurrentSelectTags = {}
  self.IsInAnimation = false
  self.AnimationTimer = 0
  self.AnimationDuration = 0
end

function s_WP_WPM_BigMap:InitMapTagTable()
  self.FlowData = self.MapSubModule:GetFlowData()
end

function s_WP_WPM_BigMap:GetEventTableByStep(Step)
  return self.FlowData.StepList[Step].Events
end

function s_WP_WPM_BigMap:GetStepByEventID(EventID)
  for _, Step in pairs(self.FlowData.StepList) do
    for _, Event in pairs(Step.Events) do
      if Event.EventID == EventID then
        return Step.Step
      end
    end
  end
end

function s_WP_WPM_BigMap:GetEventProcessID(EventID)
  for _, Step in pairs(self.FlowData.StepList) do
    for _, Event in pairs(Step.Events) do
      if Event.EventID == EventID then
        return Event.ProcessID
      end
    end
  end
end

function s_WP_WPM_BigMap:OnInitializeNetworkData(waitingList)
end

function s_WP_WPM_BigMap:OnActive()
end

function s_WP_WPM_BigMap:OnCoreTick(DeltaTime)
  self.BigMapUpdate:Broadcast(DeltaTime)
  if self.IsInAnimation then
    self.AnimationTimer = self.AnimationTimer + DeltaTime
    if self.AnimationTimer > self.AnimationDuration then
      for _, v in ipairs(self.CurrentSelectTags) do
        if v.Click_Loop then
          v:PlayAnimation(v.Click_Loop, 0, 0)
        end
      end
      self.IsInAnimation = false
      self.AnimationTimer = 0
    end
  end
end

function s_WP_WPM_BigMap:OnClear(waitingList)
end

function s_WP_WPM_BigMap:GetFlowData()
  self.FlowData = self.MapSubModule:GetFlowData()
  return self.FlowData
end

function s_WP_WPM_BigMap:GetEventName(TagID)
  self.EventStatus = self.WantedMap:GetEventStatus(TagID)
  local EventIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterMapEventIcon, self.EventStatus)
  if EventIconConfig then
    return EventIconConfig.TagText
  end
end

function s_WP_WPM_BigMap:GetTagName(TagType, TagID)
  if not self.TagType2GetName[TagType] then
    _SP.Logger.LogWarn("s_WP_WPM_BigMap:GetTagName TagUIType not found TagType: %d", TagType)
    return ""
  end
  return self.TagType2GetName[TagType](self, TagID)
end

function s_WP_WPM_BigMap:EventTagClick(EventID)
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC
  local TagWidgetTable = self.MapViewMgr.TagWidgetTable
  local TrackTagWidgetTable = self.MapViewMgr.TrackTagWidgetTable
  local Tag = (not TagWidgetTable[TagType] or not TagWidgetTable[TagType][EventID]) and TrackTagWidgetTable[TagType] and TrackTagWidgetTable[TagType][EventID]
  if not Tag then
    return
  end
  local TagWidget = Tag.Widget
  local TagInfo = Tag.TagInfoWrap.TagInfo
  local InEllipse = self.MapView:CalcRectIndicator(TagInfo.LocationX, TagInfo.LocationY)
  if not InEllipse then
    self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagInfo.LocationX, TagInfo.LocationY, self.MapViewMgr.ViewSize, self.MapViewMgr.ViewSize / 2, true)
  end
  self:OnClickTag(EventID, Tag.TagInfoWrap.TagInfo, TagWidget, true)
end

function s_WP_WPM_BigMap:OnClickTag(ID, TagInfo, TagWidget, IsMultiSelect)
  _SP.Logger.LogFormat("s_WP_WPM_BigMap:OnClickTag before _SP.AudioUtil.PlayAudioAt2DSync(14058)")
  _SP.AudioUtil.PlayAudioAt2DSync(14058)
  _SP.Logger.LogFormat("s_WP_WPM_BigMap:OnClickTag after _SP.AudioUtil.PlayAudioAt2DSync(14058)")
  if not IsMultiSelect and not self:IsCurrentSelect(TagWidget) then
    self:StopTagAnimation()
    self.CurrentSelectTags = {}
  end
  if self:IsCurrentSelect(TagWidget) then
    return
  end
  table.insert(self.CurrentSelectTags, TagWidget)
  self:PlaySelectTagAnimation()
end

function s_WP_WPM_BigMap:ClearCurrentSelectTags()
  self:StopTagAnimation()
  self.CurrentSelectTags = {}
end

function s_WP_WPM_BigMap:TagOnClick(ID, TagWidget, TagType, TagID, IsMultiSelect)
  local TagWidgetTable = self.MapViewMgr.TagWidgetTable
  local TrackTagWidgetTable = self.MapViewMgr.TrackTagWidgetTable
  local TagInfoWrap = (not (TagWidgetTable[TagType] and TagWidgetTable[TagType][TagID]) or not TagWidgetTable[TagType][TagID].TagInfoWrap) and TrackTagWidgetTable[TagType] and TrackTagWidgetTable[TagType][TagID] and TrackTagWidgetTable[TagType][TagID].TagInfoWrap
  if not TagInfoWrap then
    _SP.Logger.LogError("TagOnClick TagInfoWrap not exist, TagType: %d, TagID: %d", TagType, TagID)
    return
  end
  local OverlapTagList = self.MapViewMgr:GetOverlapTag(TagType, TagID)
  if #OverlapTagList <= 1 then
    self:OnClickTag(ID, TagInfoWrap.TagInfo, TagWidget)
  else
    _SP.Logger.LogFormat("s_WP_WPM_BigMap:TagOnClick before _SP.AudioUtil.PlayAudioAt2DSync(14058)")
    _SP.AudioUtil.PlayAudioAt2DSync(14058)
    _SP.Logger.LogFormat("s_WP_WPM_BigMap:TagOnClick after _SP.AudioUtil.PlayAudioAt2DSync(14058)")
    self:StopTagAnimation()
    self.CurrentSelectTags = {}
    table.insert(self.CurrentSelectTags, TagWidget)
    self:PlaySelectTagAnimation()
  end
end

function s_WP_WPM_BigMap:TrackTagOnClick(ID, TagWidget, TagType, TagID, IsMultiSelect)
  local TagInfoWrap = self.MapViewMgr.TrackTagWidgetTable[TagType][TagID].TagInfoWrap
  local TagInfo = TagInfoWrap.TagInfo
  local InEllipse = self.MapView:CalcRectIndicator(TagInfo.LocationX, TagInfo.LocationY)
  if not InEllipse then
    self:TagOnClick(ID, TagWidget, TagType, TagID, IsMultiSelect)
  else
    self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagInfo.LocationX, TagInfo.LocationY, self.MapViewMgr.ViewSize, self.MapViewMgr.ViewSize / 2, true)
    self:OnClickTag(ID, TagInfoWrap.TagInfo, TagWidget, IsMultiSelect)
  end
end

function s_WP_WPM_BigMap:StopTagAnimation()
  for _, v in ipairs(self.CurrentSelectTags) do
    if v.Click_Loop then
      v:StopAnimation(v.Click_Loop)
    end
    if v.Click_Out then
      v:PlayAnimation(v.Click_Out)
    end
  end
  self.IsInAnimation = false
end

function s_WP_WPM_BigMap:PlaySelectTagAnimation()
  if 0 == #self.CurrentSelectTags then
    return
  end
  for _, v in ipairs(self.CurrentSelectTags) do
    if v.Map_Click then
      v.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if v.Click_Loop then
        v:StopAnimation(v.Click_Loop)
      end
      if v.Click_Out then
        v:StopAnimation(v.Click_Out)
      end
      v:PlayAnimation(v.Map_Click)
    end
  end
  self.AnimationDuration = self.CurrentSelectTags[1].Map_Click:GetEndTime() + 0.2
  self.IsInAnimation = true
  self.AnimationTimer = 0
end

function s_WP_WPM_BigMap:SetMapViewMgr(MapViewMgr)
  self.MapViewMgr = MapViewMgr
  self.MapView = self.MapViewMgr.MapView
end

function s_WP_WPM_BigMap:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPM_BigMap:IsCurrentSelect(TagWidget)
  for _, v in ipairs(self.CurrentSelectTags) do
    if v == TagWidget then
      return true
    end
  end
  return false
end

return s_WP_WPM_BigMap
