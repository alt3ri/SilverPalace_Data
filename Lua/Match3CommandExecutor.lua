local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3ResolvePipeline = require(Match3ModulePath .. "Core/Match3ResolvePipeline")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3ShuffleResolver = require(Match3ModulePath .. "Core/Match3ShuffleResolver")
local Match3CommandExecutor = {}
local PairsMap = {
  ["LineH:LineH"] = "LineLine",
  ["LineH:LineV"] = "LineLine",
  ["LineV:LineV"] = "LineLine",
  ["Bomb:LineH"] = "LineBomb",
  ["Bomb:LineV"] = "LineBomb",
  ["Bomb:Bomb"] = "BombBomb",
  ["Bird:LineH"] = "BirdLine",
  ["Bird:LineV"] = "BirdLine",
  ["Bird:Bomb"] = "BirdBomb",
  ["Bird:Bird"] = "BirdBird"
}

local function Combo(SourceEntity, TargetEntity, Catalog)
  local Candidate, OtherCandidate = SourceEntity.special, TargetEntity.special
  if Candidate and OtherCandidate then
    if Candidate > OtherCandidate then
      Candidate, OtherCandidate = OtherCandidate, Candidate
    end
    return PairsMap[Candidate .. ":" .. OtherCandidate]
  end
  if "Bird" == Candidate and TargetEntity.color and Catalog.Get("Entities", TargetEntity.type).specialHost or "Bird" == OtherCandidate and SourceEntity.color and Catalog.Get("Entities", SourceEntity.type).specialHost then
    return "BirdAnimal"
  end
end

function Match3CommandExecutor.LegalMoves(Board, Catalog)
  local Results = {}
  local Snapshot = Match3Util.Copy(Board)
  local RuleContext = Match3Context.New(Snapshot, Catalog)
  for _, Cell in ipairs(Snapshot.cells) do
    for _, Offset in ipairs({
      {0, 1},
      {1, 0}
    }) do
      local Command = {
        kind = "swap",
        r = Cell.r,
        c = Cell.c,
        tr = Cell.r + Offset[1],
        tc = Cell.c + Offset[2]
      }
      local bValid = RuleContext:CanSwap(Command, false)
      if bValid then
        local Other = Match3BoardModel.Get(Snapshot, Command.tr, Command.tc)
        local Direct = Combo(Cell.content, Other.content, Catalog)
        Cell.content, Other.content = Other.content, Cell.content
        local bMatched = false
        for _, Group in ipairs(Match3MatchResolver.Find(Snapshot, Catalog)) do
          for _, Index in ipairs(Group.cells) do
            local Candidate = Snapshot.cells[Index]
            if Candidate.r == Command.r and Candidate.c == Command.c or Candidate.r == Command.tr and Candidate.c == Command.tc then
              bMatched = true
            end
          end
        end
        Cell.content, Other.content = Other.content, Cell.content
        if Direct or bMatched then
          Results[#Results + 1] = Command
        end
      end
    end
  end
  return Results
end

function Match3CommandExecutor.EnsurePlayable(Board, Catalog, RuleContext, bForce)
  if Board.level.refill == false or Board.level.allowDeadlock then
    return true
  end
  if not bForce and #Match3CommandExecutor.LegalMoves(Board, Catalog) > 0 then
    return true
  end
  local Working, Order = (Match3Util.Copy(Board))
  for Attempt = 1, 100 do
    Match3ShuffleResolver.Shuffle(Working, Catalog)
    if 0 == #Match3MatchResolver.Find(Working, Catalog) and #Match3CommandExecutor.LegalMoves(Working, Catalog) > 0 then
      Order = Match3ShuffleResolver.Order(Working, Catalog)
      break
    end
  end
  if not Order then
    local Search = Match3ShuffleResolver.Search(Working, Catalog, function(Candidate, CandidateCatalog)
      return #Match3CommandExecutor.LegalMoves(Candidate, CandidateCatalog) > 0
    end)
    if not Search.candidateOrder then
      return Match3Failure.Reject("\230\180\151\231\137\140100\230\172\161\228\187\141\230\151\160\229\144\136\230\179\149\230\147\141\228\189\156\239\188\155\230\156\137\231\149\140\230\144\156\231\180\162=" .. Search.status)
    end
    Order = Search.candidateOrder
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, {
    {kind = "shuffle", order = Order}
  }, Match3DamageResolver.NewRuntime())
  Board.rng.state = Working.rng.state
  return true
