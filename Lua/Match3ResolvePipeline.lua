local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResolvePipeline = {}

function Match3ResolvePipeline.MatchEffects(Board, RuleContext, Groups, Anchor)
  local Effects = {}
  for _, Group in ipairs(Groups) do
    local Chosen
    if Group.special then
      for _, Candidate in ipairs(Anchor or {}) do
        for _, Index in ipairs(Group.cells) do
          local Cell = Board.cells[Index]
          if Cell.r == Candidate.r and Cell.c == Candidate.c and RuleContext:QuerySlot(Cell.r, Cell.c, "content", "specialHost") then
            Chosen = Index
            break
          end
        end
        if Chosen then
          break
        end
      end
      if not Chosen then
        for _, Index in ipairs(Group.cells) do
          local Cell = Board.cells[Index]
          if RuleContext:QuerySlot(Cell.r, Cell.c, "content", "specialHost") then
            Chosen = Index
            break
          end
        end
      end
      if Chosen then
        local Cell = Board.cells[Chosen]
        Effects[#Effects + 1] = {
          kind = "transform",
          r = Cell.r,
          c = Cell.c,
          special = Group.special,
          protect = true
        }
      end
    end
    local Targets = {}
    for _, Index in ipairs(Group.cells) do
      Targets[#Targets + 1] = Board.cells[Index]
    end
    for _, Effect in ipairs(RuleContext:Attack(Targets, "match")) do
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

local function Reactions(Board, Catalog, RuleContext, Phase)
  local Effects = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      if Entity then
        local Callback = Catalog.Get("Entities", Entity.type)[Phase]
        if Callback and require(Match3ModulePath .. "Core/Match3Footprint").IsFullyActive(Board, Cell.r, Cell.c, Slot, Catalog) then
          local Requests = RuleContext:WithPresentationBinding("entity", Entity.type, function()
            return Callback(RuleContext, Entity, Cell)
          end)
          for _, Effect in ipairs(Requests) do
            Effects[#Effects + 1] = Effect
          end
        end
      end
    end
  end
  for _, Mechanism in ipairs(Catalog.MechanismRules or {}) do
    if Mechanism[Phase] then
      for _, Effect in ipairs(Mechanism[Phase](RuleContext, Match3Util.Copy(Board.level))) do
        Effects[#Effects + 1] = Effect
      end
    end
  end
  return Effects
end

function Match3ResolvePipeline.Run(Board, Catalog, RuleContext, Initial, Anchor, AdvanceTurn, DamageRuntime)
  DamageRuntime = DamageRuntime or Match3DamageResolver.NewRuntime()
  local Pending = Initial or {}
  local Waves = 0
  
  local function Settle()
    while true do
      Board.phase = "damage"
      Match3ResolveTrace.NextWave(Board, "damage")
      Match3DamageResolver.Apply(Board, Catalog, RuleContext, Pending, DamageRuntime)
      Pending = {}
      Board.phase = "gravity"
      Match3ResolveTrace.NextWave(Board, "gravity")
      Match3GravityResolver.Resolve(Board, Catalog, RuleContext)
      Board.phase = "match"
      local Groups = Match3MatchResolver.Find(Board, Catalog)
      if #Groups > 0 then
        Waves = Waves + 1
        if not (Waves <= 100) then
          return Match3Failure.Reject("\230\182\136\233\153\164\230\179\162\230\172\161\232\182\133\232\191\135100")
        end
        DamageRuntime.multiplier = math.min(5, Waves)
        DamageRuntime.immune = {}
        Pending = Match3ResolvePipeline.MatchEffects(Board, RuleContext, Groups, Anchor)
        Anchor = nil
      else
        Board.phase = "stable"
        Pending = Reactions(Board, Catalog, RuleContext, "Stable")
        if 0 == #Pending then
          break
        end
        Waves = Waves + 1
        if not (Waves <= 100) then
          return Match3Failure.Reject("\231\168\179\229\174\154\230\156\159\229\143\141\229\186\148\232\182\133\232\191\135100")
        end
      end
    end
  end
  
  Settle()
  if AdvanceTurn then
    Board.phase = "turn"
    Match3ResolveTrace.NextWave(Board, "turn")
    Pending = Reactions(Board, Catalog, RuleContext, "Turn")
    Settle()
  end
  local DigMode = require(Match3ModulePath .. "Core/Match3DigModeResolver")
  while true do
    local bAdvanced, RevealEffects = DigMode.Advance(Board, Catalog, RuleContext)
    if not bAdvanced then
      break
    end
    Pending = RevealEffects
    Settle()
  end
  Board.phase = "goal"
  return DamageRuntime, Waves
end

return Match3Failure.Expose(Match3ResolvePipeline)
