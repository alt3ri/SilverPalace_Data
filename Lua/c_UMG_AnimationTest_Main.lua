local c_UMG_AnimationTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_AnimationTest/ControllerBase/c_UMG_AnimationTest_Main_Base")
local LOG_PREFIX = "[AnimationTest]"
local CURSOR_OWNER = "AnimationTest"
local MAX_LOG_LINES = 12
local FAST_ANIM = "AnimationTest_Fast"
local ControllerBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function _boolText(Value)
  return Value and "Yes" or "No"
end

local function _visibilityText(Widget)
  if nil == Widget or nil == Widget.GetVisibility then
    return "n/a"
  end
  return tostring(Widget:GetVisibility())
end

function c_UMG_AnimationTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_AnimationTest_ChildA_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AnimationTest_ChildA_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AnimationTest_ChildA_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildA_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_AnimationTest_ChildB_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AnimationTest_ChildB_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AnimationTest_ChildB_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_AnimationTest_ChildB_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_AnimState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AnimState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_AnimState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_AnimState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_AnimState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_JoinState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_JoinState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_JoinState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_JoinState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_JoinState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_JoinState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_JoinState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Counts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Counts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Counts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Counts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Counts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_LatestEvent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LatestEvent_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_LatestEvent_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestEvent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestEvent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_LatestEvent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PauseFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_PauseFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PauseFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PauseFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PauseFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ResumeFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ResumeFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ResumeFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ResumeFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ResumeFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_FastAnimationTest_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_FastAnimationTest_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_FastAnimationTest_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_FastAnimationTest_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_FastAnimationTest_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_SlotAnimationTest_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SlotAnimationTest_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SlotAnimationTest_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SlotAnimationTest_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SlotAnimationTest_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_StopFast_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_StopFast_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_StopFast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_StopFast_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_StopFast_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ReplayIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ReplayIn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ReplayIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ReplayIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ReplayIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ReplayShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ReplayShow_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ReplayShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ReplayShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ReplayShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_HidePanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_HidePanel_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_HidePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_HidePanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_HidePanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self:_ResetRuntimeState()
  self:_BindLifecycleDelegates()
end

function c_UMG_AnimationTest_Main:OnUnInitialize()
  self:_UnbindLifecycleDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_AnimationTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, CURSOR_OWNER)
  self:_ResetRuntimeState()
  self:_AppendLog("SHOW state=" .. tostring(self.CurrentInAnimationPlayState) .. " gen=" .. tostring(self.CommonOutGeneration))
end

function c_UMG_AnimationTest_Main:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
  self:_AppendLog("HIDDEN vis=" .. _visibilityText(self.WidgetBP) .. " pending=" .. tostring(self:_CountPendingDescendants()))
end

function c_UMG_AnimationTest_Main:_ResetRuntimeState()
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Waiting for animation events"
  self.Stats = {
    CommonInEnd = 0,
    CommonOutEnd = 0,
    DescendantEnd = 0,
    FastEnd = 0,
    SlotEnd = 0,
    FastPlay = 0,
    SlotPlay = 0,
    Pause = 0,
    Resume = 0,
    Stop = 0,
    ReplayIn = 0,
    ReplayShow = 0,
    Hide = 0
  }
end

function c_UMG_AnimationTest_Main:_BindLifecycleDelegates()
  if self._commonInEndHandleID == nil then
    self._commonInEndHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
  end
  if nil == self._commonOutEndHandleID then
    self._commonOutEndHandleID = self:RegisterCommonOutAnimationEndDelegate(self, self._OnCommonOutAnimationEnd)
  end
end

function c_UMG_AnimationTest_Main:_UnbindLifecycleDelegates()
  if self._commonInEndHandleID ~= nil then
    self:UnRegisterCommonInAnimationEndDelegate(self._commonInEndHandleID)
    self._commonInEndHandleID = nil
  end
  if nil ~= self._commonOutEndHandleID then
    self:UnRegisterCommonOutAnimationEndDelegate(self._commonOutEndHandleID)
    self._commonOutEndHandleID = nil
  end
end

function c_UMG_AnimationTest_Main:_CountPendingDescendants()
  local Count = 0
  if self.PendingDescendantOutIds ~= nil then
    for _ in pairs(self.PendingDescendantOutIds) do
      Count = Count + 1
    end
  end
  return Count
end

function c_UMG_AnimationTest_Main:_GetFastHandle()
  local Map = self.CurrentPlayAnimationHandleIDMap
  local WidgetBP = self.WidgetBP
  if nil == Map or nil == WidgetBP or nil == Map[WidgetBP] then
    return nil
  end
  return Map[WidgetBP][FAST_ANIM]
end

function c_UMG_AnimationTest_Main:_IsFastPaused()
  local HandleId = self:_GetFastHandle()
  return nil ~= HandleId and nil ~= self.PausedAnimationInfoCache and nil ~= self.PausedAnimationInfoCache[HandleId]
end

