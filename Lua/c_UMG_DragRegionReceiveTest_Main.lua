local c_UMG_DragRegionReceiveTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragRegionReceiveTest/ControllerBase/c_UMG_DragRegionReceiveTest_Main_Base")
local LOG_PREFIX = "[DragRegionReceiveTest]"
local MAX_LOG_LINES = 12
local DRAG_KEY_RED = "Red"
local DRAG_KEY_BLUE = "Blue"
local RECEIVE_ZONES = {
  "Receive_Big",
  "Receive_Small",
  "Receive_KeyRed"
}
local EVENT_ENTER = "ENTER"
local EVENT_LEAVE = "LEAVE"
local EVENT_DROP = "DROP"

local function _formatKey(DragKey)
  if nil == DragKey then
    return "-"
  end
  local Text = tostring(DragKey)
  if "" == Text or "None" == Text then
    return "-"
  end
  return Text
end

local function _getObjectName(Object)
  if nil == Object then
    return "-"
  end
  return tostring(Object:GetName())
end

function c_UMG_DragRegionReceiveTest_Main:OnInitialize()
  self.DelegateHandles = {}
  self:_ResetRuntimeState()
end

function c_UMG_DragRegionReceiveTest_Main:OnUnInitialize()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "DragRegionReceiveTest")
end

function c_UMG_DragRegionReceiveTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "DragRegionReceiveTest")
  self:_ResetRuntimeState()
  self:_PushDragKeyToSource()
  self:_BindDelegates()
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:OnHidden()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "DragRegionReceiveTest")
end

function c_UMG_DragRegionReceiveTest_Main:_GetWidget(WidgetName)
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    return nil
  end
  return WidgetBP[WidgetName]
end

function c_UMG_DragRegionReceiveTest_Main:_SetText(WidgetName, Text)
  local Widget = self:_GetWidget(WidgetName)
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_DragRegionReceiveTest_Main:_ResetRuntimeState()
  self.SourceState = "Idle"
  self.CurrentDragKey = DRAG_KEY_RED
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Waiting for input"
  self.Stats = {
    Enter = 0,
    Leave = 0,
    Drop = 0
  }
  self.ZoneStats = {}
  for _, ZoneName in ipairs(RECEIVE_ZONES) do
    self.ZoneStats[ZoneName] = {
      Enter = 0,
      Leave = 0,
      Drop = 0
    }
  end
end

function c_UMG_DragRegionReceiveTest_Main:_PushDragKeyToSource()
  local Source = self:_GetWidget("DragRegion_Source")
  if nil ~= Source then
    Source:SetDragKey(self.CurrentDragKey)
  end
end

function c_UMG_DragRegionReceiveTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local Source = self:_GetWidget("DragRegion_Source")
  if nil == Source then
    _SP.Logger.LogError(LOG_PREFIX .. " DragRegion_Source was not found")
  else
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Source.OnDragStart, self, self._OnSourceDragStart))
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Source.OnDragEnd, self, self._OnSourceDragEnd))
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Source.OnDragJudgeFail, self, self._OnSourceDragJudgeFail))
  end
  for _, ZoneName in ipairs(RECEIVE_ZONES) do
    local Zone = self:_GetWidget(ZoneName)
    if nil == Zone then
      _SP.Logger.LogError(LOG_PREFIX .. " receive zone was not found: " .. ZoneName)
    else
      self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Zone.OnDragRegionEnter, self, self._OnReceiveZoneEvent, EVENT_ENTER, ZoneName))
      self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Zone.OnDragRegionLeave, self, self._OnReceiveZoneEvent, EVENT_LEAVE, ZoneName))
      self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Zone.OnDragRegionDrop, self, self._OnReceiveZoneEvent, EVENT_DROP, ZoneName))
    end
  end
  local StartDrag = self:_GetWidget("Button_StartDrag")
  if nil ~= StartDrag then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(StartDrag.OnPressed, self, self._OnStartDragPressed))
  else
    _SP.Logger.LogError(LOG_PREFIX .. " Button_StartDrag was not found")
  end
  local ClearLog = self:_GetWidget("Button_ClearLog")
  if nil ~= ClearLog then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(ClearLog.OnClicked, self, self._OnClearLogClicked))
  end
  local KeyRed = self:_GetWidget("Button_KeyRed")
  if nil ~= KeyRed then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(KeyRed.OnClicked, self, self._OnKeyRedClicked))
  end
  local KeyBlue = self:_GetWidget("Button_KeyBlue")
  if nil ~= KeyBlue then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(KeyBlue.OnClicked, self, self._OnKeyBlueClicked))
  end
end

function c_UMG_DragRegionReceiveTest_Main:_UnbindDelegates()
  for _, DelegateHandle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateHandle)
  end
  self.DelegateHandles = {}
end

