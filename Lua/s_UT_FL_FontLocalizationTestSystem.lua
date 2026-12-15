local s_UT_FL_FontLocalizationTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_PREFIX = "[FontLocalizationPerf]"
local AUTO_RUN_CASE_ID = "RunAllAuto"
local AUTO_MARGIN_SEC = 0.25
local TEST_SUITE_VERSION = "FontLocalizationPerformance_v3"
local RESOLVE_BATCH_COUNT = 32
local TEXT_MUTATION_BATCH_COUNT = 12
local PROFILE_REPLACEMENT_BURST_COUNT = 6
local ACTIVATE_REJECT_BATCH_COUNT = 64
local WIDGET_REFRESH_BATCH_COUNT = 8
local LAYOUT_PLAIN_TEXT = table.concat({
  "Latin English Francais Deutsch Espanol Portugues Indonesia Tieng Viet",
  "Cyrillic Russian Thai Kana Japanese Hangul Han",
  "0123456789 \239\188\144\239\188\145\239\188\146\239\188\147\239\188\148\239\188\149\239\188\150\239\188\151\239\188\152\239\188\153 $ EUR CNY JPY +/- x / < >"
}, " | ")
local LAYOUT_PLAIN_TEXT_SHORT = "ABC 123 \230\151\165\230\156\172\232\170\158 \228\184\173\230\150\135 \237\149\156\234\181\173\236\150\180 \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162 \208\160\209\131\209\129\209\129\208\186\208\184\208\185"
local LAYOUT_RICH_TEXT = table.concat({
  "<S_White22>Default ABC \230\151\165\230\156\172\232\170\158 \228\184\173\230\150\135 123</>",
  "<N_Yellow24>Numeric 0123456789 EUR +/-</>",
  "<_3DS_Highlight24>Art ABC \230\151\165\230\156\172\232\170\158 123</>"
}, "\n")
local LAYOUT_EDITABLE_TEXT = "Editable ABC \208\160\209\131\209\129\209\129\208\186\208\184\208\185 \230\151\165\230\156\172\232\170\158 \237\149\156\234\181\173\236\150\180 \228\184\173\230\150\135 \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162 0123456789"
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
local TEST_CASE_LIST = {
  {
    CaseId = "ResidentCacheWarmStart",
    DisplayName = "Resident cache: start and repeat preload",
    Duration = 1.2
  },
  {
    CaseId = "ResidentCacheStatusPoll",
    DisplayName = "Resident cache: status and byte counters",
    Duration = 0.8
  },
  {
    CaseId = "ResolveFontInfoBatch",
    DisplayName = "Resolver: all themes repeated without profile rebuild",
    Duration = 1.2
  },
  {
    CaseId = "ResolveKeepLocalBatch",
    DisplayName = "Resolver: KeepLocalFont preserves authored font info",
    Duration = 1.0
  },
  {
    CaseId = "WarmActiveNoOp",
    DisplayName = "Warm active profile: repeated no-op Prepare/Activate",
    Duration = 0.8
  },
  {
    CaseId = "PrepareDiscardSweep",
    DisplayName = "All languages: Prepare then Discard without widget refresh",
    Duration = 3.0
  },
  {
    CaseId = "ReloadActiveProfile",
    DisplayName = "Active language: repeated full Reload",
    Duration = 2.0
  },
  {
    CaseId = "PendingReplacement",
    DisplayName = "Pending profile: replace and commit newest request",
    Duration = 1.0
  },
  {
    CaseId = "PendingLatestBurst",
    DisplayName = "Pending profile: burst-build profiles and commit latest",
    Duration = 2.5
  },
  {
    CaseId = "DiscardNoOp",
    DisplayName = "Pending profile: repeated discard and invalid activate",
    Duration = 0.7
  },
  {
    CaseId = "ActivateRejectBurst",
    DisplayName = "Pending profile: reject activation without a pending profile",
    Duration = 0.8
  },
  {
    CaseId = "InvalidRequestBurst",
    DisplayName = "Invalid requests: burst without active profile mutation",
    Duration = 1.0
  },
  {
    CaseId = "PlainTextSameValue",
    DisplayName = "Text layout: same value across every preview widget",
    Duration = 1.2
  },
  {
    CaseId = "PlainTextAlternatingValue",
    DisplayName = "Text layout: alternate values across every preview widget",
    Duration = 1.5
  },
  {
    CaseId = "RichTextLayout",
    DisplayName = "RichText: style parsing and layout rebuild",
    Duration = 1.5
  },
  {
    CaseId = "EditableTextLayout",
    DisplayName = "EditableText: input layout and font refresh",
    Duration = 1.2
  },
  {
    CaseId = "ThemeTextMatrix",
    DisplayName = "Theme matrix: Default Serif Art Numeric and KeepLocal",
    Duration = 1.4
  },
  {
    CaseId = "SwitchRoundTrip",
    DisplayName = "Language round trip: switch away and back repeatedly",
    Duration = 3.0
  },
  {
    CaseId = "DebugCollectionToggle",
    DisplayName = "Debug collection: toggle and dump glyph hits",
    Duration = 1.2
  },
  {
    CaseId = "RapidLanguageSwitch",
    DisplayName = "Rapid switching: two complete language rounds",
    Duration = 8.0
  },
  {
    CaseId = "MixedTextRefresh",
    DisplayName = "Mixed text: refresh all localized widgets then switch",
    Duration = 1.5
  },
  {
    CaseId = "WidgetRefreshStress",
    DisplayName = "Widget fanout: repeated text mutation and profile refresh",
    Duration = 5.0
  },
  {
    CaseId = "FullLanguageSweep",
    DisplayName = "Full sweep: activate every formal language once",
    Duration = 10.0
  }
}
for _, LanguageCode in ipairs(LANGUAGE_CODES) do
  table.insert(TEST_CASE_LIST, {
    CaseId = "Switch_" .. LanguageCode,
    DisplayName = "Single switch: " .. LanguageCode,
    Duration = 1.0,
    LanguageCode = LanguageCode
  })
