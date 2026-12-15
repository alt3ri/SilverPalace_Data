local c_UMG_FontLocalizationTest_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FontLocalizationTest_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_ClearLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ClearLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ClearLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ClearLog_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ClearLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ToggleDebugHUD_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ToggleDebugHUD_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ToggleDebugHUD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ToggleDebugHUD_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ToggleDebugHUD_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_TestInvalidConfig_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_TestInvalidConfig_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_TestInvalidConfig_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_TestInvalidConfig_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_TestInvalidConfig_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunAllProfiles_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunAllProfiles_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunAllProfiles_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunAllProfiles_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunAllProfiles_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ReloadProfile_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ReloadProfile_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ReloadProfile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ReloadProfile_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ReloadProfile_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_ApplyLanguage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_ApplyLanguage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_ApplyLanguage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_ApplyLanguage_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_ApplyLanguage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_NextLanguage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_NextLanguage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_NextLanguage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_NextLanguage_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_NextLanguage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_PreviousLanguage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_PreviousLanguage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_PreviousLanguage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_PreviousLanguage_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_PreviousLanguage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EventLog_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EventLog_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EventLog_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EventLog_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EventLog_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Counts_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Counts_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Counts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Counts_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Counts_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Counts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TestSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_TestSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_TestSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_TestSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_TestSummary_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_TestSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LatestResult_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_LatestResult_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_LatestResult_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LatestResult_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestResult_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_LatestResult_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_LatestResult_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ActiveProfile_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ActiveProfile_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ActiveProfile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ActiveProfile_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ActiveProfile_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ActiveProfile_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ActiveProfile_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SelectedLanguage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SelectedLanguage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SelectedLanguage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SelectedLanguage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SelectedLanguage_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SelectedLanguage_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SelectedLanguage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NumericPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_NumericPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_NumericPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NumericPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NumericPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_NumericPreview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_NumericPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ArtPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_ArtPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_ArtPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ArtPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ArtPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_ArtPreview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_ArtPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_MixedPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichText_MixedPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichText_MixedPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_MixedPreview_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichText_MixedPreview_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichText_MixedPreview_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichText_MixedPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichText_MixedPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichText_MixedPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_KeepLocalPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_KeepLocalPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_KeepLocalPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_KeepLocalPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_KeepLocalPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_KeepLocalPreview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_KeepLocalPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SerifPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_SerifPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SerifPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SerifPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SerifPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SerifPreview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SerifPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_DefaultPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_DefaultPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_DefaultPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_DefaultPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_DefaultPreview_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_DefaultPreview_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_DefaultPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_MixedPreview_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_MixedPreview_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_MixedPreview_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_MixedPreview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_MixedPreview_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_MixedPreview_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_MixedPreview_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SerifPreview_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SerifPreview_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_SerifPreview_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SerifPreview_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SerifPreview_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_SerifPreview_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_SerifPreview_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_RunFontPerformance_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_RunFontPerformance_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_RunFontPerformance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_RunFontPerformance_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_RunFontPerformance_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ClearLog_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ToggleDebugHUD_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_TestInvalidConfig_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunAllProfiles_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ReloadProfile_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_ApplyLanguage_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_NextLanguage_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnUnhovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_PreviousLanguage_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_RichText_MixedPreview_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_RichText_MixedPreview_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_EditableText_MixedPreview_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_EditableText_MixedPreview_OnTextChanged Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_EditableText_MixedPreview_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_EditableText_MixedPreview_OnTextCommitted Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnClicked()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnClicked Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnPressed()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnPressed Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnReleased()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnReleased Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnHovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnHovered Please override this function on Controller")
end

function c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_FontLocalizationTest_Main_Base:BindEvent_Button_RunFontPerformance_OnUnhovered Please override this function on Controller")
end

return c_UMG_FontLocalizationTest_Main_Base
