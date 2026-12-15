local Rules = {}
local Model = {}
Model.__index = Model
local Types = {
  Start = true,
  End = true,
  Color = true,
  Shape = true,
  Operation = true,
  Blocked = true,
  Reward = true,
  Cost = true,
  Direction = true,
  PortalIn = true,
  PortalOut = true,
  Key = true,
  Lock = true
}
local StyleTypes = {
  Color = true,
  Shape = true,
  Operation = true
}

local function integer(N)
  return type(N) == "number" and N == N and N ~= math.huge and N ~= -math.huge and 0 == N % 1
end

local function key(X, Y)
  return string.format("%d:%d", X, Y)
end

local function same(A, B)
  return type(A) == "table" and type(B) == "table" and A.X == B.X and A.Y == B.Y
end

local function copy(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Result = {}
  for K, V in pairs(Value) do
    Result[K] = copy(V)
  end
  return Result
end

local function text(Value)
  return type(Value) == "string" and #Value > 0
end

local function array(Value)
  if type(Value) ~= "table" then
    return false
  end
  local Count = 0
  for Index in pairs(Value) do
    if not integer(Index) or Index < 1 or Index > #Value then
      return false
    end
    Count = Count + 1
  end
  return Count == #Value
end

local function inside(Config, Cell)
  return type(Cell) == "table" and integer(Cell.X) and integer(Cell.Y) and Cell.X >= 0 and Cell.Y >= 0 and Cell.X < Config.GridSize and Cell.Y < Config.GridSize
end

local function matches(Cell, Target)
  if not Cell then
    return false
  end
  for K, V in pairs(Target) do
    if Cell[K] ~= V then
      return false
    end
  end
  return true
end

local function fail(Code, Details)
  return nil, {Code = Code, Details = Details}
end

local function validTarget(Target)
  if type(Target) ~= "table" or next(Target) == nil then
    return false
  end
  for K, V in pairs(Target) do
    if "Id" ~= K and "Type" ~= K and "StyleId" ~= K and "PairId" ~= K then
      return false
    end
    if not text(V) then
      return false
    end
    if "Type" == K and not Types[V] then
      return false
    end
  end
  return true
end

function Rules.ValidateConfig(Config)
  if type(Config) ~= "table" then
    return fail("ConfigType")
  end
  if not integer(Config.GridSize) or Config.GridSize < 4 or Config.GridSize > 10 then
    return fail("GridSize")
  end
  if not text(Config.LevelId) then
    return fail("LevelId")
  end
  if not integer(Config.InitialEnergy) or Config.InitialEnergy < 0 then
    return fail("InitialEnergy")
  end
  local Policy = Config.Policy
  if type(Policy) ~= "table" then
    return fail("PolicyRequired")
  end
  for _, Name in ipairs({
    "ChargeStart",
    "ChargeEnd",
    "StopAtEnd"
  }) do
    if type(Policy[Name]) ~= "boolean" then
      return fail("PolicyRequired", Name)
    end
  end
  if Policy.EnergyCap ~= false and (not integer(Policy.EnergyCap) or Policy.EnergyCap < Config.InitialEnergy) then
    return fail("PolicyRequired", "EnergyCap: false or a cap >= initial balance")
  end
  if Policy.Affordability ~= "Gross" and Policy.Affordability ~= "Net" then
    return fail("PolicyRequired", "Affordability")
  end
  if Policy.PortalExitEntry ~= "AllowNormal" and Policy.PortalExitEntry ~= "TeleportOnly" then
    return fail("PolicyRequired", "PortalExitEntry")
  end
  if Policy.StarComparison ~= "Inclusive" and Policy.StarComparison ~= "Exclusive" then
    return fail("PolicyRequired", "StarComparison")
  end
  if Policy.BelowOneStar ~= "RejectSubmit" and Policy.BelowOneStar ~= "AwardOne" then
    return fail("PolicyRequired", "BelowOneStar")
  end
  if Policy.Rollback ~= "FullPath" then
    return fail("PolicyRequired", "Rollback=FullPath (other policies not implemented)")
  end
  if not array(Config.StarThresholds) or 3 ~= #Config.StarThresholds then
    return fail("StarThresholds")
  end
  for Index, Threshold in ipairs(Config.StarThresholds) do
    if not integer(Threshold) or Threshold < 0 or Index > 1 and Threshold <= Config.StarThresholds[Index - 1] then
      return fail("StarThresholds")
    end
  end
  if not array(Config.Cells) then
    return fail("Cells")
  end
  local Cells, Ids, Pairs, Start, Finish, AvailableStyles = {}, {}, {}, nil, nil, {}
  for _, Cell in ipairs(Config.Cells) do
    if not inside(Config, Cell) then
      return fail("CellCoordinates")
    end
    if not text(Cell.Id) or Ids[Cell.Id] then
      return fail("CellId", Cell.Id)
    end
    if not Types[Cell.Type] then
      return fail("CellType", Cell.Type)
    end
    local K = key(Cell.X, Cell.Y)
    if Cells[K] then
      return fail("CellOverlap", K)
    end
    Cells[K], Ids[Cell.Id] = Cell, true
    if Cell.Type == "Start" then
      if Start then
        return fail("StartCount")
      end
      Start = Cell
    elseif Cell.Type == "End" then
      if Finish then
        return fail("EndCount")
      end
      Finish = Cell
    end
    if StyleTypes[Cell.Type] then
      if not text(Cell.StyleId) then
        return fail("StyleId", Cell.Id)
      end
      AvailableStyles[Cell.StyleId] = (AvailableStyles[Cell.StyleId] or 0) + 1
    end
    if Cell.Type == "Direction" then
      if not array(Cell.Directions) or 0 == #Cell.Directions or #Cell.Directions > 4 then
        return fail("Directions", Cell.Id)
      end
      local Seen = {}
      for _, Direction in ipairs(Cell.Directions) do
        if not (type(Direction) == "table" and integer(Direction.X) and integer(Direction.Y)) or 1 ~= math.abs(Direction.X) + math.abs(Direction.Y) or Seen[key(Direction.X, Direction.Y)] then
          return fail("Directions", Cell.Id)
        end
        Seen[key(Direction.X, Direction.Y)] = true
      end
    end
    if Cell.Type == "PortalIn" or Cell.Type == "PortalOut" or Cell.Type == "Key" or Cell.Type == "Lock" then
      if not text(Cell.PairId) then
        return fail("PairId", Cell.Id)
      end
      local Family = (Cell.Type == "Key" or Cell.Type == "Lock") and "Key" or "Portal"
      Pairs[Family] = Pairs[Family] or {}
      local Pair = Pairs[Family][Cell.PairId] or {}
      if Pair[Cell.Type] then
        return fail("PairDuplicate", Cell.PairId)
      end
      Pair[Cell.Type], Pairs[Family][Cell.PairId] = Cell, Pair
    end
  end
  if not Start then
    return fail("StartCount")
  end
  if not Finish then
    return fail("EndCount")
  end
  for Family, Groups in pairs(Pairs) do
    local Count = 0
    for Id, Pair in pairs(Groups) do
      Count = Count + 1
      if not ("Key" ~= Family or Pair.Key and Pair.Lock) or "Portal" == Family and (not Pair.PortalIn or not Pair.PortalOut) then
        return fail("PairIncomplete", Id)
      end
    end
    if Count > 3 then
      return fail("PairCount", Family)
    end
  end
  if not array(Config.StyleRequirements) then
    return fail("StyleRequirements")
  end
  local RequiredTotal, RequiredCounts = 0, {}
  for _, Goal in ipairs(Config.StyleRequirements) do
    if not (type(Goal) == "table" and text(Goal.StyleId) and integer(Goal.Count)) or Goal.Count < 1 then
      return fail("StyleRequirements")
    end
    RequiredTotal = RequiredTotal + Goal.Count
    RequiredCounts[Goal.StyleId] = (RequiredCounts[Goal.StyleId] or 0) + Goal.Count
  end
  if RequiredTotal < 2 or RequiredTotal > 10 then
    return fail("StyleRequirementCount")
  end
  for Id, Count in pairs(RequiredCounts) do
    if Count > (AvailableStyles[Id] or 0) then
      return fail("StyleUnavailable", Id)
    end
  end
  if not array(Config.SpecialRequirements) or #Config.SpecialRequirements > 5 then
    return fail("SpecialRequirements")
  end
  for _, Goal in ipairs(Config.SpecialRequirements) do
    if type(Goal) ~= "table" or not validTarget(Goal.Target) then
      return fail("SpecialTarget")
    end
    if Goal.Kind ~= "Visit" and Goal.Kind ~= "Avoid" and Goal.Kind ~= "First" and Goal.Kind ~= "Last" then
      return fail("SpecialKind")
    end
    if Goal.When ~= "Immediate" and Goal.When ~= "AtEnd" and Goal.When ~= "StylesComplete" then
      return fail("SpecialWhen")
    end
    local TargetCount = 0
    for _, Cell in ipairs(Config.Cells) do
      if matches(Cell, Goal.Target) then
        TargetCount = TargetCount + 1
      end
    end
    if 0 == TargetCount then
      return fail("SpecialTargetUnavailable")
    end
    if Goal.Kind == "Visit" and (not integer(Goal.Count) or Goal.Count < 1) then
      return fail("SpecialCount")
    end
    if Goal.Kind == "Visit" and TargetCount < Goal.Count then
      return fail("SpecialCountUnavailable")
    end
    if Goal.Kind == "First" or Goal.Kind == "Last" then
      if not array(Goal.ScopeTypes) or 0 == #Goal.ScopeTypes then
        return fail("SpecialScope")
      end
      local Scope, TargetInScope = {}, false
      for _, Type in ipairs(Goal.ScopeTypes) do
        if not Types[Type] or Scope[Type] then
          return fail("SpecialScope")
        end
        Scope[Type] = true
      end
      for _, Cell in ipairs(Config.Cells) do
        if Scope[Cell.Type] and matches(Cell, Goal.Target) then
          TargetInScope = true
        end
      end
      if not TargetInScope then
        return fail("SpecialTargetOutsideScope")
      end
    end
  end
  return {
    Cells = Cells,
    Pairs = Pairs,
    Start = Start,
    Finish = Finish,
    StyleTotal = RequiredTotal
  }
end

local function directionAllows(Cell, DX, DY)
  if not Cell or Cell.Type ~= "Direction" then
    return true
  end
  for _, Direction in ipairs(Cell.Directions) do
    if Direction.X == DX and Direction.Y == DY then
      return true
    end
  end
  return false
end

local function score(Config, Energy)
  local Stars = 0
  for Index, Threshold in ipairs(Config.StarThresholds) do
    if Config.Policy.StarComparison == "Inclusive" and Threshold <= Energy or Config.Policy.StarComparison == "Exclusive" and Threshold < Energy then
      Stars = Index
    end
  end
  return Stars
end

local function evaluate(Config, Compiled, Route)
  if not array(Route) or 0 == #Route or #Route > Config.GridSize * Config.GridSize or not same(Route[1], Compiled.Start) then
    return fail("RouteStart")
  end
  local State = {
    Energy = Config.InitialEnergy,
    EnergySpent = 0,
    EnergyRecovered = 0,
    Visited = {},
    Keys = {},
    StyleCounts = {},
    StyleVisitCount = 0,
    StyleCompleted = 0,
    StyleTotal = Compiled.StyleTotal,
    StyleResults = {},
    SpecialResults = {},
    SpecialCompleted = 0,
    PortalPairs = {},
    Activated = {},
    AtEnd = false
  }
  local VisitedSpecials, ExpectedExit = {}
  for Index, Node in ipairs(Route) do
    if not inside(Config, Node) then
      return fail("OutOfBounds", Index)
    end
    local K = key(Node.X, Node.Y)
    if State.Visited[K] then
      return fail("Intersection", Index)
    end
    local Cell, Previous = Compiled.Cells[K], Route[Index - 1]
    local IsPortalExit = nil ~= ExpectedExit
    if IsPortalExit then
      if not same(Node, ExpectedExit) then
        return fail("PortalExitMismatch", Index)
      end
      ExpectedExit = nil
    elseif Previous then
      local PreviousCell = Compiled.Cells[key(Previous.X, Previous.Y)]
      if PreviousCell and PreviousCell.Type == "End" and Config.Policy.StopAtEnd then
        return fail("EndStopped", Index)
      end
      local DX, DY = Node.X - Previous.X, Node.Y - Previous.Y
      if 1 ~= math.abs(DX) + math.abs(DY) then
        return fail("NotAdjacent", Index)
      end
      if not directionAllows(PreviousCell, DX, DY) then
        return fail("DirectionOut", Index)
      end
      if not directionAllows(Cell, DX, DY) then
        return fail("DirectionIn", Index)
      end
    end
    if Cell and Cell.Type == "Blocked" then
      return fail("Blocked", Index)
    end
    if Cell and Cell.Type == "Lock" and not State.Keys[Cell.PairId] then
      return fail("Locked", Cell.PairId)
    end
    if Cell and Cell.Type == "PortalOut" and not IsPortalExit and Config.Policy.PortalExitEntry == "TeleportOnly" then
      return fail("PortalExitEntry", Index)
    end
    local BaseCost = 1 == Index and (Config.Policy.ChargeStart and 1 or 0) or 1
    if Index > 1 and Cell and Cell.Type == "End" and not Config.Policy.ChargeEnd then
      BaseCost = 0
    end
    local ExtraCost = Cell and Cell.Type == "Cost" and 2 or 0
    local Reward = Cell and Cell.Type == "Reward" and 2 or 0
    local Cost = BaseCost + ExtraCost
    if not IsPortalExit then
      local Required = Cost
      if Cell and Cell.Type == "PortalIn" then
        local Pair = Compiled.Pairs.Portal[Cell.PairId]
        ExpectedExit = Pair.PortalOut
        if State.Visited[key(ExpectedExit.X, ExpectedExit.Y)] then
          return fail("PortalExitOccupied", Cell.PairId)
        end
        Required = Required + 1
      end
      if Index > 1 and State.Energy <= 0 then
        return fail("NoEnergy", Index)
      end
      if Config.Policy.Affordability == "Net" then
        Required = math.max(0, Required - Reward)
      end
      if Required > State.Energy then
        return fail("InsufficientEnergy", Index)
      end
    end
    State.Energy, State.EnergySpent = State.Energy - Cost, State.EnergySpent + Cost
    if Reward > 0 then
      local Before = State.Energy
      State.Energy = State.Energy + Reward
      if false ~= Config.Policy.EnergyCap then
        State.Energy = math.min(State.Energy, Config.Policy.EnergyCap)
      end
      State.EnergyRecovered = State.EnergyRecovered + (State.Energy - Before)
    end
    State.Visited[K] = true
    if Cell then
      State.Activated[Cell.Id] = true
      VisitedSpecials[#VisitedSpecials + 1] = Cell
      if StyleTypes[Cell.Type] then
        State.StyleVisitCount = State.StyleVisitCount + 1
        State.StyleCounts[Cell.StyleId] = (State.StyleCounts[Cell.StyleId] or 0) + 1
      elseif Cell.Type == "Key" then
        State.Keys[Cell.PairId] = true
      elseif Cell.Type == "PortalIn" then
        State.PortalPairs[Cell.PairId] = true
      end
    end
  end
  if ExpectedExit then
    return fail("HalfPortal")
  end
  State.AtEnd = true == same(Route[#Route], Compiled.Finish)
  local Consumed = {}
  for _, Goal in ipairs(Config.StyleRequirements) do
    for _ = 1, Goal.Count do
      Consumed[Goal.StyleId] = (Consumed[Goal.StyleId] or 0) + 1
      local Pass = (State.StyleCounts[Goal.StyleId] or 0) >= Consumed[Goal.StyleId]
      State.StyleResults[#State.StyleResults + 1] = {
        StyleId = Goal.StyleId,
        Pass = Pass
      }
      if Pass then
        State.StyleCompleted = State.StyleCompleted + 1
      end
    end
  end
  State.AllStyles = State.StyleCompleted == State.StyleTotal
  for _, Goal in ipairs(Config.SpecialRequirements) do
    local Count, Sequence = 0, {}
    local Scope = {}
    for _, Type in ipairs(Goal.ScopeTypes or {}) do
      Scope[Type] = true
    end
    for _, Cell in ipairs(VisitedSpecials) do
      if matches(Cell, Goal.Target) then
        Count = Count + 1
      end
      if Scope[Cell.Type] then
        Sequence[#Sequence + 1] = Cell
      end
    end
    local Finalized = Goal.When == "Immediate" or "AtEnd" == Goal.When and State.AtEnd or Goal.When == "StylesComplete" and State.AllStyles
    local Pass, Failed = false, false
    if Goal.Kind == "Visit" then
      Pass, Failed = Count >= Goal.Count, State.AtEnd and Count < Goal.Count
    elseif Goal.Kind == "Avoid" then
      Pass, Failed = 0 == Count, Count > 0
    elseif Goal.Kind == "First" then
      Pass = #Sequence > 0 and matches(Sequence[1], Goal.Target)
      Failed = #Sequence > 0 and not Pass
    elseif Goal.Kind == "Last" then
      Pass = #Sequence > 0 and matches(Sequence[#Sequence], Goal.Target)
      Failed = State.AtEnd and not Pass
    end
    Pass = Pass and Finalized
    local Result = {
      Label = Goal.Label or Goal.Kind,
      Pass = Pass,
      Fail = Failed,
      Pending = not Pass and not Failed,
      Count = Count
    }
    State.SpecialResults[#State.SpecialResults + 1] = Result
    if Pass then
      State.SpecialCompleted = State.SpecialCompleted + 1
    end
  end
  State.AllSpecials = State.SpecialCompleted == #Config.SpecialRequirements
  State.Stars = score(Config, State.Energy)
  State.ThresholdStars = State.Stars
  if 0 == State.Stars and Config.Policy.BelowOneStar == "AwardOne" then
    State.Stars = 1
  end
  local MaxThreshold = Config.StarThresholds[3]
  State.StarProgress = 0 == MaxThreshold and 1 or math.max(0, math.min(1, State.Energy / MaxThreshold))
  State.StarComparison, State.StarMarkers = Config.Policy.StarComparison, {}
  for Index, Threshold in ipairs(Config.StarThresholds) do
    State.StarMarkers[Index] = {
      Threshold = Threshold,
      Position = Threshold / MaxThreshold,
      Active = Index <= State.Stars,
      ThresholdReached = Index <= State.ThresholdStars
    }
  end
  State.Ready = State.AtEnd and State.AllStyles and State.AllSpecials and State.Stars > 0
  State.Tail = copy(Route[#Route])
  return State
end

function Rules.New(Config)
  local Compiled, Error = Rules.ValidateConfig(Config)
  if not Compiled then
    return nil, Error
  end
  local Owned = copy(Config)
  Compiled = assert(Rules.ValidateConfig(Owned))
  local Self = setmetatable({
    _config = Owned,
    _compiled = Compiled,
    _revision = 0,
    _attempt = 0
  }, Model)
  local Success, ResetError = Self:Reset()
  if not Success then
    return nil, ResetError
  end
  return Self
end

function Model:Reset()
  local Route = {
    {
      X = self._compiled.Start.X,
      Y = self._compiled.Start.Y
    }
  }
  local State, Error = evaluate(self._config, self._compiled, Route)
  if not State then
    return nil, Error
  end
  self._route, self._state, self._submitted = Route, State, false
  self._revision, self._attempt = self._revision + 1, self._attempt + 1
  return true
end

function Model:GetState()
  return copy(self._state)
end

function Model:GetRoute()
  return copy(self._route)
end

function Model:GetConfig()
  return copy(self._config)
end

function Model:GetRevision()
  return self._revision
end

function Model:_commit(Route, State)
  self._route, self._state, self._revision = Route, State, self._revision + 1
end

function Model:TryStep(X, Y)
  if self._submitted then
    return fail("Submitted")
  end
  if not inside(self._config, {X = X, Y = Y}) then
    return fail("OutOfBounds")
  end
  local Route, Count = copy(self._route), #self._route
  if Count > 1 and same(Route[Count - 1], {X = X, Y = Y}) then
    return self:Undo()
  end
  local Cell = self._compiled.Cells[key(X, Y)]
  Route[#Route + 1] = {X = X, Y = Y}
  if Cell and Cell.Type == "PortalIn" then
    local Exit = self._compiled.Pairs.Portal[Cell.PairId].PortalOut
    Route[#Route + 1] = {
      X = Exit.X,
      Y = Exit.Y
    }
  end
  local State, Error = evaluate(self._config, self._compiled, Route)
  if not State then
    return nil, Error
  end
  self:_commit(Route, State)
  return {
    Kind = Cell and Cell.Type == "PortalIn" and "Portal" or "Forward",
    State = self:GetState()
  }
end

function Model:Undo()
  if self._submitted then
    return fail("Submitted")
  end
  local Count = #self._route
  if Count <= 1 then
    return fail("AtStart")
  end
  local PreviousCell = self._compiled.Cells[key(self._route[Count - 1].X, self._route[Count - 1].Y)]
  if PreviousCell and PreviousCell.Type == "PortalIn" then
    return fail("PortalConfirmRequired", PreviousCell.PairId)
  end
  local Route = copy(self._route)
  table.remove(Route)
  local State, Error = evaluate(self._config, self._compiled, Route)
  if not State then
    return nil, Error
  end
  self:_commit(Route, State)
  return {
    Kind = "Undo",
    State = self:GetState()
  }
end

function Model:PlanPortalUndo(X, Y)
  if self._submitted then
    return fail("Submitted")
  end
  if not inside(self._config, {X = X, Y = Y}) then
    return fail("OutOfBounds")
  end
  for Index = 2, #self._route - 1 do
    local Node = self._route[Index]
    local Cell = self._compiled.Cells[key(Node.X, Node.Y)]
    if Cell and Cell.Type == "PortalIn" then
      local Exit = self._compiled.Pairs.Portal[Cell.PairId].PortalOut
      if same(self._route[Index + 1], Exit) and (same(Node, {X = X, Y = Y}) or same(Exit, {X = X, Y = Y})) then
        return {
          Revision = self._revision,
          Index = Index,
          PairId = Cell.PairId
        }
      end
    end
  end
  return fail("PortalNotUsed")
end

function Model:ConfirmPortalUndo(Plan)
  if self._submitted then
    return fail("Submitted")
  end
  if not (type(Plan) == "table" and integer(Plan.Index)) or Plan.Index < 2 or Plan.Revision ~= self._revision then
    return fail("StalePortalPlan")
  end
  local Node = self._route[Plan.Index]
  local Cell = Node and self._compiled.Cells[key(Node.X, Node.Y)]
  if not Cell or Cell.Type ~= "PortalIn" or Cell.PairId ~= Plan.PairId then
    return fail("StalePortalPlan")
  end
  local Route = {}
  for Index = 1, Plan.Index - 1 do
    Route[Index] = copy(self._route[Index])
  end
  local State, Error = evaluate(self._config, self._compiled, Route)
  if not State then
    return nil, Error
  end
  self:_commit(Route, State)
  return {
    Kind = "PortalUndo",
    State = self:GetState()
  }
end

function Model:ValidateRoute(Route, RequireSolution)
  local State, Error = evaluate(self._config, self._compiled, Route)
  if not State then
    return nil, Error
  end
  if RequireSolution and not State.Ready then
    return fail("NotSolution")
  end
  return State
end

function Model:LoadRoute(Route, RequireSolution)
  if self._submitted then
    return fail("Submitted")
  end
  local State, Error = self:ValidateRoute(Route, RequireSolution)
  if not State then
    return nil, Error
  end
  self:_commit(copy(Route), State)
  return self:GetState()
end

function Model:Submit()
  if self._submitted then
    return fail("Submitted")
  end
  local State, Error = evaluate(self._config, self._compiled, self._route)
  if not State then
    return nil, Error
  end
  if not State.AllStyles or not State.AllSpecials then
    return fail("RequirementsIncomplete")
  end
  if not State.AtEnd then
    return fail("EndRequired")
  end
  if not State.Ready then
    return fail("StarThresholdRequired")
  end
  self._submitted = true
  return {
    LevelId = self._config.LevelId,
    Attempt = self._attempt,
    Energy = State.Energy,
    Stars = State.Stars,
    Route = self:GetRoute()
  }
end

return Rules