end
local TEST_CASE_BY_ID = {}
for _, Case in ipairs(TEST_CASE_LIST) do
  TEST_CASE_BY_ID[Case.CaseId] = Case
end

function s_UT_FL_FontLocalizationTestSystem:OnConstruct()
  self._Timers = {}
  self._Results = {}
  self._AutoRun = nil
  self._Context = nil
  self._BaselineLanguageCode = ""
  self.CurrentCase = nil
end

function s_UT_FL_FontLocalizationTestSystem:OnInitialize()
  self.DelegateID = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function s_UT_FL_FontLocalizationTestSystem:OnUnInitialize()
  self:CleanupAll(true)
  if self.DelegateID ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DelegateID)
    self.DelegateID = nil
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Log(Message, ...)
  if select("#", ...) > 0 then
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. string.format(Message, ...))
  else
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. tostring(Message))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_GetFontManager()
  return _SP.UIManager ~= nil and _SP.UIManager.UIManager ~= nil and _SP.UIManager.UIManager.FontManager or nil
end

function s_UT_FL_FontLocalizationTestSystem:_NotifyContext(Status)
  if self._Context ~= nil and nil ~= self._Context.OnFontPerformanceStatus then
    self._Context:OnFontPerformanceStatus(Status)
  end
end

function s_UT_FL_FontLocalizationTestSystem:_TraceBookmark(Name)
  local World = _SP.GetWorld()
  if nil ~= World then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "Trace.Bookmark " .. tostring(Name))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_BeginTrace(Name)
  self:_TraceBookmark("FontPerf|BEGIN|" .. Name)
  self._CaseStartTime = UE.USPFunctionLibrary.GetPlatformTime()
end

function s_UT_FL_FontLocalizationTestSystem:_EndTrace(Name)
  local ElapsedMs = -1.0
  if self._CaseStartTime ~= nil then
    ElapsedMs = (UE.USPFunctionLibrary.GetPlatformTime() - self._CaseStartTime) * 1000.0
  end
  self:_TraceBookmark(string.format("FontPerf|END|%s|%.3fms", Name, ElapsedMs))
  return ElapsedMs
end

function s_UT_FL_FontLocalizationTestSystem:_Result(CaseId)
  local Result = self._Results[CaseId]
  if nil == Result then
    Result = {
      Status = "Running",
      FailCount = 0,
      OperationCount = 0,
      TotalMs = 0.0,
      MaxMs = 0.0,
      MinMs = nil
    }
    self._Results[CaseId] = Result
  end
  return Result
end

function s_UT_FL_FontLocalizationTestSystem:_Assert(bOK, Message, ...)
  local Result = self:_Result(self.CurrentCase or "Unknown")
  if select("#", ...) > 0 then
    Message = string.format(Message, ...)
  end
  if true == bOK then
    self:_Log("PASS [%s] %s", tostring(self.CurrentCase), Message)
    return true
  end
  Result.Status = "Fail"
  Result.FailCount = Result.FailCount + 1
  self:_Log("FAIL [%s] %s", tostring(self.CurrentCase), Message)
  return false
end

function s_UT_FL_FontLocalizationTestSystem:_Measure(OperationName, Operation)
  local Result = self:_Result(self.CurrentCase or "Unknown")
  Result.OperationCount = Result.OperationCount + 1
  self:_TraceBookmark("FontPerf|OP_BEGIN|" .. OperationName)
  local StartTime = UE.USPFunctionLibrary.GetPlatformTime()
  local bCallOK, Value = pcall(Operation)
  local ElapsedMs = (UE.USPFunctionLibrary.GetPlatformTime() - StartTime) * 1000.0
  Result.TotalMs = Result.TotalMs + ElapsedMs
  Result.MaxMs = math.max(Result.MaxMs, ElapsedMs)
  Result.MinMs = Result.MinMs == nil and ElapsedMs or math.min(Result.MinMs, ElapsedMs)
  self:_TraceBookmark(string.format("FontPerf|OP_END|%s|%.3fms", OperationName, ElapsedMs))
  self:_Assert(bCallOK, "%s completed in %.3fms", OperationName, ElapsedMs)
  return bCallOK, Value, ElapsedMs
end

local TEXT_PREVIEW_WIDGETS = {
  "Text_DefaultPreview",
  "Text_SerifPreview",
  "Text_SerifPreview_1",
  "Text_KeepLocalPreview",
  "Text_ArtPreview",
  "Text_NumericPreview"
}
local EDITABLE_PREVIEW_WIDGET = "EditableText_MixedPreview"
local RICH_TEXT_PREVIEW_WIDGET = "RichText_MixedPreview"

function s_UT_FL_FontLocalizationTestSystem:_GetPreviewWidget(WidgetName)
  local Context = self._Context
  return nil ~= Context and nil ~= Context.WidgetBP and Context.WidgetBP[WidgetName] or nil
end

function s_UT_FL_FontLocalizationTestSystem:_SetPreviewWidgetText(WidgetName, Text)
  local Widget = self:_GetPreviewWidget(WidgetName)
  if nil == Widget or nil == Widget.SetText then
    return false
  end
  Widget:SetText(Text)
  return true
end

function s_UT_FL_FontLocalizationTestSystem:_SetAllPlainPreviewText(Text)
  local bOK = true
  for _, WidgetName in ipairs(TEXT_PREVIEW_WIDGETS) do
    bOK = self:_SetPreviewWidgetText(WidgetName, Text) and bOK
  end
  bOK = self:_SetPreviewWidgetText(EDITABLE_PREVIEW_WIDGET, "Editable  ABC  \208\160\209\131\209\129\209\129\208\186\208\184\208\185  \230\151\165\230\156\172\232\170\158  \237\149\156\234\181\173\236\150\180  \228\184\173\230\150\135  \224\184\160\224\184\178\224\184\169\224\184\178\224\185\132\224\184\151\224\184\162  0123456789") and bOK
  return bOK
