local c_UMG_BattleNumericTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_BattleNumericTest/ControllerBase/c_UMG_BattleNumericTest_Main_Base")
local LOG_PREFIX = "[BattleNumericTest]"
local CURSOR_OWNER = "BattleNumericTest"
local MAX_LOG_LINES = 3
local TWO_PI = 6.283185307179586

local function _clamp(Value, MinValue, MaxValue)
  return math.max(MinValue, math.min(MaxValue, Value))
end

local function _toNumber(Value, Default)
  local Number = tonumber(Value)
  return Number or Default
end

function c_UMG_BattleNumericTest_Main:OnInitialize()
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
  self.DelegateHandles = {}
  self.TickHandle = nil
  self.Config = {
    Mode = 1,
    Distribution = 2,
    NumberMode = 1,
    RangeIndex = 1,
    WhitelistIndex = 1,
    BurstCount = 12,
    ContinuousPerTick = 1,
    Interval = 0.08,
    Seeded = true,
    Seed = 1337,
    DistributionSize = 1,
    StyleId = UE.EBattleNumericStyle.Style_Heal
  }
  self.RangePresets = {
    {10, 999},
    {100, 9999},
    {500, 1500},
    {1, 100000}
  }
  self.WhitelistPresets = {
    {
      100,
      250,
      999
    },
    {
      1,
      2,
      3,
      5,
      8,
      13
    },
    {
      42,
      404,
      2026
    }
  }
  self.Stats = {
    Produced = 0,
    Rejected = 0,
    BurstRuns = 0,
    ContinuousRuns = 0
  }
  self.EventLog = {}
  self.EventSequence = 0
  self.LastValue = nil
  self.LastPosition = nil
  self:_ResetRandom()
end

function c_UMG_BattleNumericTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, CURSOR_OWNER)
  self:_ResetRuntime(true)
  self:_BindDelegates()
  local Widget = self:_GetBattleNumeric()
  if Widget then
    Widget:Prepare()
  end
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:OnHidden()
  self:_StopContinuous()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_BattleNumericTest_Main:OnUnInitialize()
  self:_StopContinuous()
  self:_UnbindDelegates()
  _SP.SPUtil.ShowMouseCursor(false, CURSOR_OWNER)
end

function c_UMG_BattleNumericTest_Main:_GetBattleNumeric()
  return self.WidgetBP and self.WidgetBP.BattleNumericWidget
end

function c_UMG_BattleNumericTest_Main:_SetText(Name, Value)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if Widget then
    Widget:SetText(tostring(Value))
  end
end

