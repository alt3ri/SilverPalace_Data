local c_UMG_Scenario_QTE_Pure = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_QTE_Pure:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:OnInitialize")
  self.GeneratedVMBindInfo_ReadOnly = {}
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.IsOpen = false
end

function c_UMG_Scenario_QTE_Pure:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:OnUnInitialize")
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  self.IsOpen = false
end

function c_UMG_Scenario_QTE_Pure:OnShow()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    self.LK_Mouse0_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.DramaState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Click, self, self.OnMouse0Click)
  end
end

function c_UMG_Scenario_QTE_Pure:OnHidden()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Mouse0_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Mouse0_Handle)
    self.LK_Mouse0_Handle = nil
  end
end

function c_UMG_Scenario_QTE_Pure:OnMouse0Click()
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if not ScenarioUISys or ScenarioUISys:GetLastMouseCursorState() then
    return
  end
  self:BindEvent_Btn_Confirm_OnClicked()
end

function c_UMG_Scenario_QTE_Pure:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:OnOpenScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IsOpen = true
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
  end
end

function c_UMG_Scenario_QTE_Pure:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:CloseScenarioWidget")
  self.ParentSubModule.SubSystems.ScenarioUISys:ResetQTEStateOnScenarioEnd()
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_QTE_Pure:BindEvent_Btn_Confirm_OnClicked()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:BindEvent_Btn_Confirm_OnClicked")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    self.IsOpen = false
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
  end
end

function c_UMG_Scenario_QTE_Pure:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if not self.WidgetBP:IsVisible() then
    return false
  end
  if (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F) and IsPressed then
    self:BindEvent_Btn_Confirm_OnClicked()
    return true
  end
  return true
end

function c_UMG_Scenario_QTE_Pure:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_QTE_Pure:OnQTESkip")
  if self.WidgetBP and self.WidgetBP:IsValid() and self.IsOpen then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd()
  end
end

return c_UMG_Scenario_QTE_Pure
