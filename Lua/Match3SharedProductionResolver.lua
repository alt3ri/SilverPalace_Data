local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3SharedProductionMechanismRule = require(Match3ModulePath .. "Rules/Mechanisms/Match3SharedProductionMechanismRule")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3SharedProductionResolver = {}

function Match3SharedProductionResolver.Initialize(Board)
  if not Board.level.sharedProduction then
    return
  end
  local State = {
    elapsedSwaps = 0,
    commandKinds = {},
    rules = {},
    births = {}
  }
  for RuleId in pairs(Board.level.sharedProduction.rules) do
    State.rules[RuleId] = {produced = 0, commandProduced = 0}
  end
  Board.sharedProductionState = State
end

function Match3SharedProductionResolver.BeginCommand(Board, bAdvanceTurn)
  local State = Board.sharedProductionState
  if not State then
    return
  end
  State.commandKinds[#State.commandKinds + 1] = bAdvanceTurn and "swap" or "item"
  if bAdvanceTurn then
    State.elapsedSwaps = State.elapsedSwaps + 1
  end
  for _, Progress in pairs(State.rules) do
    Progress.commandProduced = 0
  end
end

function Match3SharedProductionResolver.CountAlive(Board, Rule)
  local Count = 0
  local Selector = Rule.aliveSelector
  if not Selector then
    return Count
  end
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.content
    if Entity and (Rule.aliveScope == "Physical" or Match3Playfield.IsActive(Board, Cell)) and Entity.type == Selector.type and (Selector.color == nil or Entity.color == Selector.color) and (nil == Selector.special or Selector.special == false and nil == Entity.special or Entity.special == Selector.special) then
      Count = Count + 1
    end
  end
  return Count
end

function Match3SharedProductionResolver.Choose(Board, GroupId)
  local State = Board.sharedProductionState
  if not State or 0 == #State.commandKinds then
    return nil
  end
  local Configuration = Board.level.sharedProduction
  for _, RuleId in ipairs(Match3SharedProductionMechanismRule.Order(Configuration, GroupId)) do
    local Rule = Configuration.rules[RuleId]
    if Match3SharedProductionMechanismRule.Allows(Rule, State.rules[RuleId], State.elapsedSwaps, Match3SharedProductionResolver.CountAlive(Board, Rule)) then
      return RuleId
    end
  end
end

function Match3SharedProductionResolver.Commit(Board, ProducerKey, RuleId, EntityId)
  local State = Board.sharedProductionState
  if not State then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\231\188\186\229\176\145\232\191\144\232\161\140\230\128\129")
  end
  local Progress = State.rules[RuleId]
  if not Progress then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\167\132\229\136\153\231\188\186\229\164\177")
  end
  Progress.produced, Progress.commandProduced = Progress.produced + 1, Progress.commandProduced + 1
  Progress.lastSpawnSwap = State.elapsedSwaps
  State.births[#State.births + 1] = {
    ruleId = RuleId,
    producerKey = ProducerKey,
    entityId = EntityId,
    commandIndex = #State.commandKinds,
    elapsedSwaps = State.elapsedSwaps
  }
end

function Match3SharedProductionResolver.Check(Board)
  local Configuration, State = Board.level.sharedProduction, Board.sharedProductionState
  if not Configuration then
    if nil ~= State then
      return Match3Failure.Reject("\230\156\170\229\144\175\231\148\168\229\133\177\228\186\171\231\148\159\228\186\167\229\141\180\230\174\139\231\149\153\232\191\144\232\161\140\230\128\129")
    end
    return
  end
  if type(State) ~= "table" or "table" ~= type(State.commandKinds) or "table" ~= type(State.rules) or "table" ~= type(State.births) then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\191\144\232\161\140\230\128\129\231\187\147\230\158\132\231\188\186\229\164\177")
  end
  local ArrayValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
  ArrayValidator.CheckArray(State.commandKinds, 0, 1000000, "\229\133\177\228\186\171\231\148\159\228\186\167\229\145\189\228\187\164\229\142\134\229\143\178")
  ArrayValidator.CheckArray(State.births, 0, 1000000, "\229\133\177\228\186\171\231\148\159\228\186\167\229\135\186\231\148\159\232\180\166\230\156\172")
  local SwapCounts, ElapsedSwaps = {}, 0
  if #State.commandKinds ~= #Board.commands and (Board.phase == "idle" or #State.commandKinds ~= #Board.commands + 1) then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\229\145\189\228\187\164\230\149\176\228\184\142\228\188\154\232\175\157\228\184\141\228\184\128\232\135\180")
  end
  for CommandIndex, Kind in ipairs(State.commandKinds) do
    if "swap" ~= Kind and "item" ~= Kind then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\229\145\189\228\187\164\231\177\187\229\158\139\230\151\160\230\149\136")
    end
    if Board.commands[CommandIndex] and Board.commands[CommandIndex].kind ~= Kind then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\229\145\189\228\187\164\229\142\134\229\143\178\232\162\171\231\175\161\230\148\185")
    end
    if "swap" == Kind then
      ElapsedSwaps = ElapsedSwaps + 1
    end
    SwapCounts[CommandIndex] = ElapsedSwaps
  end
  if State.elapsedSwaps ~= ElapsedSwaps then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\228\186\164\230\141\162\233\151\168\230\167\155\232\191\155\229\186\166\228\184\142\229\145\189\228\187\164\229\142\134\229\143\178\228\184\141\228\184\128\232\135\180")
  end
  local Totals, CommandCounts, LastSwaps, Ids = {}, {}, {}, {}
  local LastCommandIndex, LastEntityId = 0, 0
  for _, Birth in ipairs(State.births) do
    local Rule = Configuration.rules[Birth.ruleId]
    if not Rule then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\232\167\132\229\136\153\231\188\186\229\164\177")
    end
    local Producer = (Board.level.producers or {})[Birth.producerKey]
    if not Producer then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\231\148\159\230\136\144\229\143\163\231\188\186\229\164\177")
    end
    local bMember = false
    for _, RuleId in ipairs(Configuration.groups[Producer.sharedGroup] or {}) do
      bMember = bMember or RuleId == Birth.ruleId
    end
    if not bMember then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\231\148\159\230\136\144\229\143\163\228\184\141\229\177\158\228\186\142\232\167\132\229\136\153\231\187\132")
    end
    if not (type(Birth.commandIndex) == "number" and 0 == Birth.commandIndex % 1 and Birth.commandIndex >= 1 and Birth.commandIndex <= #State.commandKinds) or not (LastCommandIndex <= Birth.commandIndex) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\229\145\189\228\187\164\233\161\186\229\186\143\233\148\153\232\175\175")
    end
    if Birth.elapsedSwaps ~= SwapCounts[Birth.commandIndex] or not (Birth.elapsedSwaps >= (Rule.minimumSwaps or 0)) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\230\156\170\232\190\190\229\136\176\228\186\164\230\141\162\233\151\168\230\167\155")
    end
    if nil ~= LastSwaps[Birth.ruleId] and not (Birth.elapsedSwaps - LastSwaps[Birth.ruleId] >= (Rule.intervalSwaps or 0)) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\230\156\170\232\190\190\229\136\176\228\186\164\230\141\162\233\151\180\233\154\148")
    end
    if not ("number" == type(Birth.entityId) and 0 == Birth.entityId % 1 and LastEntityId < Birth.entityId and Birth.entityId < Board.nextId) or not not Ids[Birth.entityId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\180\166\230\156\172\229\174\158\228\189\147\232\186\171\228\187\189\233\148\153\232\175\175")
    end
    LastCommandIndex, LastEntityId = Birth.commandIndex, Birth.entityId
    Ids[Birth.entityId], LastSwaps[Birth.ruleId] = true, Birth.elapsedSwaps
    Totals[Birth.ruleId] = (Totals[Birth.ruleId] or 0) + 1
    local CommandKey = Birth.ruleId .. ":" .. Birth.commandIndex
    CommandCounts[CommandKey] = (CommandCounts[CommandKey] or 0) + 1
    if nil ~= Rule.perCommandMax and not (CommandCounts[CommandKey] <= Rule.perCommandMax) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\182\133\232\191\135\229\145\189\228\187\164\233\133\141\233\162\157")
    end
  end
  for RuleId, Rule in pairs(Configuration.rules) do
    local Progress = State.rules[RuleId]
    if not Progress then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\167\132\229\136\153\231\138\182\230\128\129\231\188\186\229\164\177")
    end
    if Progress.produced ~= (Totals[RuleId] or 0) or Progress.commandProduced ~= (CommandCounts[RuleId .. ":" .. #State.commandKinds] or 0) or Progress.lastSpawnSwap ~= LastSwaps[RuleId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\174\161\230\149\176\228\184\142\229\135\186\231\148\159\232\180\166\230\156\172\228\184\141\228\184\128\232\135\180")
    end
    if nil ~= Rule.totalMax and not (Progress.produced <= Rule.totalMax) then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\182\133\232\191\135\230\128\187\233\135\143\233\133\141\233\162\157")
    end
  end
  for RuleId in pairs(State.rules) do
    if not Configuration.rules[RuleId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\229\173\152\229\156\168\230\156\170\231\159\165\232\167\132\229\136\153\231\138\182\230\128\129")
    end
  end
end

return Match3Failure.Expose(Match3SharedProductionResolver)