function c_UMG_BattleNumericTest_Main:_BindButton(Name, Callback)
  local Button = self.WidgetBP and self.WidgetBP[Name]
  if Button then
    local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, Callback)
    if Handle then
      self.DelegateHandles[#self.DelegateHandles + 1] = Handle
    end
  end
end

function c_UMG_BattleNumericTest_Main:_BindDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  self:_BindButton("Button_StartContinuous", self._OnStartContinuous)
  self:_BindButton("Button_StopContinuous", self._OnStopContinuous)
  self:_BindButton("Button_Burst", self._OnBurst)
  self:_BindButton("Button_Clear", self._OnClear)
  self:_BindButton("Button_Mode", self._OnMode)
  self:_BindButton("Button_Distribution", self._OnDistribution)
  self:_BindButton("Button_Spread", self._OnSpread)
  self:_BindButton("Button_NumberMode", self._OnNumberMode)
  self:_BindButton("Button_Range", self._OnRange)
  self:_BindButton("Button_Whitelist", self._OnWhitelist)
  self:_BindButton("Button_ContinuousCount", self._OnContinuousCount)
  self:_BindButton("Button_BurstCount", self._OnBurstCount)
  self:_BindButton("Button_Seed", self._OnSeed)
  self:_BindButton("Button_Interval", self._OnInterval)
end

function c_UMG_BattleNumericTest_Main:_UnbindDelegates()
  for _, Handle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.DelegateHandles = {}
end

function c_UMG_BattleNumericTest_Main:_ResetRuntime(ClearEntries)
  self:_StopContinuous()
  local Widget = self:_GetBattleNumeric()
  if ClearEntries and Widget then
    Widget:ClearEntries()
  end
  self.Stats = {
    Produced = 0,
    Rejected = 0,
    BurstRuns = 0,
    ContinuousRuns = 0
  }
  self.EventLog = {}
  self.EventSequence = 0
  self.LastValue = nil
  self.LastPosition = nil
  self:_ResetRandom()
end

function c_UMG_BattleNumericTest_Main:_ResetRandom()
  self.RandomState = _clamp(math.floor(_toNumber(self.Config and self.Config.Seed, 1337)), 1, 2147483646)
end

function c_UMG_BattleNumericTest_Main:_NextRandom()
  if not self.Config.Seeded then
    return math.random()
  end
  self.RandomState = self.RandomState * 48271 % 2147483647
  return self.RandomState / 2147483647
end

function c_UMG_BattleNumericTest_Main:_RandomInt(MinValue, MaxValue)
  MinValue = math.floor(MinValue)
  MaxValue = math.floor(MaxValue)
  if MinValue >= MaxValue then
    return MinValue
  end
  return MinValue + math.floor(self:_NextRandom() * (MaxValue - MinValue + 1))
end

function c_UMG_BattleNumericTest_Main:_GetNumber()
  if 2 == self.Config.NumberMode then
    local Values = self.WhitelistPresets[self.Config.WhitelistIndex]
    return Values[self:_RandomInt(1, #Values)]
  end
  local Range = self.RangePresets[self.Config.RangeIndex]
  return self:_RandomInt(Range[1], Range[2])
end

function c_UMG_BattleNumericTest_Main:_GetPosition()
  local Size = 1 == self.Config.DistributionSize and 1.0 or 2 == self.Config.DistributionSize and 0.65 or 0.35
  local CenterX, CenterY = 480.0, 360.0
  if 1 == self.Config.Distribution then
    return UE.FVector2D(CenterX, CenterY)
  elseif 2 == self.Config.Distribution then
    return UE.FVector2D(CenterX + (self:_NextRandom() - 0.5) * 900.0 * Size, CenterY + (self:_NextRandom() - 0.5) * 560.0 * Size)
  end
  local Angle = self:_NextRandom() * TWO_PI
  local Radius = math.sqrt(self:_NextRandom()) * 300.0 * Size
  return UE.FVector2D(CenterX + math.cos(Angle) * Radius, CenterY + math.sin(Angle) * Radius)
end

function c_UMG_BattleNumericTest_Main:_ProduceOne()
  local Widget = self:_GetBattleNumeric()
  if not Widget then
    self.Stats.Rejected = self.Stats.Rejected + 1
    return false
  end
  local Value = self:_GetNumber()
  local Position = self:_GetPosition()
  local Handle = Widget:ProduceNumeric(Value, self.Config.StyleId, Position, 0, UE.EBattleNumericTrajectory.None)
  if nil == Handle or Handle < 0 then
    self.Stats.Rejected = self.Stats.Rejected + 1
    return false
  end
  self.Stats.Produced = self.Stats.Produced + 1
  self.LastValue = Value
  self.LastPosition = Position
  return true
end

function c_UMG_BattleNumericTest_Main:_ProduceBatch(Count, Origin)
  Count = _clamp(math.floor(_toNumber(Count, 1)), 1, 1000)
  local ProducedBefore = self.Stats.Produced
  for _ = 1, Count do
    self:_ProduceOne()
  end
  if Origin then
    self:_AppendLog(string.format("%s requested=%d accepted=%d", Origin, Count, self.Stats.Produced - ProducedBefore))
  end
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_StartContinuous()
  if self.TickHandle then
    return
  end
  self.ContinuousElapsed = 0
  self.Config.Mode = 1
  self:_AppendLog("CONTINUOUS START")
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnCoreTick)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_StopContinuous()
  if self.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
    self:_AppendLog("CONTINUOUS STOP")
  end
end

function c_UMG_BattleNumericTest_Main:_OnCoreTick(DeltaTime)
  if not self.TickHandle then
    return
  end
  self.ContinuousElapsed = self.ContinuousElapsed + _toNumber(DeltaTime, 0.016)
  local bProduced = false
  while self.ContinuousElapsed >= self.Config.Interval do
    self.ContinuousElapsed = self.ContinuousElapsed - self.Config.Interval
    self.Stats.ContinuousRuns = self.Stats.ContinuousRuns + 1
    for _ = 1, self.Config.ContinuousPerTick do
      self:_ProduceOne()
    end
    bProduced = true
  end
  if bProduced then
    self:_Refresh()
  end
end

function c_UMG_BattleNumericTest_Main:_AppendLog(Message)
  self.EventSequence = self.EventSequence + 1
  local Line = string.format("#%03d %s", self.EventSequence, Message)
  table.insert(self.EventLog, 1, Line)
  while #self.EventLog > MAX_LOG_LINES do
    table.remove(self.EventLog)
  end
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. Line)
end

function c_UMG_BattleNumericTest_Main:_Refresh()
  local Widget = self:_GetBattleNumeric()
  local Active = Widget and Widget:GetActiveEntryCount() or 0
  local CacheCount = Widget and Widget:GetCacheCount() or 0
  local Pending = Widget and Widget:GetPendingCacheBuildCount() or 0
  local Mode = self.TickHandle and "CONTINUOUS" or "BURST"
  local DistributionNames = {
    "CENTER",
    "RECTANGLE",
    "CIRCLE"
  }
  local NumberName = 2 == self.Config.NumberMode and "WHITELIST" or "RANGE"
  local Range = self.RangePresets[self.Config.RangeIndex]
  local Values = self.WhitelistPresets[self.Config.WhitelistIndex]
  self:_SetText("Text_Mode", string.format("MODE  %s | interval %.2fs | per tick %d | burst %d", Mode, self.Config.Interval, self.Config.ContinuousPerTick, self.Config.BurstCount))
  self:_SetText("Text_Distribution", string.format("DISTRIBUTION  %s | spread %.0f%%", DistributionNames[self.Config.Distribution], 1 == self.Config.DistributionSize and 100 or 2 == self.Config.DistributionSize and 65 or 35))
  self:_SetText("Text_NumberConfig", string.format("NUMBER  %s | range %d..%d | values %s | seed %s/%d", NumberName, Range[1], Range[2], table.concat(Values, ","), self.Config.Seeded and "ON" or "OFF", self.Config.Seed))
  self:_SetText("Text_Stats", string.format("STATS  produced %d | rejected %d | active %d | cache %d | pending %d", self.Stats.Produced, self.Stats.Rejected, Active, CacheCount, Pending))
  self:_SetText("Text_Last", self.LastValue and string.format("LAST  value=%d | position=(%.0f, %.0f)", self.LastValue, self.LastPosition.X, self.LastPosition.Y) or "LAST  Ready")
  self:_SetText("Text_Log", #self.EventLog > 0 and "EVENT LOG\n" .. table.concat(self.EventLog, "\n") or [[
EVENT LOG
No events yet.]])
end

