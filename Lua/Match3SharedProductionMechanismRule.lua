local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3ProducerColorSelectionRule = require(Match3ModulePath .. "Rules/Mechanisms/Match3ProducerColorSelectionRule")
local Match3SharedProductionMechanismRule = {}

local function Fields(Value, Allowed, Location)
  if type(Value) ~= "table" then
    return Match3Failure.Reject(Location .. "\229\191\133\233\161\187\228\184\186\232\161\168")
  end
  for Key in pairs(Value) do
    if not Allowed[Key] then
      return Match3Failure.Reject(Location .. "\230\156\170\231\159\165\229\173\151\230\174\181\239\188\154" .. tostring(Key))
    end
  end
end

local function Count(Value, Location)
  if not (type(Value) == "number" and 0 == Value % 1 and Value >= 0) or not (Value <= 1000000) then
    return Match3Failure.Reject(Location .. "\229\191\133\233\161\187\228\184\1860\226\128\1481000000\230\149\180\230\149\176")
  end
end

local function Identifier(Value, Location)
  if not (type(Value) == "string" and #Value >= 1 and #Value <= 64) or not Value:match("^[%a][%w_]*$") then
    return Match3Failure.Reject(Location .. "\229\191\133\233\161\187\228\184\1861\226\128\14864\228\189\141\229\173\151\230\175\141\229\188\128\229\164\180\231\154\132\232\139\177\230\150\135ID")
  end
end

function Match3SharedProductionMechanismRule.Validate(Level, Catalog)
  local Configuration = Level.sharedProduction
  if nil == Configuration then
    return
  end
  Fields(Configuration, {
    policy = true,
    rules = true,
    groups = true
  }, "sharedProduction.")
  if Configuration.policy ~= "SharedProductionV1" then
    return Match3Failure.Reject("sharedProduction.policy\229\191\133\233\161\187\230\152\190\229\188\143\228\184\186SharedProductionV1")
  end
  if type(Configuration.rules) ~= "table" or not next(Configuration.rules) then
    return Match3Failure.Reject("sharedProduction.rules\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  if type(Configuration.groups) ~= "table" or not next(Configuration.groups) then
    return Match3Failure.Reject("sharedProduction.groups\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  local ReferencedRules, ReferencedGroups = {}, {}
  for RuleId, Rule in pairs(Configuration.rules) do
    Identifier(RuleId, "sharedProduction.rules\231\154\132ID")
    local Location = "sharedProduction.rules." .. RuleId .. "."
    Fields(Rule, {
      recipe = true,
      priority = true,
      minimumSwaps = true,
      intervalSwaps = true,
      totalMax = true,
      perCommandMax = true,
      aliveMax = true,
      aliveScope = true,
      aliveSelector = true
    }, Location)
    Fields(Rule.recipe, {
      entity = true,
      useLevelColors = true,
      colorWeights = true
    }, Location .. "recipe.")
    local Probe = Match3ProducerColorSelectionRule.Validate(Rule.recipe, Catalog)
    if not require(Match3ModulePath .. "Core/Match3BoardModel").QuerySlot(nil, {content = Probe}, "content", "movable", Catalog) then
      return Match3Failure.Reject(Location .. "recipe\229\191\133\233\161\187\229\143\175\230\142\137\232\144\189")
    end
    for _, Key in ipairs({
      "priority",
      "minimumSwaps",
      "intervalSwaps",
      "totalMax",
      "perCommandMax",
      "aliveMax"
    }) do
      if nil ~= Rule[Key] then
        Count(Rule[Key], Location .. Key)
      end
    end
    if nil ~= Rule.aliveMax then
      if Rule.aliveScope ~= "Active" and Rule.aliveScope ~= "Physical" then
        return Match3Failure.Reject(Location .. "aliveScope\229\191\133\233\161\187\230\152\142\231\161\174Active\230\136\150Physical")
      end
      Fields(Rule.aliveSelector, {
        type = true,
        color = true,
        special = true
      }, Location .. "aliveSelector.")
      if Rule.aliveSelector.type ~= Probe.type then
        return Match3Failure.Reject(Location .. "aliveSelector.type\229\191\133\233\161\187\228\184\142\233\133\141\230\150\185\231\177\187\229\158\139\228\184\128\232\135\180")
      end
      if nil ~= Rule.aliveSelector.color and (not (type(Rule.aliveSelector.color) == "number" and 0 == Rule.aliveSelector.color % 1 and Rule.aliveSelector.color >= 1) or not (Rule.aliveSelector.color <= 6)) then
        return Match3Failure.Reject(Location .. "aliveSelector.color\229\191\133\233\161\1871\226\128\1486")
      end
      if nil ~= Rule.aliveSelector.special and Rule.aliveSelector.special ~= false then
        Catalog.Get("Specials", Rule.aliveSelector.special)
      end
    elseif nil ~= Rule.aliveScope or nil ~= Rule.aliveSelector then
      return Match3Failure.Reject(Location .. "\229\173\152\233\135\143\233\128\137\230\139\169\229\153\168\229\191\133\233\161\187\229\144\140\230\151\182\233\133\141\231\189\174aliveMax")
    end
  end
  for GroupId, RuleIds in pairs(Configuration.groups) do
    Identifier(GroupId, "sharedProduction.groups\231\154\132ID")
    Match3EntitySpecValidator.CheckArray(RuleIds, 1, 100, "sharedProduction.groups." .. GroupId)
    local Seen = {}
    for _, RuleId in ipairs(RuleIds) do
      if not Configuration.rules[RuleId] or not not Seen[RuleId] then
        return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\231\187\132\229\188\149\231\148\168\231\188\186\229\164\177\230\136\150\233\135\141\229\164\141\232\167\132\229\136\153\239\188\154" .. tostring(RuleId))
      end
      Seen[RuleId], ReferencedRules[RuleId] = true, true
    end
  end
  for Position, Producer in pairs(Level.producers or {}) do
    if nil ~= Producer.sharedGroup then
      if not Configuration.groups[Producer.sharedGroup] then
        return Match3Failure.Reject("producers[" .. Position .. "].sharedGroup\229\188\149\231\148\168\231\188\186\229\164\177")
      end
      ReferencedGroups[Producer.sharedGroup] = true
    end
  end
  for RuleId in pairs(Configuration.rules) do
    if not ReferencedRules[RuleId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\232\167\132\229\136\153\230\156\170\232\162\171\231\187\132\229\188\149\231\148\168\239\188\154" .. RuleId)
    end
  end
  for GroupId in pairs(Configuration.groups) do
    if not ReferencedGroups[GroupId] then
      return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\231\187\132\230\156\170\232\162\171\231\148\159\230\136\144\229\143\163\229\188\149\231\148\168\239\188\154" .. GroupId)
    end
  end
end

function Match3SharedProductionMechanismRule.Order(Configuration, GroupId)
  local RuleIds = {}
  for _, RuleId in ipairs(Configuration.groups[GroupId]) do
    RuleIds[#RuleIds + 1] = RuleId
  end
  table.sort(RuleIds, function(Left, Right)
    local LeftPriority, RightPriority = Configuration.rules[Left].priority or 0, Configuration.rules[Right].priority or 0
    return LeftPriority < RightPriority or LeftPriority == RightPriority and Left < Right
  end)
  return RuleIds
end

function Match3SharedProductionMechanismRule.Allows(Rule, Progress, ElapsedSwaps, AliveCount)
  return ElapsedSwaps >= (Rule.minimumSwaps or 0) and (Rule.totalMax == nil or Progress.produced < Rule.totalMax) and (nil == Rule.perCommandMax or Progress.commandProduced < Rule.perCommandMax) and (nil == Rule.aliveMax or AliveCount < Rule.aliveMax) and (nil == Progress.lastSpawnSwap or ElapsedSwaps - Progress.lastSpawnSwap >= (Rule.intervalSwaps or 0))
end

return Match3Failure.Expose(Match3SharedProductionMechanismRule)