end

local function Reward(Board, Catalog, RuleContext)
  Board.status = "won"
  while Board.moves > 0 do
    local Count = math.min(5, Board.moves)
    Board.moves = Board.moves - Count
    Board.phase = "reward"
    Match3ResolveTrace.NextWave(Board, "reward")
    Match3GoalTracker.AddScore(Board, Catalog, Count * 100)
    Match3ResolveTrace.Capture(Board, "reward", {Steps = Count})
    local Targets = {}
    for _, Cell in ipairs(Board.cells) do
      if Match3BoardModel.Query(Board, Cell, "specialConvertible", Catalog) then
        Targets[#Targets + 1] = Cell
      end
    end
    Match3Random.Shuffle(Board.rng, Targets)
    local Effects = {}
    for Index = 1, math.min(Count, #Targets) do
      local Target = Targets[Index]
      Effects[#Effects + 1] = {
        kind = "transform",
        r = Target.r,
        c = Target.c,
        special = 1 == Match3Random.Index(Board.rng, 2) and "LineH" or "LineV",
        activate = true
      }
    end
    Match3ResolvePipeline.Run(Board, Catalog, RuleContext, Effects, nil, false)
  end
end

function Match3CommandExecutor.InitializeStable(Board, Catalog)
  local RuleContext = Match3Context.New(Board, Catalog)
  local Requests = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      local Callback = Entity and Catalog.Get("Entities", Entity.type).InitialStable
      if Callback and require(Match3ModulePath .. "Core/Match3Footprint").IsFullyActive(Board, Cell.r, Cell.c, Slot, Catalog) then
        Match3Util.Append(Requests, Callback(RuleContext, Entity, Cell))
      end
    end
  end
  for _, Mechanism in ipairs(Catalog.MechanismRules or {}) do
    if Mechanism.InitialStable then
      Match3Util.Append(Requests, Mechanism.InitialStable(RuleContext, Match3Util.Copy(Board.level)))
    end
  end
  if 0 == #Requests then
    return
  end
  Board.phase = "initialStable"
  if Board.routeStates then
    Match3ResolvePipeline.Run(Board, Catalog, RuleContext, Requests, nil, false)
  else
    Match3DamageResolver.Apply(Board, Catalog, RuleContext, Requests, Match3DamageResolver.NewRuntime())
  end
  if Match3GoalTracker.Complete(Board) then
    Reward(Board, Catalog, RuleContext)
    Match3GoalTracker.Emit(Board, Catalog, {
      kind = "result",
      status = Board.status,
      score = Board.score
    })
  end
  local bValid, Reason = Match3BoardModel.Check(Board, Catalog)
  if not bValid then
    return Match3Failure.Reject(Reason)
  end
  Board.phase = "idle"
end

function Match3CommandExecutor.Execute(Original, Command, Catalog, bRecordTrace)
  local Board, CommittedCommandResult
  local bSuccess, Reason = Match3Failure.TryWithReason(function()
    Board = Match3Util.Copy(Original)
    Board.events = {}
    Board.phase = "command"
    Match3ResolveTrace.Begin(Board, Command, bRecordTrace)
    if Board.status ~= "playing" then
      return Match3Failure.Reject("\228\188\154\232\175\157\229\183\178\231\187\147\230\157\159")
    end
    local RuleContext = Match3Context.New(Board, Catalog)
    local Initial, Anchor = {}
    local bAdvanceTurn = false
    if Command.kind == "swap" then
      if not (Board.moves > 0) then
        return Match3Failure.Reject("\230\178\161\230\156\137\229\137\169\228\189\153\230\173\165\230\149\176")
      end
      RuleContext:RequireSwap(Command, false)
      local SourceCell, TargetCell = Match3BoardModel.Get(Board, Command.r, Command.c), Match3BoardModel.Get(Board, Command.tr, Command.tc)
      local Name = Combo(SourceCell.content, TargetCell.content, Catalog)
      SourceCell.content, TargetCell.content = TargetCell.content, SourceCell.content
      Match3ResolveTrace.Capture(Board, "swap", {
        SourceRow = Command.r,
        SourceColumn = Command.c,
        TargetRow = Command.tr,
        TargetColumn = Command.tc
      })
      Anchor = {
        {
          r = TargetCell.r,
          c = TargetCell.c
        },
        {
          r = SourceCell.r,
          c = SourceCell.c
        }
      }
      if Name then
        Match3ResolveTrace.Record(Board, "combo", {
          ComboId = Name,
          Row = TargetCell.r,
          Column = TargetCell.c,
          SourceEntityIds = {
            SourceCell.content.id,
            TargetCell.content.id
          }
        })
        if "BirdAnimal" == Name then
          local Entity = SourceCell.content.special == "Bird" and TargetCell.content or SourceCell.content
          Initial = RuleContext:WithPresentationBinding("combo", Name, function()
            return Catalog.Get("Abilities", "ColorAttack").Build(RuleContext, Entity.color)
          end)
        else
          Initial = RuleContext:WithPresentationBinding("combo", Name, function()
            return Catalog.Get("Combos", Name).Build(RuleContext, Match3Util.Copy(SourceCell), Match3Util.Copy(TargetCell))
          end)
        end
        for _, Cell in ipairs({SourceCell, TargetCell}) do
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "removed",
            type = Cell.content.type,
            color = Cell.content.color,
            id = Cell.content.id,
            r = Cell.r,
            c = Cell.c,
            source = "combo"
          })
          Match3GoalTracker.AddScore(Board, Catalog, 10)
          Cell.content = nil
          Match3ResolveTrace.Capture(Board, "clear", {Source = "combo"})
        end
      else
        local Groups = Match3MatchResolver.Find(Board, Catalog)
        local bTouched = false
        for _, Group in ipairs(Groups) do
          for _, Index in ipairs(Group.cells) do
            local Cell = Board.cells[Index]
            if Cell == SourceCell or Cell == TargetCell then
              bTouched = true
            end
          end
        end
        if not bTouched then
          return Match3Failure.Reject("\228\186\164\230\141\162\228\184\141\228\186\167\231\148\159\229\140\185\233\133\141")
        end
        Initial = Match3ResolvePipeline.MatchEffects(Board, RuleContext, Groups, Anchor)
      end
      Board.moves = Board.moves - 1
      Match3ResolveTrace.Capture(Board, "moves")
      bAdvanceTurn = true
    elseif Command.kind == "item" then
      if not ((Board.items[Command.item] or 0) > 0) then
        return Match3Failure.Reject("\233\129\147\229\133\183\230\149\176\233\135\143\228\184\141\232\182\179")
      end
      Match3ResolveTrace.Record(Board, "item", {
        ItemId = Command.item,
        Row = Command.r,
        Column = Command.c
      })
      Initial = RuleContext:WithPresentationBinding("item", Command.item, function()
        return Catalog.Get("Items", Command.item).Build(RuleContext, Match3Util.Copy(Command))
      end)
      Board.items[Command.item] = Board.items[Command.item] - 1
      Match3ResolveTrace.Capture(Board, "inventory")
    else
      return Match3Failure.Reject("\230\156\170\231\159\165\229\145\189\228\187\164\231\177\187\229\158\139")
    end
    require(Match3ModulePath .. "Core/Match3SharedProductionResolver").BeginCommand(Board, bAdvanceTurn)
    Match3ResolvePipeline.Run(Board, Catalog, RuleContext, Initial, Anchor, bAdvanceTurn)
    if Match3GoalTracker.Complete(Board) then
      Reward(Board, Catalog, RuleContext)
    elseif 0 == Board.moves then
      Board.status = "lost"
    else
      Match3CommandExecutor.EnsurePlayable(Board, Catalog, RuleContext, false)
    end
    if Board.status ~= "playing" then
      Board.phase = "result"
      Match3GoalTracker.Emit(Board, Catalog, {
        kind = "result",
        status = Board.status,
        score = Board.score
      })
    end
    local bValid, Message = Match3BoardModel.Check(Board, Catalog)
    if not bValid then
      return Match3Failure.Reject(Message)
    end
    Board.revision = Original.revision + 1
    Board.commands[#Board.commands + 1] = Match3Util.Copy(Command)
    Board.phase = "idle"
    CommittedCommandResult = {
      ok = true,
      events = Match3Util.Copy(Board.events),
      trace = Match3ResolveTrace.Finish(Board, true)
    }
  end, debug.traceback)
  if not bSuccess then
    if Board then
      Match3Failure.Try(Match3ResolveTrace.Finish, Board, false)
    end
    local FailedCommandResult = {
      ok = false,
      reason = Reason,
      events = {}
    }
    return Original, FailedCommandResult
  end
  return Board, CommittedCommandResult
end

return Match3Failure.Expose(Match3CommandExecutor)
