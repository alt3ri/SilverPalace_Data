local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3SnailPathMechanismRule = {
  digRoutePolicy = "ActiveEdgesV1",
  allowsSharedRouteCells = true,
  routeFields = {
    movementPolicy = true,
    sharedLightPolicy = true,
    collectorIndex = true,
    initialLights = true,
    producer = true
  },
  routeQueue = {
    pathType = "SnailPath",
    actorType = "Snail",
    producerType = "CustomProducer"
  }
}

function Match3SnailPathMechanismRule.ValidateRoute(Route)
  if Route.movementPolicy ~= "ConsumeLightQueueV1" then
    return Match3Failure.Reject("\232\156\151\231\137\155\232\183\175\231\186\191\229\191\133\233\161\187\230\152\190\229\188\143ConsumeLightQueueV1")
  end
  if Route.sharedLightPolicy ~= "AllMembershipsV1" then
    return Match3Failure.Reject("\232\156\151\231\137\155\229\133\177\228\186\171\231\130\185\228\186\174\229\191\133\233\161\187\230\152\190\229\188\143AllMembershipsV1")
  end
  if not (type(Route.collectorIndex) == "number" and 0 == Route.collectorIndex % 1 and Route.collectorIndex >= 2) or not (Route.collectorIndex <= #Route.nodes) then
    return Match3Failure.Reject("\232\156\151\231\137\155\230\148\182\233\155\134\232\138\130\231\130\185\230\151\160\230\149\136")
  end
  if not Route.bLoop and Route.collectorIndex ~= #Route.nodes then
    return Match3Failure.Reject("\229\188\128\230\148\190\232\183\175\231\186\191\230\148\182\233\155\134\232\138\130\231\130\185\229\191\133\233\161\187\230\152\175\229\176\190\231\171\175")
  end
  if Route.bLoop then
    local First, Last = Route.nodes[1], Route.nodes[#Route.nodes]
    if 1 ~= math.abs(First.r - Last.r) + math.abs(First.c - Last.c) then
      return Match3Failure.Reject("\232\156\151\231\137\155\233\151\173\231\142\175\230\156\171\233\166\150\229\191\133\233\161\187\231\155\184\233\130\187\239\188\140\228\184\141\232\131\189\232\183\168\231\155\152\231\158\172\231\167\187")
    end
  end
  local Lights = Route.initialLights or {}
  require(Match3ModulePath .. "Core/Match3EntitySpecValidator").CheckArray(Lights, 0, #Route.nodes, "initialLights")
  local Seen = {}
  for _, NodeIndex in ipairs(Lights) do
    if not (type(NodeIndex) == "number" and 0 == NodeIndex % 1 and NodeIndex >= 1 and NodeIndex <= #Route.nodes) or not not Seen[NodeIndex] then
      return Match3Failure.Reject("\229\136\157\229\167\139\231\130\185\228\186\174\229\186\143\229\143\183\232\182\138\231\149\140/\233\135\141\229\164\141")
    end
    Seen[NodeIndex] = true
  end
end

function Match3SnailPathMechanismRule.Stable(RuleContext, Level)
  local Effects = {}
  if RuleContext:NeedsRouteQueueSettlement() then
    Effects[1] = {
      kind = "settleRouteQueues"
    }
  end
  return Effects
end

function Match3SnailPathMechanismRule.InitialStable(RuleContext, Level)
  return Match3SnailPathMechanismRule.Stable(RuleContext, Level)
end

function Match3SnailPathMechanismRule.Turn(RuleContext, Level)
  local Effects = {}
  if RuleContext:Status() == "playing" then
    for _, Route in ipairs(Level.routes or {}) do
      if Route.kind == "SnailPath" and Route.producer then
        Effects[1] = {
          kind = "advanceRouteProduction"
        }
        break
      end
    end
  end
  return Effects
end

return Match3Failure.Expose(Match3SnailPathMechanismRule)