end

function s_UT_FL_FontLocalizationTestSystem:_SetAllPreviewText(PlainText, RichText)
  local bOK = self:_SetAllPlainPreviewText(PlainText)
  bOK = self:_SetPreviewWidgetText(RICH_TEXT_PREVIEW_WIDGET, RichText) and bOK
  return bOK
end

function s_UT_FL_FontLocalizationTestSystem:_GetBaseFontInfo()
  local Widget = self:_GetPreviewWidget("Text_DefaultPreview")
  if nil == Widget or nil == Widget.GetFont then
    return false, nil, "Text_DefaultPreview.GetFont is unavailable"
  end
  local bOK, FontInfo = pcall(function()
    return Widget:GetFont()
  end)
  if not bOK or nil == FontInfo then
    return false, nil, "Text_DefaultPreview.GetFont failed"
  end
  return true, FontInfo, ""
end

function s_UT_FL_FontLocalizationTestSystem:_TraceState(OperationName, FontManager, bLog)
  local Ready = FontManager:IsResidentFontCacheReady()
  local Preloading = FontManager:IsResidentFontCachePreloading()
  local Failed = FontManager:HasResidentFontCacheFailed()
  local Bytes = tonumber(FontManager:GetResidentFontBytes()) or 0
  if true == bLog then
    self:_Log("STATE %s ready=%s preloading=%s failed=%s bytes=%s", OperationName, tostring(Ready), tostring(Preloading), tostring(Failed), tostring(Bytes))
  end
  return Ready, Preloading, Failed, Bytes
end

function s_UT_FL_FontLocalizationTestSystem:_After(Delay, Method)
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  Timer:Bind(self, Method)
  Timer:Start(false, Delay or 0)
  table.insert(self._Timers, Timer)
  return Timer
end

function s_UT_FL_FontLocalizationTestSystem:OnCoreTick(DeltaTime)
  local Timers = self._Timers
  for Index = 1, #Timers do
    if self._Timers ~= Timers then
      return
    end
    local Timer = Timers[Index]
    if nil ~= Timer and Timer:IsStart() then
      Timer:TickEvent(DeltaTime)
    end
  end
  if self._Timers == Timers then
    for Index = #Timers, 1, -1 do
      if not Timers[Index]:IsStart() then
        table.remove(Timers, Index)
      end
    end
  end
  local Runner = self._AutoRun
  if nil ~= Runner and Runner.Active then
    Runner.Countdown = Runner.Countdown - DeltaTime
    Runner.WaitElapsed = (Runner.WaitElapsed or 0) + DeltaTime
    if Runner.Countdown <= 0 then
      if self:_AutoFinalizeCurrentCase() then
        self:_AutoStartNextCase()
      else
        Runner.Countdown = 0.25
      end
    end
  end
end

function s_UT_FL_FontLocalizationTestSystem:_PrepareActivate(LanguageCode, OperationName)
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return false
  end
  local bPrepareOK, PrepareResult = self:_Measure(OperationName .. ".Prepare", function()
    return FontManager:PrepareLanguageResources(LanguageCode)
  end)
  if not bPrepareOK or PrepareResult ~= UE.ESPFontPrepareResult.Ready then
    self:_Assert(false, "%s Prepare result is %s", LanguageCode, tostring(PrepareResult))
    FontManager:DiscardPreparedLanguage()
    return false
  end
  local bActivateOK, ActivateResult = self:_Measure(OperationName .. ".Activate", function()
    return FontManager:ActivatePreparedLanguage(LanguageCode)
  end)
  local bPassed = bActivateOK and true == ActivateResult
  self:_Assert(bPassed, "%s Activate result is %s", LanguageCode, tostring(ActivateResult))
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == LanguageCode, "%s is the active language after activation", LanguageCode)
  return bPassed
end

