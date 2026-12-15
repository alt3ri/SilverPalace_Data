local C = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FallViewEntranceTest/ControllerBase/c_UMG_FallViewEntranceTest_Main_Base")
local PREFIX = "[FallViewEntranceTest]"
local COUNTS, BUDGETS, DELAYS, INTERVALS = {
  100,
  1000,
  10000,
  0
}, {
  1,
  4,
  16,
  0
}, {
  0,
  0.25,
  1
}, {
  0.05,
  0.2,
  0
}
local PHASES = {
  [0] = "Idle",
  "Waiting",
  "Scheduling",
  "Draining",
  "Completed",
  "Cancelled"
}

function C:OnInitialize()
  self.Handles, self.Log, self.Finished = {}, {}, {Uni = 0, Custom = 0}
  self.Sequence, self.CountChoice, self.BudgetChoice = 0, 1, 1
  self.DelayChoice, self.IntervalChoice, self.GroupChoice = 1, 1, 1
  self.FirstTime, self.PerfMode, self.ListsHidden = false, false, false
end

function C:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "FallViewEntranceTest")
  self:_Bind()
  self:_RefreshText()
end

function C:_Unbind()
  for _, Handle in ipairs(self.Handles or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.Handles = {}
end

function C:OnHidden()
  self:_Unbind()
  _SP.SPUtil.ShowMouseCursor(false, "FallViewEntranceTest")
end

function C:OnUnInitialize()
  self:OnHidden()
end

function C:_Lists()
  return {
    Uni = self.WidgetBP.UniList,
    Custom = self.WidgetBP.CustomList
  }
end

function C:_SetText(Name, Text)
  local Widget = self.WidgetBP and self.WidgetBP[Name]
  if Widget then
    Widget:SetText(Text)
  end
end

function C:_Append(Text)
  if self.PerfMode then
    return
  end
  self.Sequence = self.Sequence + 1
  table.insert(self.Log, string.format("#%04d %s", self.Sequence, Text))
  if #self.Log > 12 then
    table.remove(self.Log, 1)
  end
  _SP.Logger.LogWithGFrameNumber(PREFIX .. " " .. self.Log[#self.Log])
  self:_SetText("Text_Log", table.concat(self.Log, "\n"))
end

function C:_RefreshText()
  self:_SetText("Text_Settings", string.format("Count=%d Budget=%d Group=%s Interval=%.2f Delay=%.2f %s Perf=%s", COUNTS[self.CountChoice], BUDGETS[self.BudgetChoice], ({
    "Num 1 (item budget)",
    "Num 4 (item budget)",
    "Line (new rows: 1/frame; retained rows reused; Budget=0 unbatched)"
  })[self.GroupChoice], INTERVALS[self.IntervalChoice], DELAYS[self.DelayChoice], self.FirstTime and "FirstTime" or "EveryTime", tostring(self.PerfMode)))
  for Name, List in pairs(self:_Lists()) do
    if List then
      local S = List:GetOrderAnimSnapshot()
      self:_SetText("Text_" .. Name .. "State", string.format([[
%s Session=%d %s Pending=%d Playing=%d
Processed=%d Started=%d Settled=%d Skipped=%d
Visits=%d EndPose=%d Timer=%d Ticker=%d Result=%s Finished=%d]], Name, S.Session, PHASES[tonumber(S.Phase)] or tostring(S.Phase), S.Pending, S.Playing, S.Processed, S.Started, S.Settled, S.Skipped, S.CandidateVisits, S.EndPoseEvaluations, S.TimerCount, S.TickerCount, tostring(S.LastResult), self.Finished[Name]))
    end
  end
end

function C:_Keep(Handle)
  if Handle then
    table.insert(self.Handles, Handle)
  end
end

function C:_Bind()
  if #self.Handles > 0 then
    return
  end
  local Actions = {
    Button_Refresh = function()
      self:_ApplyAndRefresh()
    end,
    Button_Replay = function()
      self:_Replay()
    end,
    Button_Count = function()
      self.CountChoice = self.CountChoice % #COUNTS + 1
      self:_RefreshText()
    end,
    Button_Budget = function()
      self.BudgetChoice = self.BudgetChoice % #BUDGETS + 1
      self:_RefreshText()
    end,
    Button_Group = function()
      self.GroupChoice = self.GroupChoice % 3 + 1
      self:_RefreshText()
    end,
    Button_Delay = function()
      self.DelayChoice = self.DelayChoice % #DELAYS + 1
      self:_RefreshText()
    end,
    Button_Interval = function()
      self.IntervalChoice = self.IntervalChoice % #INTERVALS + 1
      self:_RefreshText()
    end,
    Button_PlayTimes = function()
      self.FirstTime = not self.FirstTime
      self:_RefreshText()
    end,
    Button_Top = function()
      for _, L in pairs(self:_Lists()) do
        L:ScrollToTop()
      end
    end,
    Button_Bottom = function()
      for _, L in pairs(self:_Lists()) do
        L:ScrollToBottom(false)
      end
    end,
    Button_Hide = function()
      self.ListsHidden = not self.ListsHidden
      for _, L in pairs(self:_Lists()) do
        L:SetVisibility(self.ListsHidden and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self:_Append(self.ListsHidden and "hidden/cancel" or "shown/no new request")
      self:_RefreshText()
    end,
    Button_Perf = function()
      self.PerfMode = not self.PerfMode
      self:_Unbind()
      self:_Bind()
      self:_RefreshText()
    end,
    Button_Snapshot = function()
      self:_RefreshText()
    end,
    Button_ClearLog = function()
      self.Log = {}
      self:_SetText("Text_Log", "")
    end
  }
  for Name, Action in pairs(Actions) do
    local Button = self.WidgetBP[Name]
    if Button then
      self:_Keep(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, function(Self, DelegateID)
        Action()
      end))
    end
  end
  if self.PerfMode then
    return
  end
  for Name, List in pairs(self:_Lists()) do
    self:_Keep(_SP.DelegateEntry:RegisterMulticastCPPDelegate(List.BP_OnOrderAnimStateChanged, self, function(Self, DelegateID)
      Self:_RefreshText()
    end))
    self:_Keep(_SP.DelegateEntry:RegisterMulticastCPPDelegate(List.BP_OnPlayOrderAnimFinished, self, function(Self, DelegateID)
      Self.Finished[Name] = Self.Finished[Name] + 1
      Self:_Append(Name .. " finished")
      Self:_RefreshText()
    end))
    self:_Keep(_SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(List.BP_OnEntryGenerated, self, function(Self, DelegateID, Index, Widget)
      Self:_Append(Name .. " generated index=" .. tostring(Index))
      if Widget.Text_Index then
        Widget.Text_Index:SetText(Name .. " #" .. tostring(Index))
      end
    end))
  end
end

function C:_Configure()
  for _, L in pairs(self:_Lists()) do
    L.AnimIntervalNumType = 3 == self.GroupChoice and UE.EAnimIntervalNumType.Line or UE.EAnimIntervalNumType.Num
    L.AnimIntervalNum = 2 == self.GroupChoice and 4 or 1
    L:SetEntryGenerationBudget(BUDGETS[self.BudgetChoice])
    L.AnimDelayTime, L.DelayStartAnimTime = INTERVALS[self.IntervalChoice], DELAYS[self.DelayChoice]
    L.AnimPlayTimesType = self.FirstTime and UE.EAnimPlayTimesType.FirstTime or UE.EAnimPlayTimesType.EveryTime
  end
end

function C:_ApplyAndRefresh()
  self:_Configure()
  local Count = COUNTS[self.CountChoice]
  local Entries = UE.TArray(0)
  for I = 0, Count - 1 do
    Entries:Add(I % 4)
  end
  self.WidgetBP.CustomList:SetEntryList(Entries)
  self.WidgetBP.UniList:BP_ResetItems(Count)
  self:_Append("refresh count=" .. Count)
  if not self.PerfMode then
    self:_RefreshText()
  end
end

function C:_Replay()
  self:_Configure()
  for _, L in pairs(self:_Lists()) do
    L:PlayAnimationAndAudioByDelay(INTERVALS[self.IntervalChoice], -1, DELAYS[self.DelayChoice])
  end
  self:_Append("explicit replay")
  if not self.PerfMode then
    self:_RefreshText()
  end
end

return C
