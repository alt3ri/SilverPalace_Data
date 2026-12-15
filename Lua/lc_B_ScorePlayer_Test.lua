local lc_B_ScorePlayer_Test = {}
local ScorePlayerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScorePlayer")

function lc_B_ScorePlayer_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

local function MakeStep(overrides)
  local step = {
    Phase = "C",
    Type = "MockType",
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
    MakeStep({Type = "TypeA", ChipsDelta = 10}),
    MakeStep({Type = "TypeB", MultDelta = 5}),
    MakeStep({Type = "TypeA", ChipsDelta = 20}),
    MakeStep({Type = "TypeC", MultFactor = 2.0})
  }
end

local function MakeImmediateHandler(events)
  return {
    Timeout = 5,
    OnEnter = function(_, step)
      table.insert(events, {
        phase = "Enter",
        type = step.Type,
        liveChips = step.LiveChips,
        liveMult = step.LiveMult
      })
    end,
    IsDone = function(_, _)
      return true
    end,
    OnLeave = function(_, step)
      table.insert(events, {
        phase = "Leave",
        type = step.Type
      })
    end
  }
end

local function MakeDelayedHandler(ticksToComplete, events)
  return {
    Timeout = 100,
    OnEnter = function(_, step)
      step._tickCount = 0
      table.insert(events, {
        phase = "Enter",
        type = step.Type
      })
    end,
    IsDone = function(_, step)
      step._tickCount = step._tickCount + 1
      return step._tickCount >= ticksToComplete
    end,
    OnLeave = function(_, step)
      table.insert(events, {
        phase = "Leave",
        type = step.Type,
        ticks = step._tickCount
      })
    end
  }
end

local function MakeNeverDoneHandler(events)
  return {
    Timeout = 0.5,
    OnEnter = function(_, step)
      table.insert(events, {
        phase = "Enter",
        type = step.Type
      })
    end,
    IsDone = function(_, _)
      return false
    end,
    OnLeave = function(_, step)
      table.insert(events, {
        phase = "Leave",
        type = step.Type
      })
    end
  }
end

