local c_UMG_SPButtonTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPButtonTest/ControllerBase/c_UMG_SPButtonTest_Main_Base")
local LOG_PREFIX = "[SPButtonTest]"
local CURSOR_OWNER = "SPButtonTest"
local MAX_LOG_LINES = 16

local function _boolText(Value)
  return Value and "Yes" or "No"
end

function c_UMG_SPButtonTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_SPButtonTarget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_SPButtonTarget_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_SPButtonTarget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_SPButtonTarget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_SPButtonTarget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_EnableInteraction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_EnableInteraction_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_EnableInteraction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_EnableInteraction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_EnableInteraction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_DisableInteraction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_DisableInteraction_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_DisableInteraction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_DisableInteraction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_DisableInteraction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_InteractionState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_InteractionState_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_InteractionState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_InteractionState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_InteractionState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_InteractionState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_InteractionState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NativeCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NativeCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NativeCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NativeCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NativeCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NativeCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NativeCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_RightCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RightCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_RightCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RightCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RightCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RightCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_RightCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_AnimCounts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AnimCounts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_AnimCounts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimCounts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_AnimCounts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_AnimCounts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_AnimCounts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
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
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.DelegateHandles = {}
  self:_ResetRuntimeState()
end

function c_UMG_SPButtonTest_Main:OnUnInitialize()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_SPButtonTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, CURSOR_OWNER)
  self:_ResetRuntimeState()
  local Target = self:_GetTargetButton()
  if nil ~= Target then
    Target:SetEnableInteraction(true)
  end
  self:_BindDelegates()
  self:_RefreshAllText()
end

function c_UMG_SPButtonTest_Main:OnHidden()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_SPButtonTest_Main:_GetTargetButton()
  return self.WidgetBP and self.WidgetBP.Button_SPButtonTarget
end

function c_UMG_SPButtonTest_Main:_SetText(WidgetName, Text)
  local Widget = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_SPButtonTest_Main:_ResetRuntimeState()
  self.bInteractionEnabled = true
  self.bHovered = false
  self.bPressed = false
  self:_ResetEventHistory()
end

function c_UMG_SPButtonTest_Main:_ResetEventHistory()
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestEvent = "Waiting for input"
  self.Stats = {
    NativeClicked = 0,
    NativePressed = 0,
    NativeReleased = 0,
    NativeHovered = 0,
    NativeUnhovered = 0,
    RightClicked = 0,
    RightPressed = 0,
    RightReleased = 0,
    AnimClicked = 0,
    AnimPressed = 0,
    AnimReleased = 0,
    AnimHovered = 0,
    AnimUnhovered = 0
  }
end

function c_UMG_SPButtonTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local Target = self:_GetTargetButton()
  if nil == Target then
    _SP.Logger.LogWarn(LOG_PREFIX .. " Button_SPButtonTarget was not found")
    return
  end
  self:_BindMulticast(Target.OnClicked, self._OnNativeClicked)
  self:_BindMulticast(Target.OnPressed, self._OnNativePressed)
  self:_BindMulticast(Target.OnReleased, self._OnNativeReleased)
  self:_BindMulticast(Target.OnHovered, self._OnNativeHovered)
  self:_BindMulticast(Target.OnUnhovered, self._OnNativeUnhovered)
  self:_BindMulticast(Target.OnRightClicked, self._OnRightClicked)
  self:_BindMulticast(Target.OnRightPressed, self._OnRightPressed)
  self:_BindMulticast(Target.OnRightReleased, self._OnRightReleased)
  self:_BindMulticast(Target.OnClicked_ForAnim, self._OnAnimClicked)
  self:_BindMulticast(Target.OnPressed_ForAnim, self._OnAnimPressed)
  self:_BindMulticast(Target.OnReleased_ForAnim, self._OnAnimReleased)
  self:_BindMulticast(Target.OnHovered_ForAnim, self._OnAnimHovered)
  self:_BindMulticast(Target.OnUnhovered_ForAnim, self._OnAnimUnhovered)
  self:_BindControlButton("Button_EnableInteraction", self._OnEnableInteractionClicked)
  self:_BindControlButton("Button_DisableInteraction", self._OnDisableInteractionClicked)
  self:_BindControlButton("Button_ClearLog", self._OnClearLogClicked)
end

function c_UMG_SPButtonTest_Main:_BindControlButton(WidgetName, Callback)
  local Button = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil == Button then
    _SP.Logger.LogWarn(string.format("%s %s was not found", LOG_PREFIX, WidgetName))
    return
  end
  self:_BindMulticast(Button.OnClicked, Callback)
end

function c_UMG_SPButtonTest_Main:_BindMulticast(Delegate, Callback)
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Delegate, self, Callback))
end

function c_UMG_SPButtonTest_Main:_UnbindDelegates()
  for _, DelegateHandle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateHandle)
  end
  self.DelegateHandles = {}
end

