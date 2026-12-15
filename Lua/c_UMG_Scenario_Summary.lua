local c_UMG_Scenario_Summary = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function BoolToString(Value)
  return true == Value and "true" or "false"
end

local function GetTextLength(Value)
  return #tostring(Value or "")
end

function c_UMG_Scenario_Summary:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextSummaryTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextSummaryContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skip_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log("c_UMG_Scenario_Summary:OnInitialize")
end

function c_UMG_Scenario_Summary:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Summary:OnUnInitialize")
end

function c_UMG_Scenario_Summary:Init(args)
  _SP.Logger.Log("c_UMG_Scenario_Summary:Init")
  self.SwitcherHandle = args.SwitcherHandle
  local params = {}
  if self.SwitcherHandle then
    params = args.ActiveParams.CommonDialog
  else
    params = args
  end
  self.confirmCallBack = params.confirmCallBack
  self.cancelCallBack = params.cancelCallBack
  self.luaObject = params.luaObject
  self.dates = params.dates or {}
  local TitleStr = params.title or ""
  local ContentStr = params.content or ""
  self.bSummaryClosing = false
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:Init Detail - HasSwitcherHandle = %s, TitleLength = %d, ContentLength = %d", BoolToString(self.SwitcherHandle ~= nil), GetTextLength(TitleStr), GetTextLength(ContentStr)))
  self:SetWidgetLuaBindingValue("TextSummaryTitle", TitleStr)
  self:SetWidgetLuaBindingValue("TextSummaryContent", ContentStr)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self.CancelDescId = args.CancelDescId or SubModuleConfig.Summary_CancelDescId
  self.ConfirmDescId = args.ConfirmDescId or SubModuleConfig.Summary_ConfirmDescId
  self:UpdateButtonText()
  self.CloseType = -1
end

function c_UMG_Scenario_Summary:BindEvent_Btn_Continue_New_ButtonClickedEvent()
  if self.bSummaryClosing then
    return
  end
  _SP.Logger.Log("c_UMG_Scenario_Summary:BindEvent_Btn_Continue_New_ButtonClickedEvent - Enter")
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:BindEvent_Btn_Continue_New_ButtonClickedEvent - bIsShow = %s, bSummaryClosing = %s", BoolToString(self.bIsShow), BoolToString(self.bSummaryClosing)))
  self.CloseType = 1
  self.bSummaryClosing = true
  if self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys:OnContinueCurScenarioClick()
  end
  self:ClosePopup()
end

function c_UMG_Scenario_Summary:BindEvent_Btn_Skip_New_ButtonClickedEvent()
  if self.bSummaryClosing then
    return
  end
  _SP.Logger.Log("c_UMG_Scenario_Summary:BindEvent_Btn_Skip_New_ButtonClickedEvent - Enter")
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:BindEvent_Btn_Skip_New_ButtonClickedEvent - bIsShow = %s, bSummaryClosing = %s", BoolToString(self.bIsShow), BoolToString(self.bSummaryClosing)))
  self.CloseType = 2
  self.bSummaryClosing = true
  self:ClosePopup()
end

function c_UMG_Scenario_Summary:ClosePopup()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:ClosePopup - CloseType = %s, HasSwitcherHandle = %s, bIsShow = %s, CurrentInAnimationPlayState = %s", tostring(self.CloseType), BoolToString(self.SwitcherHandle ~= nil), BoolToString(self.bIsShow), tostring(self.CurrentInAnimationPlayState)))
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Scenario_Summary:OnShow()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:OnShow - bIsShow = %s, CurrentInAnimationPlayState = %s", BoolToString(self.bIsShow), tostring(self.CurrentInAnimationPlayState)))
  self.bClose = false
  self.bSummaryClosing = false
  self:ResetButtonState(true)
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:NotifySummaryPopupStateChanged(true)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  if ScenarioUISys then
    ScenarioUISys:UpdateMouseCursorState("ScenarioSummary", true, true)
  end
end

function c_UMG_Scenario_Summary:OnHidden()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:OnHidden - CloseType = %s, HasConfirmCallBack = %s, HasCancelCallBack = %s", tostring(self.CloseType), BoolToString(self.confirmCallBack ~= nil), BoolToString(nil ~= self.cancelCallBack)))
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:NotifySummaryPopupStateChanged(false)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if ScenarioUISys then
    ScenarioUISys:UpdateMouseCursorState("ScenarioSummary", false, false)
    if ScenarioUISys:GetLastMouseCursorState() == true then
      ScenarioUISys:RestartMouseCursorHideCountdown()
    end
  end
  self:ResetButtonState(false)
  if 2 == self.CloseType then
    if self.confirmCallBack then
      self.confirmCallBack(self.luaObject, self.dates)
    end
  elseif self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