function lc_B_ScorePlayer_Test:Test_Tick()
  local steps = MakeMockSteps()
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:RegisterHandler("TypeA", MakeImmediateHandler(events))
  player:RegisterHandler("TypeB", MakeImmediateHandler(events))
  player:RegisterHandler("TypeC", MakeImmediateHandler(events))
  player:Start()
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Tick_AllStepsFinished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Tick_EventCount", 8, #events) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Tick_FinalChips", 30, player.LiveChips) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Tick_FinalMult", 10, player.LiveMult) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:Test_Polling()
  local steps = {
    MakeStep({Type = "Slow", ChipsDelta = 100})
  }
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:RegisterHandler("Slow", MakeDelayedHandler(3, events))
  player:Start()
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Polling_AfterTick1_NotFinished", not player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Polling_AfterTick2_NotFinished", not player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Polling_AfterTick3_Finished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Polling_LeaveTickCount", 3, events[#events].ticks) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:Test_Skip()
  do
    local steps = MakeMockSteps()
    local events = {}
    local player = ScorePlayerCls.New(steps)
    player:RegisterHandler("TypeA", MakeNeverDoneHandler(events))
    player:RegisterHandler("TypeB", MakeNeverDoneHandler(events))
    player:RegisterHandler("TypeC", MakeNeverDoneHandler(events))
    player:Start()
    player:Tick(0.016)
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertTrue("Skip_BeforeAdvance_NotFinished", not player:IsFinished()) then
      self.PassedTests = self.PassedTests + 1
    end
    player:Advance()
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("Skip_AfterAdvance_GroupCursor", 1, player.GroupCursor) then
      self.PassedTests = self.PassedTests + 1
    end
    self.TotalTests = self.TotalTests + 1
    local leaveCount = 0
    for _, e in ipairs(events) do
      if e.phase == "Leave" then
        leaveCount = leaveCount + 1
      end
    end
    if self.UnitTestSubSystem:AssertEqual("Skip_AfterAdvance_LeaveCount", 1, leaveCount) then
      self.PassedTests = self.PassedTests + 1
    end
  end
  do
    local steps = MakeMockSteps()
    local events = {}
    local player = ScorePlayerCls.New(steps)
    player:RegisterHandler("TypeA", MakeNeverDoneHandler(events))
    player:RegisterHandler("TypeB", MakeNeverDoneHandler(events))
    player:RegisterHandler("TypeC", MakeNeverDoneHandler(events))
    player:Start()
    player:SkipAll()
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertTrue("SkipAll_Finished", player:IsFinished()) then
      self.PassedTests = self.PassedTests + 1
    end
    self.TotalTests = self.TotalTests + 1
    if self.UnitTestSubSystem:AssertEqual("SkipAll_EventCount", 8, #events) then
      self.PassedTests = self.PassedTests + 1
    end
  end
end

function lc_B_ScorePlayer_Test:Test_Timeout()
  local steps = {
    MakeStep({Type = "Stuck", ChipsDelta = 7})
  }
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:RegisterHandler("Stuck", MakeNeverDoneHandler(events))
  player:Start()
  player:Tick(0.2)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Timeout_BeforeTimeout_NotFinished", not player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  player:Tick(0.4)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Timeout_AfterTimeout_Finished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:Test_Grouper()
  local steps = {
    MakeStep({Type = "TypeA", ChipsDelta = 1}),
    MakeStep({Type = "TypeA", ChipsDelta = 2}),
    MakeStep({Type = "TypeA", ChipsDelta = 3}),
    MakeStep({Type = "TypeB", ChipsDelta = 100})
  }
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:SetStepGrouper(function(s)
    local groups, i = {}, 1
    while i <= #s do
      if s[i].Type == "TypeA" then
        local g = {
          steps = {}
        }
        while i <= #s and s[i].Type == "TypeA" do
          table.insert(g.steps, s[i])
          i = i + 1
        end
        table.insert(groups, g)
      else
        table.insert(groups, {
          steps = {
            s[i]
          }
        })
        i = i + 1
      end
    end
    return groups
  end)
  player:RegisterHandler("TypeA", MakeDelayedHandler(2, events))
  player:RegisterHandler("TypeB", MakeImmediateHandler(events))
  player:Start()
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  local enterCount = 0
  for _, e in ipairs(events) do
    if e.phase == "Enter" and "TypeA" == e.type then
      enterCount = enterCount + 1
    end
  end
  if self.UnitTestSubSystem:AssertEqual("Grouper_3TypeA_EnterCount", 3, enterCount) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Grouper_AfterTick1_GroupCursor", 0, player.GroupCursor) then
    self.PassedTests = self.PassedTests + 1
  end
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Grouper_AfterTick2_Finished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:Test_NoHandler()
  local steps = MakeMockSteps()
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:RegisterHandler("TypeA", MakeImmediateHandler(events))
  player:Start()
  player:Tick(0.016)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("NoHandler_Finished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("NoHandler_EventCount", 4, #events) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("NoHandler_FinalChips", 30, player.LiveChips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:Test_PlayAll()
  local steps = MakeMockSteps()
  local events = {}
  local player = ScorePlayerCls.New(steps)
  player:RegisterHandler("TypeA", MakeImmediateHandler(events))
  player:RegisterHandler("TypeB", MakeImmediateHandler(events))
  player:RegisterHandler("TypeC", MakeImmediateHandler(events))
  local spyCalls = 0
  player:SetGlobalSpy(function(_, _)
    spyCalls = spyCalls + 1
  end)
  player:PlayAll()
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("PlayAll_Finished", player:IsFinished()) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("PlayAll_NoHandlerEvents", 0, #events) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("PlayAll_SpyCalls", 4, spyCalls) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("PlayAll_FinalChips", 30, player.LiveChips) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("PlayAll_FinalMult", 10, player.LiveMult) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ScorePlayer_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== ScorePlayer \229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_Tick()
  self:Test_Polling()
  self:Test_Skip()
  self:Test_Timeout()
  self:Test_Grouper()
  self:Test_NoHandler()
  self:Test_PlayAll()
  local passRate = self.PassedTests / math.max(1, self.TotalTests) * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== ScorePlayer \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_ScorePlayer_Test)
