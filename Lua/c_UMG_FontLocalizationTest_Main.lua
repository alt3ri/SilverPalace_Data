local c_UMG_FontLocalizationTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FontLocalizationTest/ControllerBase/c_UMG_FontLocalizationTest_Main_Base")
local LOG_PREFIX = "[FontLocalizationTest]"
local MOUSE_OWNER = "FontLocalizationTest"
local MAX_LOG_LINES = 10
local INVALID_LANGUAGE_CODES = {
  "",
  "c_ar",
  "c_font_test_missing"
}
local LANGUAGE_CODES = {
  "c_en",
  "c_de",
  "c_es",
  "c_fr",
  "c_id",
  "c_ja",
  "c_ko",
  "c_pt",
  "c_ru",
  "c_th",
  "c_vi",
  "c_zh",
  "c_zhhk",
  "c_zhtw"
}
local MIXED_SAMPLE = table.concat({
  "Latin  English  Fran\195\167ais  Deutsch  Espa\195\177ol  Portugu\195\170s  Indonesia  Ti\225\186\191ng Vi\225\187\135t",
  "Cyrillic  \208\160\209\131\209\129\209\129\208\186\208\184\208\185   Thai  \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162   Kana  \230\151\165\230\156\172\232\170\158   Hangul  \237\149\156\234\181\173\236\150\180",
  "Han  \231\174\128\228\189\147\228\184\173\230\150\135  \231\185\129\233\171\148\228\184\173\230\150\135   Symbols  0123456789  !?()[]+-/%"
}, "\n")
local NUMERIC_SAMPLE = table.concat({
  "ASCII 0123456789  Fullwidth \239\188\144\239\188\145\239\188\146\239\188\147\239\188\148\239\188\149\239\188\150\239\188\151\239\188\152\239\188\153  Arabic \217\160\217\161\217\162\217\163\217\164\217\165\217\166\217\167\217\168\217\169  \219\176\219\177\219\178\219\179\219\180\219\181\219\182\219\183\219\184\219\185",
  "Thai \224\185\144\224\185\145\224\185\146\224\185\147\224\185\148\224\185\149\224\185\150\224\185\151\224\185\152\224\185\153  Currency $ \194\162 \194\163 \194\165 \226\130\172 \226\130\189  Math \194\177 \195\151 \195\183 \226\136\146 \226\136\158 \226\137\160 \226\137\164 \226\137\165  Fraction \194\189 \194\190",
  "Fallback letters ABC \208\160\209\131\209\129\209\129\208\186\208\184\208\185 \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162"
}, "\n")
local RICH_TEXT_SAMPLE = table.concat({
  "RICH TEXT DATA TABLE",
  "<Default>Default row: ABC \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 123</>",
  "<S_White22>Inherited row: ABC \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 123</>",
  "<N_Yellow24>Numeric row: ABC \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 0123456789 \226\130\172 \194\177</>",
  "<_3DS_Highlight24>Art row: ABC \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 0123456789</>"
}, "\n")

local function _prepareResultName(Result)
  if Result == UE.ESPFontPrepareResult.Ready then
    return "Ready"
  elseif Result == UE.ESPFontPrepareResult.InvalidConfig then
    return "InvalidConfig"
  elseif Result == UE.ESPFontPrepareResult.LoadFailed then
    return "LoadFailed"
  end
  return tostring(Result)
end

function c_UMG_FontLocalizationTest_Main:OnInitialize()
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
  self.DelegateHandles = {}
  self.bDebugHUDEnabled = false
  self.bOriginalProfileRestored = true
  self.OriginalLanguageCode = ""
  self.SelectedLanguageIndex = 1
  self:_ResetHistory()
end

function c_UMG_FontLocalizationTest_Main:OnUnInitialize()
  self:_StopFontPerformanceTest()
  self:_UnbindDelegates()
  self:_DisableDebugHUD()
  self:_RestoreOriginalProfile()
  _SP.SPUtil.ShowMouseCursor(false, MOUSE_OWNER)
end

function c_UMG_FontLocalizationTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, MOUSE_OWNER)
  self:_ResetHistory()
  self:_CaptureOriginalProfile()
  self:_BindDelegates()
  self:_ResetPreviewText()
  self:_RefreshAllText()
