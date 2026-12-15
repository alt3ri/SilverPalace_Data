local c_UMG_FixedSectorTouchWidgetTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FixedSectorTouchWidgetTest/ControllerBase/c_UMG_FixedSectorTouchWidgetTest_Main_Base")
local LOG_PREFIX = "[FixedSectorTouchWidgetTest]"
local MAX_LOG_LINES = 12

local function _formatVector(Vector)
  if nil == Vector then
    return "(n/a)"
  end
  return string.format("(%.1f, %.1f)", tonumber(Vector.X) or 0, tonumber(Vector.Y) or 0)
end

local function _getRegionName(EventData)
  if nil == EventData or nil == EventData.RegionName then
    return "None"
  end
  return tostring(EventData.RegionName)
end

function c_UMG_FixedSectorTouchWidgetTest_Main:OnInitialize()
  self.DelegateHandles = {}
  self:_ResetRuntimeState()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:OnUnInitialize()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "FixedSectorTouchWidgetTest")
end

function c_UMG_FixedSectorTouchWidgetTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "FixedSectorTouchWidgetTest")
  self:_ResetRuntimeState()
  self:_BindDelegates()
  self:_RefreshAllText()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:OnHidden()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "FixedSectorTouchWidgetTest")
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_GetTouchWidget()
  return self.WidgetBP and self.WidgetBP.FixedSectorTouch
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_SetText(WidgetName, Text)
  local Widget = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_ResetRuntimeState()
  self.bTouching = false
  self.LastTouchPosition = nil
  self.ActiveRegionName = "None"
  self.ActiveRegionIndex = -1
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Waiting for input"
  self.Stats = {
    Enter = 0,
    Exit = 0,
    Release = 0,
    Move = 0
  }
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local Touch = self:_GetTouchWidget()
  if nil == Touch then
    _SP.Logger.LogWarn(LOG_PREFIX .. " FixedSectorTouch widget was not found")
    return
  end
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_Vector2D(Touch.OnTouchedStart, self, self._OnTouchedStart))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_Vector2D(Touch.OnTouchedMove, self, self._OnTouchedMove))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_Vector2D(Touch.OnTouchedEnd, self, self._OnTouchedEnd))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_FixedSectorEventData(Touch.OnRegionEntered, self, self._OnRegionEntered))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_FixedSectorEventData(Touch.OnRegionExited, self, self._OnRegionExited))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_FixedSectorEventData(Touch.OnRegionReleased, self, self._OnRegionReleased))
  if nil ~= self.WidgetBP.Button_ClearLog then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_ClearLog.OnClicked, self, self._OnClearLogClicked))
  end
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_UnbindDelegates()
  for _, DelegateHandle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateHandle)
  end
  self.DelegateHandles = {}
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_AddDelegateHandle(DelegateHandle)
  if nil ~= DelegateHandle then
    self.DelegateHandles[#self.DelegateHandles + 1] = DelegateHandle
  end
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_RefreshAllText()
  self:_RefreshRegionText()
  self:_RefreshTouchText()
  self:_RefreshCountsText()
  self:_SetText("Text_LatestEvent", "LATEST  " .. self.LatestEvent)
  if 0 == #self.EventLog then
    self:_SetText("Text_EventLog", [[
EVENT LOG
No sector events yet.]])
  else
    self:_SetText("Text_EventLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_RefreshRegionText()
  self:_SetText("Text_RegionState", string.format("REGION  %s  |  Index %d", self.ActiveRegionName, self.ActiveRegionIndex))
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_RefreshTouchText()
  self:_SetText("Text_TouchState", string.format([[
TOUCH  %s
Position %s]], self.bTouching and "Active" or "Idle", _formatVector(self.LastTouchPosition)))
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_RefreshCountsText()
  self:_SetText("Text_Counts", string.format("COUNTS  Enter %d  |  Exit %d  |  Release %d  |  Move %d", self.Stats.Enter, self.Stats.Exit, self.Stats.Release, self.Stats.Move))
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_SyncActiveRegionFromWidget()
  local Touch = self:_GetTouchWidget()
  if nil == Touch then
    return
  end
  self.ActiveRegionIndex = Touch:GetActiveRegionIndex()
  if self.ActiveRegionIndex < 0 then
    self.ActiveRegionName = "None"
  else
    self.ActiveRegionName = tostring(Touch:GetActiveRegionName())
  end
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_AppendSectorEvent(EventType, EventData)
  self.EventSequence = self.EventSequence + 1
  local RegionName = _getRegionName(EventData)
  local RegionIndex = EventData and (tonumber(EventData.RegionIndex) or -1) or -1
  local Angle = EventData and (tonumber(EventData.AngleDegrees) or 0) or 0
  local Magnitude = EventData and (tonumber(EventData.NormalizedOuterMagnitude) or 0) or 0
  local Position = EventData and EventData.ScreenPosition or nil
  local Line = string.format("#%03d %-7s %-5s i=%d a=%6.1f outer=%.2f pos=%s", self.EventSequence, EventType, RegionName, RegionIndex, Angle, Magnitude, _formatVector(Position))
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestEvent = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnTouchedStart(DelegateID, Position)
  self.bTouching = true
  self.LastTouchPosition = Position
  self.ActiveRegionName = "None"
  self.ActiveRegionIndex = -1
  self.LatestEvent = "Touch started at " .. _formatVector(Position)
  self:_RefreshAllText()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnTouchedMove(DelegateID, Position)
  self.bTouching = true
  self.LastTouchPosition = Position
  self.Stats.Move = self.Stats.Move + 1
  self:_SyncActiveRegionFromWidget()
  self:_RefreshRegionText()
  self:_RefreshTouchText()
  self:_RefreshCountsText()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnTouchedEnd(DelegateID, Position)
  self.bTouching = false
  self.LastTouchPosition = Position
  self.ActiveRegionName = "None"
  self.ActiveRegionIndex = -1
  self.LatestEvent = "Touch ended at " .. _formatVector(Position)
  self:_RefreshAllText()
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnRegionEntered(DelegateID, EventData)
  self.Stats.Enter = self.Stats.Enter + 1
  self.ActiveRegionName = _getRegionName(EventData)
  self.ActiveRegionIndex = EventData and (tonumber(EventData.RegionIndex) or -1) or -1
  self:_AppendSectorEvent("ENTER", EventData)
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnRegionExited(DelegateID, EventData)
  self.Stats.Exit = self.Stats.Exit + 1
  self.ActiveRegionName = "None"
  self.ActiveRegionIndex = -1
  self:_AppendSectorEvent("EXIT", EventData)
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnRegionReleased(DelegateID, EventData)
  self.Stats.Release = self.Stats.Release + 1
  self.ActiveRegionName = "None"
  self.ActiveRegionIndex = -1
  self:_AppendSectorEvent("RELEASE", EventData)
end

function c_UMG_FixedSectorTouchWidgetTest_Main:_OnClearLogClicked(DelegateID)
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Event log cleared"
  self.Stats.Enter = 0
  self.Stats.Exit = 0
  self.Stats.Release = 0
  self.Stats.Move = 0
  self:_SyncActiveRegionFromWidget()
  self:_RefreshAllText()
end

return c_UMG_FixedSectorTouchWidgetTest_Main