function c_UMG_AnimationTest_Main:_SetText(WidgetName, Text)
  local Widget = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_AnimationTest_Main:_RefreshAllText()
  local Config = self:GetWidgetAnimationConfig()
  self:_SetText("Text_AnimState", string.format([[
STATE  %s  |  Show %s  |  Gen %s  |  RootOut %s
VIS  %s  |  AutoIn %s  Loop %s  Out %s]], tostring(self.CurrentInAnimationPlayState), _boolText(self.bIsShow), tostring(self.CommonOutGeneration), _boolText(self.bRootOutFinished), _visibilityText(self.WidgetBP), _boolText(Config.bAutoPlayCommonIn), _boolText(Config.bAutoPlayCommonLoop), _boolText(Config.bAutoPlayCommonOut)))
  self:_SetText("Text_JoinState", string.format([[
JOIN  pending descendants %d  |  FAST handle %s  paused %s
ChildA %s  |  ChildB %s]], self:_CountPendingDescendants(), tostring(self:_GetFastHandle()), _boolText(self:_IsFastPaused()), _visibilityText(self.WidgetBP and self.WidgetBP.UMG_AnimationTest_ChildA), _visibilityText(self.WidgetBP and self.WidgetBP.UMG_AnimationTest_ChildB)))
  self:_SetText("Text_Counts", string.format([[
COUNTS  InEnd %d  OutEnd %d  DescEnd %d  FastEnd %d  SlotEnd %d
PLAY  Fast %d  Slot %d  Pause %d  Resume %d  Stop %d  ReplayIn %d  ReplayShow %d  Hide %d]], self.Stats.CommonInEnd, self.Stats.CommonOutEnd, self.Stats.DescendantEnd, self.Stats.FastEnd, self.Stats.SlotEnd, self.Stats.FastPlay, self.Stats.SlotPlay, self.Stats.Pause, self.Stats.Resume, self.Stats.Stop, self.Stats.ReplayIn, self.Stats.ReplayShow, self.Stats.Hide))
  self:_SetText("Text_LatestEvent", "LATEST  " .. self.LatestEvent)
  if 0 == #self.EventLog then
    self:_SetText("Text_EventLog", [[
EVENT LOG
No animation events yet.]])
  else
    self:_SetText("Text_EventLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_AnimationTest_Main:_AppendLog(EventLabel)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %s", self.EventSequence, EventLabel)
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestEvent = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_AnimationTest_Main:_OnCommonInAnimationEnd()
  self.Stats.CommonInEnd = self.Stats.CommonInEnd + 1
  self:_AppendLog("COMMON_IN_END state=" .. tostring(self.CurrentInAnimationPlayState))
end

function c_UMG_AnimationTest_Main:_OnCommonOutAnimationEnd()
  self.Stats.CommonOutEnd = self.Stats.CommonOutEnd + 1
  self:_AppendLog("COMMON_OUT_END vis=" .. _visibilityText(self.WidgetBP))
end

function c_UMG_AnimationTest_Main:OnDescendantStateAnimationEnd(AnimationName, PlayBackId, Generation)
  self.Stats.DescendantEnd = self.Stats.DescendantEnd + 1
  self:_AppendLog(string.format("DESCENDANT_END anim=%s id=%s gen=%s pending=%s", tostring(AnimationName), tostring(PlayBackId), tostring(Generation), tostring(self:_CountPendingDescendants())))
  ControllerBase.OnDescendantStateAnimationEnd(self, AnimationName, PlayBackId, Generation)
  self:_RefreshAllText()
end

function c_UMG_AnimationTest_Main:BindEvent_Button_FastAnimationTest_OnClicked()
  self.Stats.FastPlay = self.Stats.FastPlay + 1
  local bOk = self:PlayAnimation(FAST_ANIM, 0, 1, nil, 10, false, "FastAnimationTestEvent")
  self:_AppendLog("FAST PLAY speed=10 ok=" .. tostring(bOk) .. " handle=" .. tostring(self:_GetFastHandle()))
end

function c_UMG_AnimationTest_Main:FastAnimationTestEvent()
  self.Stats.FastEnd = self.Stats.FastEnd + 1
  self:_AppendLog("FAST END")
end