function c_UMG_DragRegionReceiveTest_Main:_AddDelegateHandle(DelegateHandle)
  if nil ~= DelegateHandle then
    self.DelegateHandles[#self.DelegateHandles + 1] = DelegateHandle
  end
end

function c_UMG_DragRegionReceiveTest_Main:_RefreshAllText()
  self:_RefreshStateText()
  self:_RefreshCountsText()
  self:_SetText("Text_Latest", "LATEST  " .. self.LatestEvent)
  if 0 == #self.EventLog then
    self:_SetText("Text_Log", [[
EVENT LOG
No DragRegion_Receive events yet.]])
  else
    self:_SetText("Text_Log", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_DragRegionReceiveTest_Main:_RefreshStateText()
  local Source = self:_GetWidget("DragRegion_Source")
  local KeyText = "-"
  local TargetText = "-"
  local ConfigText = "-"
  if nil ~= Source then
    KeyText = _formatKey(Source:GetDragKey())
    TargetText = _getObjectName(Source:GetCurrentReceiveRegion())
    ConfigText = string.format("dist=%.0f resp=%.2f", tonumber(Source.DragDistance) or 0, tonumber(Source.DragResponseTime) or 0)
  end
  local ZoneParts = {}
  for _, ZoneName in ipairs(RECEIVE_ZONES) do
    local Zone = self:_GetWidget(ZoneName)
    local Hovered = nil ~= Zone and Zone:IsDragRegionHovered() and "HOVER" or "idle"
    ZoneParts[#ZoneParts + 1] = string.format("%s:%s", ZoneName, Hovered)
  end
  self:_SetText("Text_State", string.format([[
SOURCE   %s   Key=%s
TARGET   %s   (%s)
ZONES    %s]], self.SourceState, KeyText, TargetText, ConfigText, table.concat(ZoneParts, "  ")))
end

function c_UMG_DragRegionReceiveTest_Main:_RefreshCountsText()
  local ZoneParts = {}
  for _, ZoneName in ipairs(RECEIVE_ZONES) do
    local Stat = self.ZoneStats[ZoneName]
    ZoneParts[#ZoneParts + 1] = string.format("%s E%d/L%d/D%d", ZoneName, Stat.Enter, Stat.Leave, Stat.Drop)
  end
  self:_SetText("Text_Counts", string.format([[
TOTAL   Enter %d   Leave %d   Drop %d
%s]], self.Stats.Enter, self.Stats.Leave, self.Stats.Drop, table.concat(ZoneParts, "   ")))
end

function c_UMG_DragRegionReceiveTest_Main:_OnReceiveZoneEvent(DelegateID, DragRegion, DragKey, EventType, ZoneName)
  local Stat = self.ZoneStats[ZoneName]
  if nil == Stat then
    Stat = {
      Enter = 0,
      Leave = 0,
      Drop = 0
    }
    self.ZoneStats[ZoneName] = Stat
  end
  if EventType == EVENT_ENTER then
    self.Stats.Enter = self.Stats.Enter + 1
    Stat.Enter = Stat.Enter + 1
  elseif EventType == EVENT_LEAVE then
    self.Stats.Leave = self.Stats.Leave + 1
    Stat.Leave = Stat.Leave + 1
  elseif EventType == EVENT_DROP then
    self.Stats.Drop = self.Stats.Drop + 1
    Stat.Drop = Stat.Drop + 1
  end
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %-5s %-13s key=%-4s src=%s", self.EventSequence, EventType, ZoneName, _formatKey(DragKey), _getObjectName(DragRegion))
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestEvent = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnSourceDragStart(DelegateID)
  self.SourceState = "Drag"
  self.LatestEvent = "DragRegion OnDragStart"
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnSourceDragEnd(DelegateID)
  self.SourceState = "Idle"
  self.LatestEvent = "DragRegion OnDragEnd"
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnSourceDragJudgeFail(DelegateID)
  self.SourceState = "Idle"
  self.LatestEvent = "DragRegion OnDragJudgeFail"
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnStartDragPressed(DelegateID)
  local Source = self:_GetWidget("DragRegion_Source")
  if nil == Source then
    return
  end
  Source:SetDragKey(self.CurrentDragKey)
  self.SourceState = "DragJudge"
  Source:StartJudgeDrag()
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnKeyRedClicked(DelegateID)
  self:_SetCurrentDragKey(DRAG_KEY_RED)
end

function c_UMG_DragRegionReceiveTest_Main:_OnKeyBlueClicked(DelegateID)
  self:_SetCurrentDragKey(DRAG_KEY_BLUE)
end

function c_UMG_DragRegionReceiveTest_Main:_SetCurrentDragKey(DragKey)
  self.CurrentDragKey = DragKey
  self:_PushDragKeyToSource()
  self.LatestEvent = "DragKey switched to " .. DragKey
  self:_RefreshAllText()
end

function c_UMG_DragRegionReceiveTest_Main:_OnClearLogClicked(DelegateID)
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "History cleared (live state kept)"
  self.Stats = {
    Enter = 0,
    Leave = 0,
    Drop = 0
  }
  for _, ZoneName in ipairs(RECEIVE_ZONES) do
    self.ZoneStats[ZoneName] = {
      Enter = 0,
      Leave = 0,
      Drop = 0
    }
  end
  self:_RefreshAllText()
end

return c_UMG_DragRegionReceiveTest_Main
