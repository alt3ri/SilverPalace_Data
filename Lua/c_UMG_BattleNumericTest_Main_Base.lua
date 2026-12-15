local c_UMG_BattleNumericTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleNumericTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Interval_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Interval_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Interval_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Interval_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Interval_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Seed_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Seed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Seed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Seed_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Seed_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_BurstCount_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_BurstCount_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_BurstCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_BurstCount_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_BurstCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Whitelist_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Whitelist_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Whitelist_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Whitelist_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Whitelist_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_NumberMode_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_NumberMode_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_NumberMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_NumberMode_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_NumberMode_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Distribution_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Distribution_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Distribution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Distribution_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Distribution_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Mode_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Mode_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Mode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Mode_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Mode_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BattleNumericWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    BattleNumericWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BattleNumericWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BattleNumericWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Log_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Log_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Log_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Log_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Log_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Log_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Log_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Last_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Last_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Last_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Last_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Last_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Last_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Last_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Stats_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Stats_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Stats_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Stats_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Stats_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Stats_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Stats_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NumberConfig_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NumberConfig_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NumberConfig_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NumberConfig_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NumberConfig_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NumberConfig_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NumberConfig_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Distribution_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Distribution_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Distribution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Distribution_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Distribution_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Distribution_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Distribution_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Mode_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Mode_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Mode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Mode_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Mode_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Mode_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Mode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Clear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Clear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Clear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Clear_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Clear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Burst_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Burst_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Burst_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Burst_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Burst_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_StopContinuous_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_StopContinuous_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_StopContinuous_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_StopContinuous_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_StopContinuous_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_StartContinuous_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_StartContinuous_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_StartContinuous_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_StartContinuous_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_StartContinuous_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Subtitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Subtitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Subtitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Subtitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Range_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Range_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Range_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Range_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Range_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Spread_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Spread_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Spread_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Spread_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Spread_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ContinuousCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ContinuousCount_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ContinuousCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ContinuousCount_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ContinuousCount_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Interval_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Seed_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_BurstCount_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Whitelist_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_NumberMode_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Distribution_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Mode_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Clear_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Burst_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StopContinuous_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_StartContinuous_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Range_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_Spread_OnUnhovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnClicked Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnPressed Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnReleased Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnHovered Please override this function on Controller")
end

function c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BattleNumericTest_Main_Base:BindEvent_Button_ContinuousCount_OnUnhovered Please override this function on Controller")
end

return c_UMG_BattleNumericTest_Main_Base