function s_UT_FL_FontLocalizationTestSystem:_PrepareDiscard(LanguageCode, OperationName)
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return false
  end
  local bCallOK, PrepareResult = self:_Measure(OperationName .. ".Prepare", function()
    return FontManager:PrepareLanguageResources(LanguageCode)
  end)
  self:_Assert(bCallOK and PrepareResult == UE.ESPFontPrepareResult.Ready, "%s Prepare result is %s", LanguageCode, tostring(PrepareResult))
  self:_Measure(OperationName .. ".Discard", function()
    FontManager:DiscardPreparedLanguage()
    return true
  end)
  return bCallOK and PrepareResult == UE.ESPFontPrepareResult.Ready
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ResidentCacheWarmStart()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local bStartOK, Started = self:_Measure("Resident.Start.ColdOrWarm", function()
    return FontManager:StartResidentFontPreload()
  end)
  self:_Assert(bStartOK and true == Started, "resident preload start returned true")
  self:_TraceState("after-start", FontManager, true)
  local BytesBefore = tonumber(FontManager:GetResidentFontBytes()) or 0
  local bRepeatOK, RepeatStarted = self:_Measure("Resident.Start.Repeat", function()
    return FontManager:StartResidentFontPreload()
  end)
  local BytesAfter = tonumber(FontManager:GetResidentFontBytes()) or 0
  self:_Assert(bRepeatOK and true == RepeatStarted, "repeated resident preload is accepted")
  self:_Assert(BytesAfter == BytesBefore, "repeated resident preload does not duplicate bytes (%d -> %d)", BytesBefore, BytesAfter)
  self:_TraceState("after-repeat", FontManager, true)
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ResidentCacheStatusPoll()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local bCallOK = true
  local LastBytes = -1
  self:_Measure("Resident.Status.Poll", function()
    for _ = 1, 64 do
      local Ready, Preloading, Failed, Bytes = self:_TraceState("poll", FontManager, false)
      bCallOK = (Ready or Preloading or Failed) and tonumber(Bytes) ~= nil and bCallOK
      if LastBytes >= 0 and Ready and not Failed then
        self:_Assert(Bytes >= LastBytes, "resident byte counter does not shrink while ready (%d -> %d)", LastBytes, Bytes)
      end
      LastBytes = tonumber(Bytes) or LastBytes
    end
    return true
  end)
  self:_TraceState("after-poll", FontManager, true)
  self:_Assert(bCallOK, "resident status fields are internally consistent")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ResolveFontInfoBatch()
  local FontManager = self:_GetFontManager()
  local bFontOK, BaseFont, ErrorMessage = self:_GetBaseFontInfo()
  if nil == FontManager or not bFontOK then
    self:_Assert(false, "font resolver input unavailable: %s", ErrorMessage or "FontManager is nil")
    return
  end
  local Themes = {
    UE.ESPFontTheme.Default,
    UE.ESPFontTheme.Serif,
    UE.ESPFontTheme.Art,
    UE.ESPFontTheme.Numeric
  }
  local AuthoredFontObject = tostring(BaseFont.FontObject)
  local AuthoredTypeface = tostring(BaseFont.TypefaceFontName)
  for ThemeIndex, Theme in ipairs(Themes) do
    local ResolvedCount = 0
    local bCallOK = self:_Measure("Resolve.Theme" .. ThemeIndex, function()
      for _ = 1, RESOLVE_BATCH_COUNT do
        local Resolved = FontManager:ResolveFontInfo(BaseFont, UE.ESPFontLocalizationPolicy.UseLanguageTheme, Theme)
        if nil ~= Resolved then
          ResolvedCount = ResolvedCount + 1
        end
      end
      return true
    end)
    self:_Assert(bCallOK and ResolvedCount == RESOLVE_BATCH_COUNT, "theme %d resolves %d/%d fonts", ThemeIndex, ResolvedCount, RESOLVE_BATCH_COUNT)
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ResolveKeepLocalBatch()
  local FontManager = self:_GetFontManager()
  local bFontOK, BaseFont, ErrorMessage = self:_GetBaseFontInfo()
  if nil == FontManager or not bFontOK then
    self:_Assert(false, "KeepLocal resolver input unavailable: %s", ErrorMessage or "FontManager is nil")
    return
  end
  local Themes = {
    UE.ESPFontTheme.Default,
    UE.ESPFontTheme.Serif,
    UE.ESPFontTheme.Art,
    UE.ESPFontTheme.Numeric
  }
  for ThemeIndex, Theme in ipairs(Themes) do
    local PreservedCount = 0
    local bCallOK = self:_Measure("Resolve.KeepLocal.Theme" .. ThemeIndex, function()
      for _ = 1, RESOLVE_BATCH_COUNT do
        local Resolved = FontManager:ResolveFontInfo(BaseFont, UE.ESPFontLocalizationPolicy.KeepLocalFont, Theme)
        if nil ~= Resolved and tostring(Resolved.FontObject) == AuthoredFontObject and tostring(Resolved.TypefaceFontName) == AuthoredTypeface then
          PreservedCount = PreservedCount + 1
        end
      end
      return true
    end)
    self:_Assert(bCallOK and PreservedCount == RESOLVE_BATCH_COUNT, "KeepLocal theme %d preserves authored FontObject/Typeface %d/%d", ThemeIndex, PreservedCount, RESOLVE_BATCH_COUNT)
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_PendingReplacement()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local Current = tostring(FontManager:GetActiveLanguageCode())
  local First = Current == LANGUAGE_CODES[1] and LANGUAGE_CODES[2] or LANGUAGE_CODES[1]
  local Second
  for _, Candidate in ipairs(LANGUAGE_CODES) do
    if Candidate ~= Current and Candidate ~= First then
      Second = Candidate
      break
    end
  end
  if nil == Second then
    self:_Assert(false, "two distinct replacement languages are configured")
    return
  end
  local bFirstCallOK, FirstResult = self:_Measure("Pending.First.Prepare", function()
    return FontManager:PrepareLanguageResources(First)
  end)
  local bSecondCallOK, SecondResult = self:_Measure("Pending.Second.Prepare", function()
    return FontManager:PrepareLanguageResources(Second)
  end)
  self:_Assert(bFirstCallOK and FirstResult == UE.ESPFontPrepareResult.Ready and bSecondCallOK and SecondResult == UE.ESPFontPrepareResult.Ready, "two pending profiles prepare successfully")
  local bOldActivateOK, OldActivateResult = self:_Measure("Pending.Old.ActivateRejected", function()
    return FontManager:ActivatePreparedLanguage(First)
  end)
  self:_Assert(bOldActivateOK and true ~= OldActivateResult, "replaced pending language cannot be activated")
  local bNewActivateOK, NewActivateResult = self:_Measure("Pending.New.Activate", function()
    return FontManager:ActivatePreparedLanguage(Second)
  end)
  self:_Assert(bNewActivateOK and true == NewActivateResult, "newest pending language activates")
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == Second, "newest pending language is active")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_PendingLatestBurst()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local Current = tostring(FontManager:GetActiveLanguageCode())
  local Candidates = {}
  for _, LanguageCode in ipairs(LANGUAGE_CODES) do
    if LanguageCode ~= Current and #Candidates < PROFILE_REPLACEMENT_BURST_COUNT then
      Candidates[#Candidates + 1] = LanguageCode
    end
  end
  self:_Assert(#Candidates == PROFILE_REPLACEMENT_BURST_COUNT, "replacement burst has %d distinct candidates", #Candidates)
  if #Candidates ~= PROFILE_REPLACEMENT_BURST_COUNT then
    return
  end
  local LastLanguageCode
  for Index, LanguageCode in ipairs(Candidates) do
    local bCallOK, PrepareResult = self:_Measure(string.format("Pending.Burst%02d.Prepare.%s", Index, LanguageCode), function()
      return FontManager:PrepareLanguageResources(LanguageCode)
    end)
    self:_Assert(bCallOK and PrepareResult == UE.ESPFontPrepareResult.Ready, "replacement burst %02d prepares %s (%s)", Index, LanguageCode, tostring(PrepareResult))
    LastLanguageCode = LanguageCode
  end
  local bActivateOK, ActivateResult = self:_Measure("Pending.Burst.Latest.Activate", function()
    return FontManager:ActivatePreparedLanguage(LastLanguageCode)
  end)
  self:_Assert(bActivateOK and true == ActivateResult, "replacement burst activates latest %s", LastLanguageCode)
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == LastLanguageCode, "replacement burst active language is latest %s", LastLanguageCode)
end

function s_UT_FL_FontLocalizationTestSystem:_Run_DiscardNoOp()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local Before = tostring(FontManager:GetActiveLanguageCode())
  self:_Measure("Pending.Discard.Empty", function()
    FontManager:DiscardPreparedLanguage()
    FontManager:DiscardPreparedLanguage()
    return true
  end)
  local bActivateCallOK, ActivateResult = self:_Measure("Pending.Activate.Empty", function()
    return FontManager:ActivatePreparedLanguage("c_font_test_no_pending")
  end)
  self:_Assert(bActivateCallOK and true ~= ActivateResult, "activate without pending profile is rejected")
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == Before, "empty discard does not change active language")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ActivateRejectBurst()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local BeforeLanguage = tostring(FontManager:GetActiveLanguageCode())
  local RejectedCount = 0
  local bCallOK = self:_Measure("Pending.ActivateRejected.Burst", function()
    for Index = 1, ACTIVATE_REJECT_BATCH_COUNT do
      if FontManager:ActivatePreparedLanguage("c_font_test_no_pending_" .. Index) ~= true then
        RejectedCount = RejectedCount + 1
      end
    end
    return true
  end)
  self:_Assert(bCallOK and RejectedCount == ACTIVATE_REJECT_BATCH_COUNT, "all %d activate-without-pending requests are rejected", ACTIVATE_REJECT_BATCH_COUNT)
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == BeforeLanguage, "rejected activation burst leaves active language unchanged")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_InvalidRequestBurst()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local InvalidCodes = {
    "",
    "c_ar",
    "c_not_configured",
    "c_font_test_missing"
  }
  local BeforeLanguage = tostring(FontManager:GetActiveLanguageCode())
  local BeforeVersion = tonumber(FontManager:GetFontVersion()) or -1
  local bAllInvalid = true
  self:_Measure("Invalid.Burst", function()
    for _ = 1, 16 do
      for _, LanguageCode in ipairs(InvalidCodes) do
        local Result = FontManager:PrepareLanguageResources(LanguageCode)
        bAllInvalid = Result == UE.ESPFontPrepareResult.InvalidConfig and bAllInvalid
        FontManager:DiscardPreparedLanguage()
      end
    end
    return true
  end)
  self:_Assert(bAllInvalid, "all invalid language requests return InvalidConfig")
  self:_Assert(tostring(FontManager:GetActiveLanguageCode()) == BeforeLanguage and (tonumber(FontManager:GetFontVersion()) or -1) == BeforeVersion, "invalid request burst leaves active profile unchanged")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_PlainTextSameValue()
  local bOK = true
  local bCallOK = self:_Measure("Layout.Plain.SameValue", function()
    for _ = 1, TEXT_MUTATION_BATCH_COUNT do
      bOK = self:_SetAllPreviewText(LAYOUT_PLAIN_TEXT, LAYOUT_RICH_TEXT) and bOK
    end
    return true
  end)
  self:_Assert(bCallOK and bOK, "all plain, rich and editable preview widgets accept the same value")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_PlainTextAlternatingValue()
  local bOK = true
  local bCallOK = self:_Measure("Layout.Plain.Alternating", function()
    for Index = 1, TEXT_MUTATION_BATCH_COUNT do
      local PlainText = 0 == Index % 2 and LAYOUT_PLAIN_TEXT or LAYOUT_PLAIN_TEXT_SHORT
      local RichText = 0 == Index % 2 and LAYOUT_RICH_TEXT or "<S_White22>Short ABC \228\184\173\230\150\135 123</>"
      bOK = self:_SetAllPreviewText(PlainText, RichText) and bOK
    end
    return true
  end)
  self:_Assert(bCallOK and bOK, "all preview widgets accept alternating values")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_RichTextLayout()
  local bOK = true
  local bCallOK = self:_Measure("Layout.RichText.Rebuild", function()
    for Index = 1, TEXT_MUTATION_BATCH_COUNT do
      local RichText = 0 == Index % 2 and LAYOUT_RICH_TEXT or "<S_White22>Inherited ABC \230\151\165\230\156\172\232\170\158 \228\184\173\230\150\135</> <N_Yellow24>123 EUR</>"
      bOK = self:_SetPreviewWidgetText(RICH_TEXT_PREVIEW_WIDGET, RichText) and bOK
    end
    return true
  end)
  self:_Assert(bCallOK and bOK, "RichText preview accepts style rows and rebuilds layout")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_EditableTextLayout()
  local bOK = true
  local bCallOK = self:_Measure("Layout.EditableText.Rebuild", function()
    for Index = 1, TEXT_MUTATION_BATCH_COUNT do
      local Text = 0 == Index % 2 and LAYOUT_EDITABLE_TEXT or "Editable ABC 0123456789 \230\151\165\230\156\172\232\170\158 \228\184\173\230\150\135"
      bOK = self:_SetPreviewWidgetText(EDITABLE_PREVIEW_WIDGET, Text) and bOK
    end
    return true
  end)
  self:_Assert(bCallOK and bOK, "EditableText preview accepts repeated input values")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ThemeTextMatrix()
  local bOK = true
  local bCallOK = self:_Measure("Layout.ThemeMatrix", function()
    bOK = self:_SetPreviewWidgetText("Text_DefaultPreview", "DEFAULT  " .. LAYOUT_PLAIN_TEXT) and bOK
    bOK = self:_SetPreviewWidgetText("Text_SerifPreview", "SERIF  " .. LAYOUT_PLAIN_TEXT) and bOK
    bOK = self:_SetPreviewWidgetText("Text_SerifPreview_1", "SERIF SECOND  " .. LAYOUT_PLAIN_TEXT) and bOK
    bOK = self:_SetPreviewWidgetText("Text_ArtPreview", "ART  " .. LAYOUT_PLAIN_TEXT) and bOK
    bOK = self:_SetPreviewWidgetText("Text_NumericPreview", "NUMERIC  0123456789 \239\188\144\239\188\145\239\188\146\239\188\147\239\188\148\239\188\149\239\188\150\239\188\151\239\188\152\239\188\153 EUR +/-") and bOK
    bOK = self:_SetPreviewWidgetText("Text_KeepLocalPreview", "KEEP LOCAL  ABC 0123456789 \230\151\165\230\156\172\232\170\158 \228\184\173\230\150\135") and bOK
    bOK = self:_SetPreviewWidgetText(EDITABLE_PREVIEW_WIDGET, LAYOUT_EDITABLE_TEXT) and bOK
    bOK = self:_SetPreviewWidgetText(RICH_TEXT_PREVIEW_WIDGET, LAYOUT_RICH_TEXT) and bOK
    return true
  end)
  self:_Assert(bCallOK and bOK, "Default/Serif/Art/Numeric/KeepLocal matrix accepts mixed text")