function c_UMG_BattleNumericTest_Main:_OnStartContinuous(DelegateID)
  self:_StartContinuous()
end

function c_UMG_BattleNumericTest_Main:_OnStopContinuous(DelegateID)
  self:_StopContinuous()
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnBurst(DelegateID)
  self:_StopContinuous()
  self.Config.Mode = 2
  self.Stats.BurstRuns = self.Stats.BurstRuns + 1
  self:_ProduceBatch(self.Config.BurstCount, "BURST")
end

function c_UMG_BattleNumericTest_Main:_OnClear(DelegateID)
  self:_ResetRuntime(true)
  self:_AppendLog("CLEAR")
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnMode(DelegateID)
  if self.TickHandle then
    self:_StopContinuous()
  else
    self:_StartContinuous()
  end
end

function c_UMG_BattleNumericTest_Main:_OnDistribution(DelegateID)
  self.Config.Distribution = self.Config.Distribution % 3 + 1
  self:_AppendLog("DISTRIBUTION " .. self.Config.Distribution)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnSpread(DelegateID)
  self.Config.DistributionSize = self.Config.DistributionSize % 3 + 1
  self:_AppendLog("SPREAD " .. self.Config.DistributionSize)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnNumberMode(DelegateID)
  self.Config.NumberMode = 1 == self.Config.NumberMode and 2 or 1
  self:_AppendLog(2 == self.Config.NumberMode and "NUMBER WHITELIST" or "NUMBER RANGE")
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnRange(DelegateID)
  self.Config.RangeIndex = self.Config.RangeIndex % #self.RangePresets + 1
  self:_AppendLog(string.format("RANGE %d..%d", self.RangePresets[self.Config.RangeIndex][1], self.RangePresets[self.Config.RangeIndex][2]))
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnWhitelist(DelegateID)
  self.Config.WhitelistIndex = self.Config.WhitelistIndex % #self.WhitelistPresets + 1
  self:_AppendLog("WHITELIST " .. table.concat(self.WhitelistPresets[self.Config.WhitelistIndex], ","))
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnBurstCount(DelegateID)
  self.Config.BurstCount = 12 == self.Config.BurstCount and 32 or 32 == self.Config.BurstCount and 100 or 12
  self:_AppendLog("BURST COUNT " .. self.Config.BurstCount)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnContinuousCount(DelegateID)
  self.Config.ContinuousPerTick = 1 == self.Config.ContinuousPerTick and 4 or 4 == self.Config.ContinuousPerTick and 16 or 1
  self:_AppendLog("CONTINUOUS COUNT " .. self.Config.ContinuousPerTick)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnSeed(DelegateID)
  self.Config.Seeded = not self.Config.Seeded
  if self.Config.Seeded then
    self.Config.Seed = self.Config.Seed == 1337 and 2026 or self.Config.Seed == 2026 and 42 or 1337
  end
  self:_ResetRandom()
  self:_AppendLog(self.Config.Seeded and "SEEDED RANDOM ON" or "SEEDED RANDOM OFF")
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:_OnInterval(DelegateID)
  self.Config.Interval = self.Config.Interval == 0.08 and 0.2 or self.Config.Interval == 0.2 and 0.02 or 0.08
  self:_AppendLog(string.format("INTERVAL %.2fs", self.Config.Interval))
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:SetNumberRange(MinValue, MaxValue)
  MinValue = math.floor(_toNumber(MinValue, 10))
  MaxValue = math.floor(_toNumber(MaxValue, 999))
  if MinValue > MaxValue then
    MinValue, MaxValue = MaxValue, MinValue
  end
  self.RangePresets[1] = {MinValue, MaxValue}
  self.Config.RangeIndex = 1
  self.Config.NumberMode = 1
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:SetWhitelistValues(Values)
  if type(Values) ~= "table" or 0 == #Values then
    return false
  end
  local Parsed = {}
  for _, Value in ipairs(Values) do
    local Number = tonumber(Value)
    if nil ~= Number then
      Parsed[#Parsed + 1] = math.floor(Number)
    end
  end
  if 0 == #Parsed then
    return false
  end
  self.WhitelistPresets[1] = Parsed
  self.Config.WhitelistIndex = 1
  self.Config.NumberMode = 2
  self:_Refresh()
  return true
end

function c_UMG_BattleNumericTest_Main:SetDistribution(DistributionMode, SpreadLevel)
  self.Config.Distribution = _clamp(math.floor(_toNumber(DistributionMode, 2)), 1, 3)
  self.Config.DistributionSize = _clamp(math.floor(_toNumber(SpreadLevel, 1)), 1, 3)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:SetBurstCount(Count)
  self.Config.BurstCount = _clamp(math.floor(_toNumber(Count, 12)), 1, 1000)
  self:_Refresh()
end

function c_UMG_BattleNumericTest_Main:SetContinuousProfile(PerTick, Interval)
  self.Config.ContinuousPerTick = _clamp(math.floor(_toNumber(PerTick, 1)), 1, 1000)
  self.Config.Interval = math.max(0.001, _toNumber(Interval, 0.08))
  self:_Refresh()
end

return c_UMG_BattleNumericTest_Main
