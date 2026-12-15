local lc_B_ScoreAnimDirector_Test = {}
local DirectorCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreAnimDirector")
local CalcStepType = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

function lc_B_ScoreAnimDirector_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

local function MakeStep(overrides)
  local step = {
    Phase = "C",
    Type = CalcStepType.HandRecognized,
    ChipsDelta = 0,
    MultDelta = 0,
    MultFactor = 1.0,
    Label = "mock"
  }
  if overrides then
    for k, v in pairs(overrides) do
      step[k] = v
    end
  end
  return step
end

local function MakeMockSteps()
  return {
    MakeStep({
      Type = CalcStepType.HandRecognized,
      ChipsDelta = 10,
      MultDelta = 2
    }),
    MakeStep({
      Type = CalcStepType.CardChips,
      ChipsDelta = 5
    }),
    MakeStep({
      Type = CalcStepType.JokerCardMult,
      MultDelta = 3
    }),
    MakeStep({
      Type = CalcStepType.FinalScore,
      MultFactor = 2.0
    })
  }
end

local function TickUntilFinished(director, maxTicks)
  for _ = 1, maxTicks do
    director:Tick(0.21)
    if director.State ~= "Playing" then
      return
    end
  end
end

function lc_B_ScoreAnimDirector_Test:Test_BindWidgetBinding_WriteFields()
  local director = DirectorCls.New()
  local wb = {}
  director:BindWidgetBinding(wb, {ChipsText = "Calc_Chips", MultText = "Calc_Mult"})
  director:Play(MakeMockSteps())
  TickUntilFinished(director, 20)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("BindWidgetBinding_ChipsWritten", wb.Calc_Chips ~= nil) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("BindWidgetBinding_MultWritten", wb.Calc_Mult ~= nil) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("BindWidgetBinding_FinalChips", 15, wb.Calc_Chips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:Test_NoBindSlot_SilentSkip()
  local director = DirectorCls.New()
  local wb = {}
  director:BindWidgetBinding(wb, {})
  local ok = pcall(function()
    director:Play(MakeMockSteps())
    TickUntilFinished(director, 20)
  end)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("NoBindSlot_NoError", ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("NoBindSlot_WbStillEmpty", next(wb) == nil) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:Test_OnCompleteCallback()
  local director = DirectorCls.New()
  local wb = {}
  director:BindWidgetBinding(wb, {ChipsText = "C", MultText = "M"})
  local called = false
  director:Play(MakeMockSteps(), function()
    called = true
  end)
  TickUntilFinished(director, 20)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("OnComplete_Fired", called) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("OnComplete_StateFinished", "Finished", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:Test_RegisterStepRenderer()
  local director = DirectorCls.New()
  local wb = {}
  director:BindWidgetBinding(wb, {
    ChipsText = "Chips",
    MultText = "Mult",
    ChipsDeltaText = "ChipsDelta"
  })
  local rendererCallCount = 0
  director:RegisterStepRenderer(CalcStepType.CardChips, function(self_, step, _slotMap)
    rendererCallCount = rendererCallCount + 1
    self_:_WriteSlot("ChipsDeltaText", step.ChipsDelta or 0)
  end)
  director:Play({
    MakeStep({
      Type = CalcStepType.CardChips,
      ChipsDelta = 7
    }),
    MakeStep({
      Type = CalcStepType.HandRecognized,
      ChipsDelta = 3
    })
  })
  TickUntilFinished(director, 10)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RegisterStepRenderer_Called", 1, rendererCallCount) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RegisterStepRenderer_WroteDelta", 7, wb.ChipsDelta) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RegisterStepRenderer_DefaultStillWritesChips", 10, wb.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:Test_EmptyCalcuSteps_ImmediateComplete()
  local director = DirectorCls.New()
  director:BindWidgetBinding({}, {ChipsText = "C", MultText = "M"})
  local called = false
  director:Play({}, function()
    called = true
  end)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Empty_OnCompleteCalledImmediately", called) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Empty_StateFinished", "Finished", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
  director = DirectorCls.New()
  director:BindWidgetBinding({}, {ChipsText = "C"})
  local called2 = false
  director:Play(nil, function()
    called2 = true
  end)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Nil_OnCompleteCalledImmediately", called2) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:Test_StepDurationTiming()
  local director = DirectorCls.New()
  local wb = {}
  director:BindWidgetBinding(wb, {ChipsText = "Chips", MultText = "Mult"})
  director:SetStepDuration(CalcStepType.HandRecognized, 0.2)
  director:SetStepDuration(CalcStepType.CardChips, 0.2)
  director:Play({
    MakeStep({
      Type = CalcStepType.HandRecognized,
      ChipsDelta = 100
    }),
    MakeStep({
      Type = CalcStepType.CardChips,
      ChipsDelta = 50
    })
  })
  director:Tick(0.1)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Timing_AfterShortTick_FirstStepShown", 100, wb.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Timing_AfterShortTick_StillPlaying", "Playing", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
  director:Tick(0.15)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Timing_AfterEnoughTime_SecondStepShown", 150, wb.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScoreAnimDirector_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== ScoreAnimDirector \229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_BindWidgetBinding_WriteFields()
  self:Test_NoBindSlot_SilentSkip()
  self:Test_OnCompleteCallback()
  self:Test_RegisterStepRenderer()
  self:Test_EmptyCalcuSteps_ImmediateComplete()
  self:Test_StepDurationTiming()
  local passRate = self.PassedTests / math.max(1, self.TotalTests) * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== ScoreAnimDirector \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_ScoreAnimDirector_Test)