end

function c_UMG_FontLocalizationTest_Main:OnHidden()
  self:_StopFontPerformanceTest()
  self:_UnbindDelegates()
  self:_DisableDebugHUD()
  self:_RestoreOriginalProfile()
  _SP.SPUtil.ShowMouseCursor(false, MOUSE_OWNER)
end

function c_UMG_FontLocalizationTest_Main:_GetFontManager()
  return _SP.UIManager and _SP.UIManager.UIManager and _SP.UIManager.UIManager.FontManager or nil
end

function c_UMG_FontLocalizationTest_Main:_GetFontPerformanceTestSystem()
  if self.ParentSubModule == nil then
    return nil
  end
  return self.ParentSubModule:GetSubModuleSystem("FontLocalizationTestSystem")
end

function c_UMG_FontLocalizationTest_Main:_StopFontPerformanceTest()
  local TestSystem = self:_GetFontPerformanceTestSystem()
  if nil ~= TestSystem and nil ~= TestSystem.IsAutoRunning and TestSystem:IsAutoRunning() then
    TestSystem:StopAuto()
  end
end

function c_UMG_FontLocalizationTest_Main:OnFontPerformanceStatus(Status)
  self.TestSummary = tostring(Status)
  self.LatestResult = "PERF " .. tostring(Status)
  self:_RefreshAllText()
end

function c_UMG_FontLocalizationTest_Main:_SetText(WidgetName, Text)
  local Widget = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil ~= Widget then
    Widget:SetText(Text)
  end
end

function c_UMG_FontLocalizationTest_Main:_ResetHistory()
  self.EventSequence = 0
  self.EventLog = {}
  self.LatestResult = "Waiting"
  self.TestSummary = "No sweep has been run"
  self.Stats = {
    Apply = 0,
    Reload = 0,
    Sweep = 0,
    Invalid = 0,
    Performance = 0,
    Assertions = 0,
    Passed = 0,
    Failed = 0
  }
  self.CurrentFailures = {}
end

function c_UMG_FontLocalizationTest_Main:_ResetPreviewText()
  self:_SetText("Text_DefaultPreview", "DEFAULT\n" .. MIXED_SAMPLE)
  self:_SetText("Text_SerifPreview", "SERIF\n" .. MIXED_SAMPLE)
  self:_SetText("Text_SerifPreview_1", "SERIF SECOND\n" .. MIXED_SAMPLE)
  self:_SetText("Text_ArtPreview", "ART\n" .. MIXED_SAMPLE)
  self:_SetText("Text_NumericPreview", "NUMERIC\n" .. NUMERIC_SAMPLE)
  self:_SetText("RichText_MixedPreview", RICH_TEXT_SAMPLE)
  self:_SetText("EditableText_MixedPreview", "English  \208\160\209\131\209\129\209\129\208\186\208\184\208\185  \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162  \230\151\165\230\156\172\232\170\158  \237\149\156\234\181\173\236\150\180  \231\174\128\228\189\147\228\184\173\230\150\135  \231\185\129\233\171\148\228\184\173\230\150\135  0123456789")
  self:_SetText("Text_KeepLocalPreview", "KEEP LOCAL FONT  /  ABC abc 0123456789  \230\151\165\230\156\172\232\170\158  \228\184\173\230\150\135")
end

function c_UMG_FontLocalizationTest_Main:_FindLanguageIndex(LanguageCode)
  for Index, Code in ipairs(LANGUAGE_CODES) do
    if Code == LanguageCode then
      return Index
    end
  end
  return 1
end

function c_UMG_FontLocalizationTest_Main:_CaptureOriginalProfile()
  if not self.bOriginalProfileRestored then
    return
  end
  local FontManager = self:_GetFontManager()
  self.OriginalLanguageCode = FontManager and tostring(FontManager:GetActiveLanguageCode()) or ""
  self.SelectedLanguageIndex = self:_FindLanguageIndex(self.OriginalLanguageCode)
  self.bOriginalProfileRestored = self.OriginalLanguageCode == ""
end

