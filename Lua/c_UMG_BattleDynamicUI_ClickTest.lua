local c_UMG_BattleDynamicUI_ClickTest = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleDynamicUI/Controller/c_UMG_BattleDynamicUI_Base")

function c_UMG_BattleDynamicUI_ClickTest:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Clicked_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Clicked_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Clicked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Clicked_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Clicked_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPProgressBar_Timer_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Timer_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPProgressBar_Timer_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    SPProgressBar_Timer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPProgressBar_Timer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Timer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPProgressBar_Timer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_BattleDynamicUI_ClickTest:OnUnInitialize()
end

function c_UMG_BattleDynamicUI_ClickTest:OnShow()
  if self.bShowTimeLimitUI == true then
    self.WidgetBinding.SPProgressBar_Timer_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.SPProgressBar_Timer_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_BattleDynamicUI_ClickTest:TickSetTimerProgress()
  c_UMG_BattleDynamicUI_ClickTest.Super.TickSetTimerProgress(self)
  self.WidgetBinding.SPProgressBar_Timer_Percent = self.TimePercent
end

function c_UMG_BattleDynamicUI_ClickTest:OnHidden()
end

function c_UMG_BattleDynamicUI_ClickTest:BindEvent_Button_Clicked_OnClicked()
  if self.InputSystem and #self.InputKeys > 0 then
    self.InputSystem:SimulateLogicKeyInput(self.InputKeys[1], 0, 0, false)
  end
end

return c_UMG_BattleDynamicUI_ClickTest
