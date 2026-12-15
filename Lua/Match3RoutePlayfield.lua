local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3RoutePlayfield = {}

function Match3RoutePlayfield.IsFullyActive(Board, Route)
  for _, Position in ipairs(Route.nodes) do
    if not Match3Playfield.IsActive(Board, Position) then
      return false
    end
  end
  return true
end

function Match3RoutePlayfield.CheckStages(Level, Catalog)
  local Definition = Level.digMode
  for _, Route in ipairs(Level.routes or {}) do
    local Rule = Catalog.Get("Mechanisms", Route.kind)
    if Rule.digRoutePolicy ~= "ActiveEdgesV1" then
      return Match3Failure.Reject("digMode\239\188\154\232\183\175\231\186\191\230\156\186\229\136\182\230\156\170\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129\239\188\154" .. Route.id)
    end
    if Rule.routeObstacleType then
      local bReachable = false
      for _, Stage in ipairs(Definition.stages) do
        local bInside = true
        for _, Position in ipairs(Route.nodes) do
          bInside = bInside and Position.r >= Stage.topRow and Position.r < Stage.topRow + 9
        end
        bReachable = bReachable or bInside
      end
      if not bReachable then
        return Match3Failure.Reject("digMode.stages\239\188\154\231\186\184\229\184\166\232\183\175\231\186\191\229\156\168\230\137\128\230\156\137\233\152\182\230\174\181\229\157\135\230\151\160\230\179\149\229\174\140\230\149\180\230\152\190\233\156\178\239\188\154" .. Route.id)
      end
    end
  end
end

function Match3RoutePlayfield.FindRetirementBlocker(Board, Catalog, NextTopRow)
  for _, Cell in ipairs(Board.cells) do
    if NextTopRow <= Cell.r then
      break
    end
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      local Rule = Entity and Catalog.Get("Entities", Entity.type)
      if Rule and (Rule.routeObstacle or Rule.routeActor) then
        local Blocker = {
          r = Cell.r,
          c = Cell.c,
          slot = Slot,
          id = Entity.id,
          type = Entity.type,
          routeId = Entity.routeId
        }
        return Blocker
      end
    end
  end
end

return Match3Failure.Expose(Match3RoutePlayfield)