function c_UMG_AnimationTest_Main:BindEvent_Button_SlotAnimationTest_OnClicked()
  local ChildA = self.WidgetBP and self.WidgetBP.UMG_AnimationTest_ChildA
  if nil == ChildA then
    self:_AppendLog("SLOT PLAY missing UMG_AnimationTest_ChildA")
    return
  end
  self.Stats.SlotPlay = self.Stats.SlotPlay + 1
  local bOk = self:PlayUserWidgetAnimation({
    WidgetBP = ChildA,
    AnimationName = "Common_In",
    EventName = "SlotAnimationTestEvent",
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
  self:_AppendLog("SLOT PLAY ChildA Common_In ok=" .. tostring(bOk))
end

function c_UMG_AnimationTest_Main:SlotAnimationTestEvent()
  self.Stats.SlotEnd = self.Stats.SlotEnd + 1
  self:_AppendLog("SLOT END ChildA Common_In")
end

function c_UMG_AnimationTest_Main:BindEvent_Button_PauseFast_OnClicked()
  local bOk = self:PauseAnimationEvent(FAST_ANIM)
  if bOk then
    self.Stats.Pause = self.Stats.Pause + 1
  end
  self:_AppendLog("PAUSE FAST ok=" .. tostring(bOk) .. " paused=" .. _boolText(self:_IsFastPaused()))
end

function c_UMG_AnimationTest_Main:BindEvent_Button_ResumeFast_OnClicked()
  local bOk = self:ResumeAnimationEvent(FAST_ANIM)
  if bOk then
    self.Stats.Resume = self.Stats.Resume + 1
  end
  self:_AppendLog("RESUME FAST ok=" .. tostring(bOk) .. " paused=" .. _boolText(self:_IsFastPaused()))
end

function c_UMG_AnimationTest_Main:BindEvent_Button_StopFast_OnClicked()
  self.Stats.Stop = self.Stats.Stop + 1
  self:StopAnimation(FAST_ANIM)
  self:_AppendLog("STOP FAST handle=" .. tostring(self:_GetFastHandle()))
end

function c_UMG_AnimationTest_Main:BindEvent_Button_ReplayIn_OnClicked()
  self.Stats.ReplayIn = self.Stats.ReplayIn + 1
  self:_AppendLog("REPLAY IN before gen=" .. tostring(self.CommonOutGeneration))
  self:PlayCommonStateAnimation("Common_In")
  self:_RefreshAllText()
end

function c_UMG_AnimationTest_Main:BindEvent_Button_ReplayShow_OnClicked()
  self.Stats.ReplayShow = self.Stats.ReplayShow + 1
  self:_AppendLog("REPLAY SHOW hide-then-show gen=" .. tostring(self.CommonOutGeneration))
  self:OnHide_ControllerBase()
  self:OnShow_ControllerBase()
end

function c_UMG_AnimationTest_Main:BindEvent_Button_HidePanel_OnClicked()
  self.Stats.Hide = self.Stats.Hide + 1
  self:_AppendLog("HIDE PANEL")
  self:OnHide_ControllerBase()
end

function c_UMG_AnimationTest_Main:BindEvent_Button_ClearLog_OnClicked()
  local CommonInEnd = self.Stats.CommonInEnd
  local CommonOutEnd = self.Stats.CommonOutEnd
  self:_ResetRuntimeState()
  self.Stats.CommonInEnd = CommonInEnd
  self.Stats.CommonOutEnd = CommonOutEnd
  self.LatestEvent = "Event log cleared"
  self:_RefreshAllText()
end

local SwallowEvents = {
  "BindEvent_Button_FastAnimationTest_OnPressed",
  "BindEvent_Button_FastAnimationTest_OnReleased",
  "BindEvent_Button_FastAnimationTest_OnHovered",
  "BindEvent_Button_FastAnimationTest_OnUnhovered",
  "BindEvent_Button_SlotAnimationTest_OnPressed",
  "BindEvent_Button_SlotAnimationTest_OnReleased",
  "BindEvent_Button_SlotAnimationTest_OnHovered",
  "BindEvent_Button_SlotAnimationTest_OnUnhovered",
  "BindEvent_Button_PauseFast_OnPressed",
  "BindEvent_Button_PauseFast_OnReleased",
  "BindEvent_Button_PauseFast_OnHovered",
  "BindEvent_Button_PauseFast_OnUnhovered",
  "BindEvent_Button_ResumeFast_OnPressed",
  "BindEvent_Button_ResumeFast_OnReleased",
  "BindEvent_Button_ResumeFast_OnHovered",
  "BindEvent_Button_ResumeFast_OnUnhovered",
  "BindEvent_Button_StopFast_OnPressed",
  "BindEvent_Button_StopFast_OnReleased",
  "BindEvent_Button_StopFast_OnHovered",
  "BindEvent_Button_StopFast_OnUnhovered",
  "BindEvent_Button_ReplayIn_OnPressed",
  "BindEvent_Button_ReplayIn_OnReleased",
  "BindEvent_Button_ReplayIn_OnHovered",
  "BindEvent_Button_ReplayIn_OnUnhovered",
  "BindEvent_Button_ReplayShow_OnPressed",
  "BindEvent_Button_ReplayShow_OnReleased",
  "BindEvent_Button_ReplayShow_OnHovered",
  "BindEvent_Button_ReplayShow_OnUnhovered",
  "BindEvent_Button_HidePanel_OnPressed",
  "BindEvent_Button_HidePanel_OnReleased",
  "BindEvent_Button_HidePanel_OnHovered",
  "BindEvent_Button_HidePanel_OnUnhovered",
  "BindEvent_Button_ClearLog_OnPressed",
  "BindEvent_Button_ClearLog_OnReleased",
  "BindEvent_Button_ClearLog_OnHovered",
  "BindEvent_Button_ClearLog_OnUnhovered"
}

local function _Swallow()
end

for _, EventName in ipairs(SwallowEvents) do
  c_UMG_AnimationTest_Main[EventName] = _Swallow
end
return c_UMG_AnimationTest_Main