function c_UMG_SPButtonTest_Main:_AddDelegateHandle(DelegateHandle)
  if nil ~= DelegateHandle then
    self.DelegateHandles[#self.DelegateHandles + 1] = DelegateHandle
  end
end

function c_UMG_SPButtonTest_Main:_RefreshAllText()
  self:_SetText("Text_InteractionState", string.format("INTERACTION  %s    INPUT  Hovered %s  |  Pressed %s", self.bInteractionEnabled and "ENABLED" or "NATIVE CLICK ONLY", _boolText(self.bHovered), _boolText(self.bPressed)))
  self:_SetText("Text_NativeCounts", string.format("NATIVE   Clicked %d  |  Pressed %d  |  Released %d  |  Hovered %d  |  Unhovered %d", self.Stats.NativeClicked, self.Stats.NativePressed, self.Stats.NativeReleased, self.Stats.NativeHovered, self.Stats.NativeUnhovered))
  self:_SetText("Text_RightCounts", string.format("RIGHT    Clicked %d  |  Pressed %d  |  Released %d", self.Stats.RightClicked, self.Stats.RightPressed, self.Stats.RightReleased))
  self:_SetText("Text_AnimCounts", string.format("FOR ANIM Clicked %d  |  Pressed %d  |  Released %d  |  Hovered %d  |  Unhovered %d", self.Stats.AnimClicked, self.Stats.AnimPressed, self.Stats.AnimReleased, self.Stats.AnimHovered, self.Stats.AnimUnhovered))
  self:_SetText("Text_LatestEvent", "LATEST  " .. self.LatestEvent)
  if 0 == #self.EventLog then
    self:_SetText("Text_EventLog", [[
EVENT LOG
No events yet.]])
  else
    self:_SetText("Text_EventLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_SPButtonTest_Main:_AppendLog(EventLabel)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %-24s mode=%s", self.EventSequence, EventLabel, self.bInteractionEnabled and "enabled" or "native-click-only")
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestEvent = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_SPButtonTest_Main:_RecordEvent(StatName, EventLabel)
  self.Stats[StatName] = self.Stats[StatName] + 1
  self:_AppendLog(EventLabel)
end

function c_UMG_SPButtonTest_Main:_SetInteractionEnabled(bEnabled)
  local Target = self:_GetTargetButton()
  if nil == Target then
    return
  end
  if bEnabled then
    Target:SetEnableInteraction(true)
    self.bInteractionEnabled = true
  else
    self.bInteractionEnabled = false
    Target:SetEnableInteraction(false)
  end
  self:_AppendLog(bEnabled and "MODE ENABLED" or "MODE NATIVE CLICK ONLY")
end

function c_UMG_SPButtonTest_Main:_OnNativeClicked(DelegateID)
  self:_RecordEvent("NativeClicked", "NATIVE CLICKED")
end

function c_UMG_SPButtonTest_Main:_OnNativePressed(DelegateID)
  self:_RecordEvent("NativePressed", "NATIVE PRESSED")
end

function c_UMG_SPButtonTest_Main:_OnNativeReleased(DelegateID)
  self:_RecordEvent("NativeReleased", "NATIVE RELEASED")
end

function c_UMG_SPButtonTest_Main:_OnNativeHovered(DelegateID)
  self:_RecordEvent("NativeHovered", "NATIVE HOVERED")
end

function c_UMG_SPButtonTest_Main:_OnNativeUnhovered(DelegateID)
  self:_RecordEvent("NativeUnhovered", "NATIVE UNHOVERED")
end

function c_UMG_SPButtonTest_Main:_OnRightClicked(DelegateID)
  self:_RecordEvent("RightClicked", "RIGHT CLICKED")
end

function c_UMG_SPButtonTest_Main:_OnRightPressed(DelegateID)
  self:_RecordEvent("RightPressed", "RIGHT PRESSED")
end

function c_UMG_SPButtonTest_Main:_OnRightReleased(DelegateID)
  self:_RecordEvent("RightReleased", "RIGHT RELEASED")
end

function c_UMG_SPButtonTest_Main:_OnAnimClicked(DelegateID)
  self:_RecordEvent("AnimClicked", "FOR ANIM CLICKED")
end

function c_UMG_SPButtonTest_Main:_OnAnimPressed(DelegateID)
  self.bPressed = true
  self:_RecordEvent("AnimPressed", "FOR ANIM PRESSED")
end

function c_UMG_SPButtonTest_Main:_OnAnimReleased(DelegateID)
  self.bPressed = false
  self:_RecordEvent("AnimReleased", "FOR ANIM RELEASED")
end

function c_UMG_SPButtonTest_Main:_OnAnimHovered(DelegateID)
  self.bHovered = true
  self:_RecordEvent("AnimHovered", "FOR ANIM HOVERED")
end

function c_UMG_SPButtonTest_Main:_OnAnimUnhovered(DelegateID)
  self.bHovered = false
  self:_RecordEvent("AnimUnhovered", "FOR ANIM UNHOVERED")
end

function c_UMG_SPButtonTest_Main:_OnEnableInteractionClicked(DelegateID)
  self:_SetInteractionEnabled(true)
end

function c_UMG_SPButtonTest_Main:_OnDisableInteractionClicked(DelegateID)
  self:_SetInteractionEnabled(false)
end

function c_UMG_SPButtonTest_Main:_OnClearLogClicked(DelegateID)
  self:_ResetEventHistory()
  self.LatestEvent = "Event log cleared"
  self:_RefreshAllText()
end

return c_UMG_SPButtonTest_Main