function c_UMG_FontLocalizationTest_Main:_RestoreOriginalProfile()
  if self.bOriginalProfileRestored then
    return
  end
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    return
  end
  if self.OriginalLanguageCode == "" or tostring(FontManager:GetActiveLanguageCode()) == self.OriginalLanguageCode then
    self.bOriginalProfileRestored = true
    return
  end
  local Result = FontManager:PrepareLanguageResources(self.OriginalLanguageCode)
  if Result == UE.ESPFontPrepareResult.Ready and FontManager:ActivatePreparedLanguage(self.OriginalLanguageCode) then
    self.bOriginalProfileRestored = true
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " restored " .. self.OriginalLanguageCode)
  else
    FontManager:DiscardPreparedLanguage()
    _SP.Logger.LogWarn(LOG_PREFIX .. " failed to restore " .. self.OriginalLanguageCode)
  end
end

function c_UMG_FontLocalizationTest_Main:_AddDelegateHandle(DelegateHandle)
  if nil ~= DelegateHandle then
    self.DelegateHandles[#self.DelegateHandles + 1] = DelegateHandle
  end
end

function c_UMG_FontLocalizationTest_Main:_BindButton(WidgetName, Callback)
  local Button = self.WidgetBP and self.WidgetBP[WidgetName]
  if nil == Button then
    _SP.Logger.LogWarn(LOG_PREFIX .. " missing button " .. WidgetName)
    return
  end
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, Callback))
end