end

function c_UMG_Scenario_Summary:OnHide_ControllerBase()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:OnHide_ControllerBase - bIsShow = %s, CurrentInAnimationPlayState = %s, bNeedPlayCommonOutAnimation = %s", BoolToString(self.bIsShow), tostring(self.CurrentInAnimationPlayState), BoolToString(self.bNeedPlayCommonOutAnimation)))
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bSummaryClosing = true
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey)
    self:OnHidden()
    self:CallSubControllerFunction("OnHide_ControllerBase")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    self:StopAnimation("Common_Loop")
    if nil ~= Wap then
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_Loop")
    end
    self.CurrentInAnimationPlayState = "None"
    if self.bNeedPlayCommonOutAnimation then
      _SP.Logger.Log("c_UMG_Scenario_Summary:OnHide_ControllerBase - Play Common_Out")
      self:PlayCommonStateAnimation("Common_Out")
    else
      _SP.Logger.Log("c_UMG_Scenario_Summary:OnHide_ControllerBase - Skip Common_Out and call Common_Out_OnAnimationEnd")
      self:Common_Out_OnAnimationEnd()
    end
  else
    _SP.Logger.Log("c_UMG_Scenario_Summary:OnHide_ControllerBase - Skip hide because widget is already hidden")
  end
end

function c_UMG_Scenario_Summary:Common_In_OnAnimationEnd()
  _SP.Logger.Log(string.format("c_UMG_Scenario_Summary:Common_In_OnAnimationEnd - bIsShow = %s, bSummaryClosing = %s, CurrentInAnimationPlayState = %s", BoolToString(self.bIsShow), BoolToString(self.bSummaryClosing), tostring(self.CurrentInAnimationPlayState)))
  if self.bSummaryClosing == true or self.bIsShow ~= true then
    _SP.Logger.Log("c_UMG_Scenario_Summary:Common_In_OnAnimationEnd - Ignore because summary is closing")
    return
  end
  self.Super.Super.Common_In_OnAnimationEnd(self)
end

function c_UMG_Scenario_Summary:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if true == IsPressed then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:BindEvent_Btn_Skip_New_ButtonClickedEvent()
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:BindEvent_Btn_Continue_New_ButtonClickedEvent()
    end
    return true
  end
  return true
end

function c_UMG_Scenario_Summary:ResetButtonState(bEnableInteraction)
  _SP.Logger.Log("c_UMG_Scenario_Summary:ResetButtonState")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    if self.WidgetBP.Btn_Continue_New and self.WidgetBP.Btn_Continue_New:IsValid() then
      _SP.Logger.Log("c_UMG_Scenario_Summary:ResetButtonState - reset Btn_Continue_New")
      local Button = self.WidgetBP.Btn_Continue_New
      if Button then
        if Button.Btn_ClickArea then
          Button.Btn_ClickArea:SetEnableInteraction(bEnableInteraction)
        end
        if Button.Pressed then
          Button:StopAnimation(Button.Pressed)
        end
        local Panel = Button:GetWidgetFromName("Panel_Btn")
        if Panel then
          Panel:SetRenderOpacity(1)
        end
      end
    end
    if self.WidgetBP.Btn_Skip_New and self.WidgetBP.Btn_Skip_New:IsValid() then
      _SP.Logger.Log("c_UMG_Scenario_Summary:ResetButtonState - reset Btn_Skip_New")
      local Button = self.WidgetBP.Btn_Skip_New
      if Button then
        if Button.Btn_ClickArea then
          Button.Btn_ClickArea:SetEnableInteraction(bEnableInteraction)
        end
        if Button.Pressed then
          Button:StopAnimation(Button.Pressed)
        end
        local Panel = Button:GetWidgetFromName("Panel_Btn")
        if Panel then
          Panel:SetRenderOpacity(1)
        end
      end
    end
  end
end

function c_UMG_Scenario_Summary:UpdateButtonText()
  if self.WidgetBP.Btn_Continue_New and self.WidgetBP.Btn_Skip_New then
    local ContinueContext = "<img id=\"Gamepad_FaceButton_Right\"/>"
    local SkipContext = "<img id=\"Gamepad_FaceButton_Bottom\"/>"
    self.WidgetBP.Btn_Continue_New.Key_Console:WBPSetText(ContinueContext)
    self.WidgetBP.Btn_Skip_New.Key_Console:WBPSetText(SkipContext)
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Continue_New_Text_Info_Text", self.CancelDescId)
  self:SetWidgetLuaBindingLocalizedText("Btn_Skip_New_Text_Info_Text", self.ConfirmDescId)
end

function c_UMG_Scenario_Summary:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
  else
  end
end

return c_UMG_Scenario_Summary