end

function s_UT_FL_FontLocalizationTestSystem:_Run_SwitchRoundTrip()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local Current = tostring(FontManager:GetActiveLanguageCode())
  local Other = Current == LANGUAGE_CODES[1] and LANGUAGE_CODES[2] or LANGUAGE_CODES[1]
  for Index = 1, 4 do
    self:_PrepareActivate(Other, string.format("RoundTrip.%d.Away", Index))
    self:_PrepareActivate(Current, string.format("RoundTrip.%d.Back", Index))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_DebugCollectionToggle()
  local World = _SP.GetWorld()
  if nil == World then
    self:_Assert(false, "World is unavailable")
    return
  end
  local bCallOK = self:_Measure("Debug.ToggleAndDump", function()
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.DumpGlyphHits")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(World, "SP.Font.Debug 0")
    return true
  end)
  self:_Assert(bCallOK, "debug collection commands completed")
end

function s_UT_FL_FontLocalizationTestSystem:_RestoreBaselineForCase()
  if self._BaselineLanguageCode == nil or self._BaselineLanguageCode == "" then
    return true
  end
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    return false
  end
  if tostring(FontManager:GetActiveLanguageCode()) == self._BaselineLanguageCode then
    return true
  end
  self:_TraceBookmark("FontPerf|PRECONDITION_BEGIN|" .. self.CurrentCase)
  local StartTime = UE.USPFunctionLibrary.GetPlatformTime()
  local PrepareResult = FontManager:PrepareLanguageResources(self._BaselineLanguageCode)
  local bRestored = PrepareResult == UE.ESPFontPrepareResult.Ready and FontManager:ActivatePreparedLanguage(self._BaselineLanguageCode) == true
  if not bRestored then
    FontManager:DiscardPreparedLanguage()
    self:_Log("PRECONDITION failed to restore %s: %s", self._BaselineLanguageCode, tostring(PrepareResult))
  end
  local ElapsedMs = (UE.USPFunctionLibrary.GetPlatformTime() - StartTime) * 1000.0
  self:_TraceBookmark(string.format("FontPerf|PRECONDITION_END|%s|%.3fms|%s", self.CurrentCase, ElapsedMs, bRestored and "Ready" or tostring(PrepareResult)))
  return bRestored