function c_UMG_FontLocalizationTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  self:_BindButton("Button_PreviousLanguage", self._OnPreviousLanguageClicked)
  self:_BindButton("Button_NextLanguage", self._OnNextLanguageClicked)
  self:_BindButton("Button_ApplyLanguage", self._OnApplyLanguageClicked)
  self:_BindButton("Button_ReloadProfile", self._OnReloadProfileClicked)
  self:_BindButton("Button_RunAllProfiles", self._OnRunAllProfilesClicked)
  self:_BindButton("Button_RunFontPerformance", self._OnRunFontPerformanceClicked)
  self:_BindButton("Button_TestInvalidConfig", self._OnTestInvalidConfigClicked)
  self:_BindButton("Button_ToggleDebugHUD", self._OnToggleDebugHUDClicked)
  self:_BindButton("Button_ClearLog", self._OnClearLogClicked)
  if 9 ~= #self.DelegateHandles then
    _SP.Logger.LogWarn(string.format("%s delegate binding incomplete: expected=9 actual=%d", LOG_PREFIX, #self.DelegateHandles))
  end
end

function c_UMG_FontLocalizationTest_Main:_OnRunFontPerformanceClicked(DelegateID)
  local TestSystem = self:_GetFontPerformanceTestSystem()
  if nil == TestSystem then
    self:_RecordEvent("PERF FAIL", "FontLocalizationTestSystem is nil")
    return
  end
  if nil ~= TestSystem.IsAutoRunning and TestSystem:IsAutoRunning() then
    TestSystem:StopAuto()
    self:_RecordEvent("PERF STOP", "baseline restore requested")
    return
  end
  self:_RecordEvent("PERF START", "Trace bookmarks enabled; see Unreal Insights")
  self.Stats.Performance = self.Stats.Performance + 1
  TestSystem:RunAllAuto(self)
end

function c_UMG_FontLocalizationTest_Main:_UnbindDelegates()
  for _, DelegateHandle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateHandle)
  end
  self.DelegateHandles = {}
end

function c_UMG_FontLocalizationTest_Main:_RecordEvent(EventType, Detail)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %-12s %s", self.EventSequence, EventType, Detail or "")
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  self.LatestResult = Line
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
  self:_RefreshAllText()
end

function c_UMG_FontLocalizationTest_Main:_BeginAssertionSuite()
  self.CurrentFailures = {}
  self.SuiteAssertionStart = self.Stats.Assertions
end

function c_UMG_FontLocalizationTest_Main:_GetCurrentSuiteAssertionCount()
  return self.Stats.Assertions - (self.SuiteAssertionStart or 0)
end

function c_UMG_FontLocalizationTest_Main:_Check(Condition, CaseName, Detail)
  self.Stats.Assertions = self.Stats.Assertions + 1
  if Condition then
    self.Stats.Passed = self.Stats.Passed + 1
    return true
  end
  self.Stats.Failed = self.Stats.Failed + 1
  local Failure = CaseName .. (nil ~= Detail and "  " .. tostring(Detail) or "")
  self.CurrentFailures[#self.CurrentFailures + 1] = Failure
  _SP.Logger.LogWarn(LOG_PREFIX .. " ASSERT FAIL  " .. Failure)
  return false
end

function c_UMG_FontLocalizationTest_Main:_TryActivateLanguage(LanguageCode)
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    return {
      Success = false,
      PrepareName = "NoFontManager",
      BeforeLanguage = "",
      AfterLanguage = "",
      BeforeVersion = -1,
      AfterVersion = -1
    }
  end
  local BeforeLanguage = tostring(FontManager:GetActiveLanguageCode())
  local BeforeVersion = tonumber(FontManager:GetFontVersion()) or -1
  local PrepareResult = FontManager:PrepareLanguageResources(LanguageCode)
  local AfterPrepareLanguage = tostring(FontManager:GetActiveLanguageCode())
  local AfterPrepareVersion = tonumber(FontManager:GetFontVersion()) or -1
  local bActivated = false
  if PrepareResult == UE.ESPFontPrepareResult.Ready then
    bActivated = FontManager:ActivatePreparedLanguage(LanguageCode) == true
  else
    FontManager:DiscardPreparedLanguage()
  end
  local AfterLanguage = tostring(FontManager:GetActiveLanguageCode())
  local AfterVersion = tonumber(FontManager:GetFontVersion()) or -1
  local ExpectedVersionDelta = BeforeLanguage == LanguageCode and "" ~= BeforeLanguage and 0 or 1
  local bPrepareIsolated = BeforeLanguage == AfterPrepareLanguage and BeforeVersion == AfterPrepareVersion
  local bVersionCorrect = not bActivated or AfterVersion == BeforeVersion + ExpectedVersionDelta
  local bSuccess = PrepareResult == UE.ESPFontPrepareResult.Ready and bActivated and AfterLanguage == LanguageCode and bPrepareIsolated and bVersionCorrect
  return {
    Success = bSuccess,
    PrepareResult = PrepareResult,
    PrepareName = _prepareResultName(PrepareResult),
    BeforeLanguage = BeforeLanguage,
    AfterPrepareLanguage = AfterPrepareLanguage,
    AfterLanguage = AfterLanguage,
    BeforeVersion = BeforeVersion,
    AfterPrepareVersion = AfterPrepareVersion,
    AfterVersion = AfterVersion,
    PrepareIsolated = bPrepareIsolated,
    VersionCorrect = bVersionCorrect,
    Activated = bActivated
  }
end

function c_UMG_FontLocalizationTest_Main:_RunLanguageCase(LanguageCode)
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Check(false, LanguageCode .. ".Manager", "FontManager is nil")
    return false
  end
  local BeforeLanguage = tostring(FontManager:GetActiveLanguageCode())
  local BeforeVersion = tonumber(FontManager:GetFontVersion()) or -1
  local PrepareResult = FontManager:PrepareLanguageResources(LanguageCode)
  local AfterPrepareLanguage = tostring(FontManager:GetActiveLanguageCode())
  local AfterPrepareVersion = tonumber(FontManager:GetFontVersion()) or -1
  local bPassed = true
  bPassed = self:_Check(PrepareResult == UE.ESPFontPrepareResult.Ready, LanguageCode .. ".Prepare", _prepareResultName(PrepareResult)) and bPassed
  bPassed = self:_Check(BeforeLanguage == AfterPrepareLanguage and BeforeVersion == AfterPrepareVersion, LanguageCode .. ".PrepareIsolation", string.format("active=%s->%s version=%d->%d", BeforeLanguage, AfterPrepareLanguage, BeforeVersion, AfterPrepareVersion)) and bPassed
  if PrepareResult ~= UE.ESPFontPrepareResult.Ready then
    FontManager:DiscardPreparedLanguage()
    return false
  end
  bPassed = (BeforeLanguage == LanguageCode or self:_Check(FontManager:ActivatePreparedLanguage("c_font_test_wrong_activate") ~= true, LanguageCode .. ".RejectWrongActivate")) and bPassed
  local bActivated = FontManager:ActivatePreparedLanguage(LanguageCode) == true
  local AfterLanguage = tostring(FontManager:GetActiveLanguageCode())
  local AfterVersion = tonumber(FontManager:GetFontVersion()) or -1
  local ExpectedDelta = BeforeLanguage == LanguageCode and "" ~= BeforeLanguage and 0 or 1
  bPassed = self:_Check(bActivated, LanguageCode .. ".Activate") and bPassed
  bPassed = self:_Check(AfterLanguage == LanguageCode, LanguageCode .. ".ActiveLanguage", AfterLanguage) and bPassed
  bPassed = self:_Check(AfterVersion == BeforeVersion + ExpectedDelta, LanguageCode .. ".VersionDelta", string.format("expected=%d actual=%d", BeforeVersion + ExpectedDelta, AfterVersion)) and bPassed
  local RepeatBeforeVersion = tonumber(FontManager:GetFontVersion()) or -1
  local RepeatPrepare = FontManager:PrepareLanguageResources(LanguageCode)
  local bRepeatActivate = RepeatPrepare == UE.ESPFontPrepareResult.Ready and FontManager:ActivatePreparedLanguage(LanguageCode) == true
  local RepeatAfterVersion = tonumber(FontManager:GetFontVersion()) or -1
  bPassed = self:_Check(bRepeatActivate, LanguageCode .. ".RepeatActivate", _prepareResultName(RepeatPrepare)) and bPassed
  bPassed = self:_Check(RepeatBeforeVersion == RepeatAfterVersion, LanguageCode .. ".RepeatVersionStable", string.format("%d->%d", RepeatBeforeVersion, RepeatAfterVersion)) and bPassed
  return bPassed
end

function c_UMG_FontLocalizationTest_Main:_RefreshAllText()
  local FontManager = self:_GetFontManager()
  local SelectedCode = LANGUAGE_CODES[self.SelectedLanguageIndex]
  local ActiveCode = FontManager and tostring(FontManager:GetActiveLanguageCode()) or "<none>"
  local FontVersion = FontManager and (tonumber(FontManager:GetFontVersion()) or -1) or -1
  self:_SetText("Text_SelectedLanguage", string.format("SELECTED  %02d / %02d  %s", self.SelectedLanguageIndex, #LANGUAGE_CODES, SelectedCode))
  self:_SetText("Text_ActiveProfile", string.format("ACTIVE  %s   |   FONT VERSION  %d", ActiveCode, FontVersion))
  self:_SetText("Text_LatestResult", "LATEST  " .. self.LatestResult)
  self:_SetText("Text_TestSummary", "SWEEP  " .. self.TestSummary)
  self:_SetText("Text_Counts", string.format("OPS A%d R%d S%d I%d P%d   |   ASSERT %d/%d PASS  %d FAIL", self.Stats.Apply, self.Stats.Reload, self.Stats.Sweep, self.Stats.Invalid, self.Stats.Performance, self.Stats.Passed, self.Stats.Assertions, self.Stats.Failed))
  if 0 == #self.EventLog then
    self:_SetText("Text_EventLog", [[
EVENT LOG
No operations yet.]])
  else
    self:_SetText("Text_EventLog", "EVENT LOG\n" .. table.concat(self.EventLog, "\n"))
  end
end

function c_UMG_FontLocalizationTest_Main:_ChangeSelection(Delta)
  local Count = #LANGUAGE_CODES
  self.SelectedLanguageIndex = (self.SelectedLanguageIndex - 1 + Delta) % Count + 1
  self:_RefreshAllText()
end

function c_UMG_FontLocalizationTest_Main:_OnPreviousLanguageClicked(DelegateID)
  self:_ChangeSelection(-1)
end

function c_UMG_FontLocalizationTest_Main:_OnNextLanguageClicked(DelegateID)
  self:_ChangeSelection(1)
end

function c_UMG_FontLocalizationTest_Main:_OnApplyLanguageClicked(DelegateID)
  self:_BeginAssertionSuite()
  local LanguageCode = LANGUAGE_CODES[self.SelectedLanguageIndex]
  local Result = self:_TryActivateLanguage(LanguageCode)
  self:_Check(Result.PrepareResult == UE.ESPFontPrepareResult.Ready, "Apply.Prepare", Result.PrepareName)
  self:_Check(Result.PrepareIsolated == true, "Apply.PrepareIsolation")
  self:_Check(true == Result.Activated, "Apply.Activate")
  self:_Check(Result.AfterLanguage == LanguageCode, "Apply.ActiveLanguage", Result.AfterLanguage)
  self:_Check(true == Result.VersionCorrect, "Apply.VersionDelta", string.format("%d->%d", Result.BeforeVersion, Result.AfterVersion))
  self.Stats.Apply = self.Stats.Apply + 1
  self:_RecordEvent(Result.Success and "APPLY PASS" or "APPLY FAIL", string.format("%s  %s  v%d->v%d", LanguageCode, Result.PrepareName, Result.BeforeVersion, Result.AfterVersion))
end

function c_UMG_FontLocalizationTest_Main:_OnReloadProfileClicked(DelegateID)
  self:_BeginAssertionSuite()
  local FontManager = self:_GetFontManager()
  local BeforeLanguage = FontManager and tostring(FontManager:GetActiveLanguageCode()) or ""
  local BeforeVersion = FontManager and (tonumber(FontManager:GetFontVersion()) or -1) or -1
  local bSuccess = nil ~= FontManager and FontManager:ReloadActiveLanguageResources() == true
  local AfterLanguage = FontManager and tostring(FontManager:GetActiveLanguageCode()) or ""
  local AfterVersion = FontManager and (tonumber(FontManager:GetFontVersion()) or -1) or -1
  self.Stats.Reload = self.Stats.Reload + 1
  local bPassed = bSuccess and "" ~= BeforeLanguage and BeforeLanguage == AfterLanguage and AfterVersion == BeforeVersion + 1
  self:_Check(bSuccess, "Reload.Success")
  self:_Check("" ~= BeforeLanguage and BeforeLanguage == AfterLanguage, "Reload.ActiveStable", BeforeLanguage .. "->" .. AfterLanguage)
  self:_Check(AfterVersion == BeforeVersion + 1, "Reload.VersionDelta", string.format("%d->%d", BeforeVersion, AfterVersion))
  self:_RecordEvent(bPassed and "RELOAD PASS" or "RELOAD FAIL", string.format("%s  v%d->v%d", AfterLanguage, BeforeVersion, AfterVersion))
end

function c_UMG_FontLocalizationTest_Main:_OnRunAllProfilesClicked(DelegateID)
  self:_BeginAssertionSuite()
  local PassCount = 0
  local FailedLanguages = {}
  for _, LanguageCode in ipairs(LANGUAGE_CODES) do
    if self:_RunLanguageCase(LanguageCode) then
      PassCount = PassCount + 1
    else
      FailedLanguages[#FailedLanguages + 1] = LanguageCode
    end
  end
  local SelectedCode = LANGUAGE_CODES[self.SelectedLanguageIndex]
  local RestoreResult = self:_TryActivateLanguage(SelectedCode)
  self:_Check(RestoreResult.Success, "Sweep.RestoreSelected", SelectedCode)
  self.Stats.Sweep = self.Stats.Sweep + 1
  self.TestSummary = string.format("%d/%d languages  |  %d assertions  |  %d failed%s", PassCount, #LANGUAGE_CODES, self:_GetCurrentSuiteAssertionCount(), #self.CurrentFailures, #FailedLanguages > 0 and "  |  " .. table.concat(FailedLanguages, ", ") or "")
  self:_RecordEvent(PassCount == #LANGUAGE_CODES and 0 == #self.CurrentFailures and "SWEEP PASS" or "SWEEP FAIL", self.TestSummary)
end

function c_UMG_FontLocalizationTest_Main:_OnTestInvalidConfigClicked(DelegateID)
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_RecordEvent("INVALID FAIL", "FontManager is nil")
    return
  end
  self:_BeginAssertionSuite()
  local BeforeLanguage = tostring(FontManager:GetActiveLanguageCode())
  local BeforeVersion = tonumber(FontManager:GetFontVersion()) or -1
  for _, InvalidCode in ipairs(INVALID_LANGUAGE_CODES) do
    local PrepareResult = FontManager:PrepareLanguageResources(InvalidCode)
    local DisplayCode = "" == InvalidCode and "<empty>" or InvalidCode
    self:_Check(PrepareResult == UE.ESPFontPrepareResult.InvalidConfig, "Invalid." .. DisplayCode .. ".Result", _prepareResultName(PrepareResult))
    self:_Check(tostring(FontManager:GetActiveLanguageCode()) == BeforeLanguage and (tonumber(FontManager:GetFontVersion()) or -1) == BeforeVersion, "Invalid." .. DisplayCode .. ".ActiveStable")
    FontManager:DiscardPreparedLanguage()
  end
  local PendingCode = LANGUAGE_CODES[1]
  if PendingCode == BeforeLanguage then
    PendingCode = LANGUAGE_CODES[2]
  end
  local PendingPrepare = FontManager:PrepareLanguageResources(PendingCode)
  self:_Check(PendingPrepare == UE.ESPFontPrepareResult.Ready, "Discard.Prepare", _prepareResultName(PendingPrepare))
  FontManager:DiscardPreparedLanguage()
  self:_Check(FontManager:ActivatePreparedLanguage(PendingCode) ~= true, "Discard.RejectActivate")
  self:_Check(tostring(FontManager:GetActiveLanguageCode()) == BeforeLanguage and (tonumber(FontManager:GetFontVersion()) or -1) == BeforeVersion, "Discard.ActiveStable")
  local ReplacementCodes = {}
  for _, LanguageCode in ipairs(LANGUAGE_CODES) do
    if LanguageCode ~= BeforeLanguage and #ReplacementCodes < 2 then
      ReplacementCodes[#ReplacementCodes + 1] = LanguageCode
    end
  end
  local FirstPendingCode = ReplacementCodes[1]
  local SecondPendingCode = ReplacementCodes[2]
  local FirstPrepare = FontManager:PrepareLanguageResources(FirstPendingCode)
  local SecondPrepare = FontManager:PrepareLanguageResources(SecondPendingCode)
  self:_Check(FirstPrepare == UE.ESPFontPrepareResult.Ready and SecondPrepare == UE.ESPFontPrepareResult.Ready, "PendingReplacement.Prepare")
  self:_Check(FontManager:ActivatePreparedLanguage(FirstPendingCode) ~= true, "PendingReplacement.RejectOld")
  self:_Check(FontManager:ActivatePreparedLanguage(SecondPendingCode) == true, "PendingReplacement.ActivateNewest")
  local RestoreResult = "" ~= BeforeLanguage and self:_TryActivateLanguage(BeforeLanguage) or nil
  if "" ~= BeforeLanguage then
    self:_Check(nil ~= RestoreResult and RestoreResult.Success, "InvalidSuite.RestoreOriginal", BeforeLanguage)
  end
  local AfterLanguage = tostring(FontManager:GetActiveLanguageCode())
  local AfterVersion = tonumber(FontManager:GetFontVersion()) or -1
  local bPassed = 0 == #self.CurrentFailures
  self.Stats.Invalid = self.Stats.Invalid + 1
  self:_RecordEvent(bPassed and "INVALID PASS" or "INVALID FAIL", string.format("%d cases  %d failures  active=%s  v%d", self:_GetCurrentSuiteAssertionCount(), #self.CurrentFailures, AfterLanguage, AfterVersion))
end

function c_UMG_FontLocalizationTest_Main:_DisableDebugHUD()
  if not self.bDebugHUDEnabled then
    return
  end
  self.bDebugHUDEnabled = false
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Font.DebugHUD 0")
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "SP.Font.Debug 0")
end

function c_UMG_FontLocalizationTest_Main:_OnToggleDebugHUDClicked(DelegateID)
  self.bDebugHUDEnabled = not self.bDebugHUDEnabled
  local World = _SP.GetWorld()
  if self.bDebugHUDEnabled then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DebugHUD 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DumpGlyphHits")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DebugHUD 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 0")
  end
  self:_RecordEvent("DEBUG HUD", self.bDebugHUDEnabled and "ON" or "OFF")
end

function c_UMG_FontLocalizationTest_Main:_OnClearLogClicked(DelegateID)
  self:_ResetHistory()
  self.LatestResult = "Event log cleared"
  self:_RefreshAllText()
end

return c_UMG_FontLocalizationTest_Main
