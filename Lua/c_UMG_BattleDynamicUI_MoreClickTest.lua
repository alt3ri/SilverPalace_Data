local c_UMG_BattleDynamicUI_MoreClickTest = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleDynamicUI/Controller/c_UMG_BattleDynamicUI_Base")

function c_UMG_BattleDynamicUI_MoreClickTest:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Clicked_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Clicked_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Clicked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Clicked_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Clicked_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPProgressBar_Run_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Run_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPProgressBar_Run_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    SPProgressBar_Run_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPProgressBar_Run_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Run_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPProgressBar_Run_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPProgressBar_Timer_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Timer_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPProgressBar_Timer_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    SPProgressBar_Timer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPProgressBar_Timer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPProgressBar_Timer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPProgressBar_Timer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_BattleDynamicUI_MoreClickTest:BindEvent_Button_Clicked_OnClicked()
  if self.InputSystem and #self.InputKeys > 0 then
    self.InputSystem:SimulateLogicKeyInput(self.InputKeys[1], 0, 0, false)
  end
end

function c_UMG_BattleDynamicUI_MoreClickTest:TickSetTimerProgress()
  c_UMG_BattleDynamicUI_MoreClickTest.Super.TickSetTimerProgress(self)
  self.WidgetBinding.SPProgressBar_Timer_Percent = self.TimePercent
  self.WidgetBinding.SPProgressBar_Run_Percent = self.ProgerssPercent
end

function c_UMG_BattleDynamicUI_MoreClickTest:OnUnInitialize()
end

function c_UMG_BattleDynamicUI_MoreClickTest:OnShow()
  if self.bShowProgressUI == true then
    self.WidgetBinding.SPProgressBar_Run_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.SPProgressBar_Run_Visibility = UE.ESlateVisibility.Collapsed
  end
  if true == self.bShowTimeLimitUI then
    self.WidgetBinding.SPProgressBar_Timer_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.SPProgressBar_Timer_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.WidgetBinding.SPProgressBar_Timer_Percent = 0
  self.WidgetBinding.SPProgressBar_Run_Percent = 0
end

function c_UMG_BattleDynamicUI_MoreClickTest:OnHidden()
end

return c_UMG_BattleDynamicUI_MoreClickTest