end

function s_UT_FL_FontLocalizationTestSystem:_Run_WarmActiveNoOp()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  local LanguageCode = tostring(FontManager:GetActiveLanguageCode())
  if "" == LanguageCode then
    LanguageCode = LANGUAGE_CODES[1]
    self:_PrepareActivate(LanguageCode, "Warm.Initial")
  end
  for Index = 1, 8 do
    self:_PrepareActivate(LanguageCode, "Warm.NoOp" .. Index)
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_PrepareDiscardSweep()
  for Index, LanguageCode in ipairs(LANGUAGE_CODES) do
    self:_PrepareDiscard(LanguageCode, string.format("PrepareDiscard.%02d.%s", Index, LanguageCode))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_ReloadActiveProfile()
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Assert(false, "FontManager is unavailable")
    return
  end
  if tostring(FontManager:GetActiveLanguageCode()) == "" then
    self:_PrepareActivate(LANGUAGE_CODES[1], "Reload.Initial")
  end
  for Index = 1, 3 do
    local bCallOK, ReloadResult = self:_Measure("Reload." .. Index, function()
      return FontManager:ReloadActiveLanguageResources()
    end)
    self:_Assert(bCallOK and true == ReloadResult, "Reload.%d returned %s", Index, tostring(ReloadResult))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_RapidLanguageSwitch()
  for Round = 1, 2 do
    for Index, LanguageCode in ipairs(LANGUAGE_CODES) do
      self:_PrepareActivate(LanguageCode, string.format("Rapid.Round%d.%02d.%s", Round, Index, LanguageCode))
    end
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_MixedTextRefresh()
  if self._Context ~= nil and nil ~= self._Context._ResetPreviewText then
    for Index = 1, 3 do
      local bCallOK, SetTextResult = self:_Measure("MixedText.SetText." .. Index, function()
        self._Context:_ResetPreviewText()
        self._Context:_RefreshAllText()
        return true
      end)
      self:_Assert(bCallOK and true == SetTextResult, "mixed text refresh %d completed", Index)
    end
  else
    self:_Assert(false, "Font test controller is unavailable")
  end
  local FontManager = self:_GetFontManager()
  if nil ~= FontManager then
    local CurrentLanguage = tostring(FontManager:GetActiveLanguageCode())
    local NextLanguage = LANGUAGE_CODES[1]
    if CurrentLanguage == NextLanguage then
      NextLanguage = LANGUAGE_CODES[2]
    end
    self:_PrepareActivate(NextLanguage, "MixedText.Switch")
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_WidgetRefreshStress()
  local FontManager = self:_GetFontManager()
  local Context = self._Context
  if nil == FontManager or nil == Context then
    self:_Assert(false, "FontManager and test controller are required")
    return
  end
  for Index = 1, WIDGET_REFRESH_BATCH_COUNT do
    local Text = 0 == Index % 2 and LAYOUT_PLAIN_TEXT or LAYOUT_PLAIN_TEXT_SHORT
    local RichText = 0 == Index % 2 and LAYOUT_RICH_TEXT or "<S_White22>Refresh stress ABC \228\184\173\230\150\135 \230\151\165\230\156\172\232\170\158</> <N_Yellow24>123 EUR</>"
    local bTextCallOK, TextResult = self:_Measure(string.format("RefreshFanout.%02d.SetText", Index), function()
      return self:_SetAllPreviewText(Text, RichText)
    end)
    self:_Assert(bTextCallOK and true == TextResult, "refresh fanout %02d updates all preview text", Index)
    local bReloadCallOK, ReloadResult = self:_Measure(string.format("RefreshFanout.%02d.Reload", Index), function()
      return FontManager:ReloadActiveLanguageResources()
    end)
    self:_Assert(bReloadCallOK and true == ReloadResult, "refresh fanout %02d reloads active profile", Index)
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_FullLanguageSweep()
  for Index, LanguageCode in ipairs(LANGUAGE_CODES) do
    self:_PrepareActivate(LanguageCode, string.format("Sweep.%02d.%s", Index, LanguageCode))
  end
