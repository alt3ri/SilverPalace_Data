local c_UMG_SPEditableTextTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPEditableTextTest/ControllerBase/c_UMG_SPEditableTextTest_Main_Base")
local LOG_PREFIX = "[SPEditableTextTest]"
local MAX_LOG_LINES = 12

local function _boolText(Value)
  return Value and "Yes" or "No"
end

function c_UMG_SPEditableTextTest_Main:OnInitialize()
  self.DelegateHandles = {}
  self:_ResetRuntimeState()
end

function c_UMG_SPEditableTextTest_Main:OnUnInitialize()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "SPEditableTextTest")
end

function c_UMG_SPEditableTextTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "SPEditableTextTest")
  self:_ResetRuntimeState()
  self:_BindDelegates()
  self:_RefreshAllText()
end

function c_UMG_SPEditableTextTest_Main:OnHidden()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, "SPEditableTextTest")
end

function c_UMG_SPEditableTextTest_Main:_GetEditableText()
  return self.WidgetBP and self.WidgetBP.EditableText_Test
end

function c_UMG_SPEditableTextTest_Main:_SetText(WidgetName, Text)
  local Widget = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_SPEditableTextTest_Main:_GetCurrentValue()
  local EditableText = self:_GetEditableText()
  if nil == EditableText then
    return ""
  end
  return tostring(EditableText:GetText())
end

function c_UMG_SPEditableTextTest_Main:_ResetRuntimeState()
  self.bHovered = false
  self.bPressed = false
  self.bFocused = false
  self:_ResetEventHistory()
end

function c_UMG_SPEditableTextTest_Main:_ResetEventHistory()
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Waiting for input"
  self.Stats = {
    Pressed = 0,
    Released = 0,
    Hovered = 0,
    Unhovered = 0,
    FocusReceived = 0,
    FocusLost = 0,
    TextChanged = 0,
    TextCommitted = 0
  }
end

function c_UMG_SPEditableTextTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local EditableText = self:_GetEditableText()
  if nil == EditableText then
    _SP.Logger.LogWarn(LOG_PREFIX .. " EditableText_Test was not found")
    return
  end
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnPressed, self, self._OnPressed))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnReleased, self, self._OnReleased))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnHovered, self, self._OnHovered))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnUnhovered, self, self._OnUnhovered))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnFocusReceived, self, self._OnFocusReceived))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnFocusLost, self, self._OnFocusLost))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnTextChanged, self, self._OnTextChanged))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(EditableText.OnTextCommitted, self, self._OnTextCommitted))
  if nil ~= self.WidgetBP.Button_ClearLog then
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_ClearLog.OnClicked, self, self._OnClearLogClicked))
  end
end

function c_UMG_SPEditableTextTest_Main:_UnbindDelegates()
  for _, DelegateHandle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateHandle)
  end
  self.DelegateHandles = {}
end

function c_UMG_SPEditableTextTest_Main:_AddDelegateHandle(DelegateHandle)
  if nil ~= DelegateHandle then
    self.DelegateHandles[#self.DelegateHandles + 1] = DelegateHandle
  end
end

function c_UMG_SPEditableTextTest_Main:_RefreshAllText()
  self:_SetText("Text_State", string.format("STATE  Hovered %s  |  Pressed %s  |  Focused %s", _boolText(self.bHovered), _boolText(self.bPressed), _boolText(self.bFocused)))
  self:_SetText("Text_Counts", string.format([[
INTERACTION  Pressed %d  |  Released %d  |  Hovered %d  |  Unhovered %d
FOCUS  Received %d  |  Lost %d    TEXT  Changed %d  |  Committed %d]], self.Stats.Pressed, self.Stats.Released, self.Stats.Hovered, self.Stats.Unhovered, self.Stats.FocusReceived, self.Stats.FocusLost, self.Stats.TextChanged, self.Stats.TextCommitted))
  self:_SetText("Text_CurrentValue", "VALUE  " .. self:_GetCurrentValue())
  self:_SetText("Text_LatestEvent", "LATEST  " .. self.LatestEvent)
  if 0 == #self.EventLog then
    self:_SetText("Text_EventLog", [[
EVENT LOG
No events yet.]])
  else
    self:_SetText("Text_EventLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_SPEditableTextTest_Main:_RecordEvent(EventType, Detail)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %-15s", self.EventSequence, EventType)
  if nil ~= Detail and "" ~= Detail then
    Line = Line .. "  " .. Detail
  end
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestEvent = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_SPEditableTextTest_Main:_OnPressed(DelegateID)
  self.bPressed = true
  self.Stats.Pressed = self.Stats.Pressed + 1
  self:_RecordEvent("PRESSED")
end

function c_UMG_SPEditableTextTest_Main:_OnReleased(DelegateID)
  self.bPressed = false
  self.Stats.Released = self.Stats.Released + 1
  self:_RecordEvent("RELEASED")
end

function c_UMG_SPEditableTextTest_Main:_OnHovered(DelegateID)
  self.bHovered = true
  self.Stats.Hovered = self.Stats.Hovered + 1
  self:_RecordEvent("HOVERED")
end

function c_UMG_SPEditableTextTest_Main:_OnUnhovered(DelegateID)
  self.bHovered = false
  self.Stats.Unhovered = self.Stats.Unhovered + 1
  self:_RecordEvent("UNHOVERED")
end

function c_UMG_SPEditableTextTest_Main:_OnFocusReceived(DelegateID)
  self.bFocused = true
  self.Stats.FocusReceived = self.Stats.FocusReceived + 1
  self:_RecordEvent("FOCUS RECEIVED")
end

function c_UMG_SPEditableTextTest_Main:_OnFocusLost(DelegateID)
  self.bFocused = false
  self.Stats.FocusLost = self.Stats.FocusLost + 1
  self:_RecordEvent("FOCUS LOST")
end

function c_UMG_SPEditableTextTest_Main:_OnTextChanged(DelegateID, Text)
  self.Stats.TextChanged = self.Stats.TextChanged + 1
  self:_RecordEvent("TEXT CHANGED", tostring(Text))
end

function c_UMG_SPEditableTextTest_Main:_OnTextCommitted(DelegateID, Text, CommitMethod)
  self.Stats.TextCommitted = self.Stats.TextCommitted + 1
  self:_RecordEvent("TEXT COMMITTED", string.format("%s (%s)", tostring(Text), tostring(CommitMethod)))
end

function c_UMG_SPEditableTextTest_Main:_OnClearLogClicked(DelegateID)
  self:_ResetEventHistory()
  self.LatestEvent = "Event log cleared"
  self:_RefreshAllText()
end

return c_UMG_SPEditableTextTest_Main