end

function s_UT_FL_FontLocalizationTestSystem:_Run_Switch(LanguageCode)
  self:_PrepareActivate(LanguageCode, "SingleSwitch." .. LanguageCode)
end

function s_UT_FL_FontLocalizationTestSystem:_HardCleanup()
  self._Timers = {}
  local FontManager = self:_GetFontManager()
  if nil ~= FontManager then
    FontManager:DiscardPreparedLanguage()
  end
end

function s_UT_FL_FontLocalizationTestSystem:_RestoreBaseline()
  if self._BaselineLanguageCode == nil or self._BaselineLanguageCode == "" then
    return
  end
  local FontManager = self:_GetFontManager()
  if nil == FontManager or tostring(FontManager:GetActiveLanguageCode()) == self._BaselineLanguageCode then
    return
  end
  self:_TraceBookmark("FontPerf|RESTORE_BEGIN|" .. self._BaselineLanguageCode)
  local PrepareResult = FontManager:PrepareLanguageResources(self._BaselineLanguageCode)
  if PrepareResult == UE.ESPFontPrepareResult.Ready then
    FontManager:ActivatePreparedLanguage(self._BaselineLanguageCode)
  else
    FontManager:DiscardPreparedLanguage()
    self:_Log("failed to restore baseline language %s: %s", self._BaselineLanguageCode, tostring(PrepareResult))
  end
  self:_TraceBookmark("FontPerf|RESTORE_END|" .. self._BaselineLanguageCode)
end

function s_UT_FL_FontLocalizationTestSystem:CleanupAll(bRestoreBaseline)
  if self._AutoRun ~= nil then
    self._AutoRun.Active = false
  end
  self:_HardCleanup()
  if true == bRestoreBaseline then
    self:_RestoreBaseline()
    self._BaselineLanguageCode = ""
  end
  self.CurrentCase = nil
  self:_NotifyContext("Idle")
  self._Context = nil
end

function s_UT_FL_FontLocalizationTestSystem:GetTestCaseList()
  local Result = {
    {
      CaseId = AUTO_RUN_CASE_ID,
      DisplayName = "Run all font performance tests"
    }
  }
  for _, Case in ipairs(TEST_CASE_LIST) do
    table.insert(Result, {
      CaseId = Case.CaseId,
      DisplayName = Case.DisplayName
    })
  end
  return Result
end

function s_UT_FL_FontLocalizationTestSystem:IsAutoRunning()
  return self._AutoRun ~= nil and self._AutoRun.Active == true
end

function s_UT_FL_FontLocalizationTestSystem:StopAuto()
  if not self:IsAutoRunning() then
    return
  end
  self:_Log("==== AUTO STOP: Suite=%s case=%s ====", TEST_SUITE_VERSION, tostring(self.CurrentCase))
  self:CleanupAll(true)
end

function s_UT_FL_FontLocalizationTestSystem:RunAllAuto(Context)
  if self:IsAutoRunning() then
    self:_Log("AUTO already running: case=%s", tostring(self.CurrentCase))
    return
  end
  local FontManager = self:_GetFontManager()
  if nil == FontManager then
    self:_Log("AUTO cannot start: FontManager is unavailable")
    return
  end
  self:_HardCleanup()
  self._Context = Context
  self._BaselineLanguageCode = tostring(FontManager:GetActiveLanguageCode())
  self._Results = {}
  self._AutoRun = {
    Active = true,
    Index = 0,
    Countdown = 0
  }
  self:_Log("==== AUTO START: Suite=%s cases=%d baseline=%s ====", TEST_SUITE_VERSION, #TEST_CASE_LIST, self._BaselineLanguageCode)
  self:_TraceBookmark("FontPerf|SUITE_BEGIN|" .. TEST_SUITE_VERSION)
  self:_AutoStartNextCase()
end

function s_UT_FL_FontLocalizationTestSystem:_AutoStartNextCase()
  local Runner = self._AutoRun
  if nil == Runner or not Runner.Active then
    return
  end
  Runner.Index = Runner.Index + 1
  local Case = TEST_CASE_LIST[Runner.Index]
  if nil == Case then
    Runner.Active = false
    self:_HardCleanup()
    self:_RestoreBaseline()
    self._BaselineLanguageCode = ""
    self:_TraceBookmark("FontPerf|SUITE_END|" .. TEST_SUITE_VERSION)
    self:_PrintReport()
    self:_NotifyContext("AUTO DONE")
    return
  end
  self:_HardCleanup()
  self.CurrentCase = Case.CaseId
  local Result = self:_Result(Case.CaseId)
  Result.Status = "Running"
  self:_Assert(self:_RestoreBaselineForCase(), "case starts from baseline language %s", self._BaselineLanguageCode ~= "" and self._BaselineLanguageCode or "<none>")
  self:_BeginTrace(Case.CaseId)
  self:_Log("---- AUTO [%d/%d] %s ----", Runner.Index, #TEST_CASE_LIST, Case.CaseId)
  self:_NotifyContext(string.format("AUTO %d/%d  %s", Runner.Index, #TEST_CASE_LIST, Case.CaseId))
  local Method = self["_Run_" .. Case.CaseId]
  if nil ~= Method then
    local bCallOK, ErrorMessage = pcall(Method, self)
    if not bCallOK then
      self:_Assert(false, "case Lua error: %s", tostring(ErrorMessage))
    end
  elseif string.sub(Case.CaseId, 1, 7) == "Switch_" then
    local bCallOK, ErrorMessage = pcall(self._Run_Switch, self, Case.LanguageCode)
    if not bCallOK then
      self:_Assert(false, "case Lua error: %s", tostring(ErrorMessage))
    end
  else
    self:_Assert(false, "unknown case %s", Case.CaseId)
  end
  local ElapsedMs = self:_EndTrace(Case.CaseId)
  Result.DispatchMs = ElapsedMs
  Runner.Countdown = Case.Duration + AUTO_MARGIN_SEC
  Runner.WaitElapsed = 0
end

function s_UT_FL_FontLocalizationTestSystem:_AutoFinalizeCurrentCase()
  local Runner = self._AutoRun
  local Case = nil ~= Runner and TEST_CASE_LIST[Runner.Index] or nil
  if nil == Case then
    return true
  end
  if Case.CaseId == "ResidentCacheWarmStart" then
    local FontManager = self:_GetFontManager()
    if nil ~= FontManager and FontManager:IsResidentFontCachePreloading() and not FontManager:IsResidentFontCacheReady() then
      if (self._AutoRun.WaitElapsed or 0) < 30.0 then
        if self._AutoRun.WaitElapsed < 1.0 then
          self:_Log("waiting for resident font preload to finish")
        end
        return false
      end
      self:_Assert(false, "resident font preload timed out after %.1fs", self._AutoRun.WaitElapsed)
    end
    if nil ~= FontManager then
      self:_Assert(FontManager:IsResidentFontCacheReady() and not FontManager:HasResidentFontCacheFailed() and (tonumber(FontManager:GetResidentFontBytes()) or 0) > 0, "resident font preload reaches Ready with non-empty bytes")
    end
  end
  local Result = self:_Result(Case.CaseId)
  if Result.Status ~= "Fail" then
    Result.Status = "Pass"
  end
  self:_Log("---- AUTO DONE %s: %s ops=%d total=%.3fms max=%.3fms min=%.3fms failures=%d ----", Case.CaseId, Result.Status, Result.OperationCount, Result.TotalMs, Result.MaxMs, Result.MinMs or 0.0, Result.FailCount)
  self:_NotifyContext(string.format("DONE %s  %s  max=%.1fms", Case.CaseId, Result.Status, Result.MaxMs))
  return true
end

function s_UT_FL_FontLocalizationTestSystem:_PrintReport()
  local Passed = 0
  local Failed = 0
  for _, Case in ipairs(TEST_CASE_LIST) do
    local Result = self._Results[Case.CaseId]
    if nil ~= Result and Result.Status == "Pass" then
      Passed = Passed + 1
    else
      Failed = Failed + 1
    end
    self:_Log("[REPORT] %s status=%s ops=%d total=%.3fms max=%.3fms min=%.3fms failures=%d", Case.CaseId, nil ~= Result and Result.Status or "Missing", nil ~= Result and Result.OperationCount or 0, nil ~= Result and Result.TotalMs or 0.0, nil ~= Result and Result.MaxMs or 0.0, nil ~= Result and (Result.MinMs or 0.0) or 0.0, nil ~= Result and Result.FailCount or 0)
  end
  self:_Log("==== AUTO REPORT: Suite=%s total=%d passed=%d failed=%d ====", TEST_SUITE_VERSION, #TEST_CASE_LIST, Passed, Failed)
end

function s_UT_FL_FontLocalizationTestSystem:RunTestCase(CaseId, Context)
  if CaseId == AUTO_RUN_CASE_ID then
    self:RunAllAuto(Context)
    return
  end
  local Case = TEST_CASE_BY_ID[CaseId]
  if nil == Case then
    self:_Log("unknown test case %s", tostring(CaseId))
    return
  end
  self:CleanupAll(false)
  self._Context = Context
  self.CurrentCase = CaseId
  self:_Result(CaseId).Status = "Running"
  self:_BeginTrace(CaseId)
  local Method = self["_Run_" .. CaseId]
  if nil ~= Method then
    Method(self)
  elseif string.sub(CaseId, 1, 7) == "Switch_" then
    self:_Run_Switch(Case.LanguageCode)
  end
  local ElapsedMs = self:_EndTrace(CaseId)
  local Result = self:_Result(CaseId)
  if Result.Status ~= "Fail" then
    Result.Status = "Pass"
  end
  self:_Log("---- CASE DONE %s: %s ops=%d total=%.3fms max=%.3fms failures=%d ----", CaseId, Result.Status, Result.OperationCount, ElapsedMs, Result.MaxMs, Result.FailCount)
end

return s_UT_FL_FontLocalizationTestSystem
