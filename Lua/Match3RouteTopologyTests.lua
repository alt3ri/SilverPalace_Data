local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3RouteMotionResolver = require(Match3ModulePath .. "Core/Match3RouteMotionResolver")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3RouteTopologyTests = {}

local function MakeLevel()
  local Level = {
    rows = 3,
    cols = 3,
    cells = {},
    routes = {
      {
        id = "Route.Z",
        kind = "StructuralSharedRoute",
        bLoop = false,
        nodes = {
          {r = 1, c = 2},
          {r = 2, c = 2},
          {r = 3, c = 2}
        }
      },
      {
        id = "Route.A",
        kind = "StructuralSharedRoute",
        bLoop = false,
        nodes = {
          {r = 2, c = 1},
          {r = 2, c = 2},
          {r = 2, c = 3}
        }
      }
    }
  }
  return Level
end

function Match3RouteTopologyTests.Run(Catalog)
  local Definition = {allowsSharedRouteCells = true}
  
  function Definition.ValidateRoute(Route)
    if Route.carryPolicy ~= nil then
      return Match3Failure.Reject("\231\187\147\230\158\132\230\181\139\232\175\149\230\156\186\229\136\182\230\178\161\230\156\137\229\134\133\229\174\185\231\137\169\230\144\186\229\184\166\231\173\150\231\149\165")
    end
  end
  
  local Proxy = {}
  
  function Proxy.Get(Category, Id)
    if "Mechanisms" == Category and "StructuralSharedRoute" == Id then
      return Match3Failure.Expose(Definition)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Level = MakeLevel()
  local Before = Match3Util.Encode(Level)
  local Index = Match3RouteGraph.BuildIndex(Level, Proxy)
  if Match3Util.Encode(Level) ~= Before then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Members = Match3RouteGraph.GetMemberships(Index, 2, 2)
  if 2 ~= #Members or Members[1].routeId ~= "Route.A" or Members[2].routeId ~= "Route.Z" then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Members[1].nodeIndex or 2 ~= Members[2].nodeIndex or not not Members[1].bEnd then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3RouteGraph.GetMemberships(Index, 2, 1)[1].bStart then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3RouteGraph.GetMemberships(Index, 3, 2)[1].bEnd then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= #Match3RouteGraph.GetMemberships(Index, 2, 2, "Transmission") then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= #Match3RouteGraph.GetMemberships(Index, 2, 2, "StructuralSharedRoute") then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Position in ipairs({
    {0, 2},
    {4, 2},
    {2, 1.5},
    {1, 1}
  }) do
    if 0 ~= #Match3RouteGraph.GetMemberships(Index, Position[1], Position[2]) then
      return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Members[1].routeId = "Changed"
  if Match3RouteGraph.GetMemberships(Index, 2, 2)[1].routeId ~= "Route.A" then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Index.routes["Route.A"].nodes[1].r = 3
  if Match3Util.Encode(Level) ~= Before then
    return Match3Failure.Reject("\231\180\162\229\188\149\228\191\174\230\148\185\228\184\141\229\190\151\230\179\132\230\188\143\229\136\176\229\133\179\229\141\161")
  end
  local Reordered = MakeLevel()
  Reordered.routes[1], Reordered.routes[2] = Reordered.routes[2], Reordered.routes[1]
  if Match3Util.Encode(Match3RouteGraph.BuildIndex(Level, Proxy).members) ~= Match3Util.Encode(Match3RouteGraph.BuildIndex(Reordered, Proxy).members) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Mixed = MakeLevel()
  Mixed.routes[1].kind, Mixed.routes[1].carryPolicy = "Transmission", "MovableContents"
  local MixedIndex = Match3RouteGraph.BuildIndex(Mixed, Proxy)
  if 2 ~= #Match3RouteGraph.GetMemberships(MixedIndex, 2, 2) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Match3RouteGraph.GetMemberships(MixedIndex, 2, 2, "Transmission") then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Match3RouteGraph.GetMemberships, MixedIndex, 2, 2, false) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Loop = MakeLevel()
  Loop.routes = {
    {
      id = "Loop",
      kind = "StructuralSharedRoute",
      bLoop = true,
      nodes = {
        {r = 1, c = 1},
        {r = 1, c = 2},
        {r = 2, c = 2},
        {r = 2, c = 1}
      }
    }
  }
  local LoopMember = Match3RouteGraph.GetMemberships(Match3RouteGraph.BuildIndex(Loop, Proxy), 1, 1)[1]
  if 1 ~= LoopMember.nodeIndex or LoopMember.bStart or not not LoopMember.bEnd then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Value in ipairs({false, "true"}) do
    Definition.allowsSharedRouteCells = Value
    if Match3Failure.Try(Match3RouteGraph.Check, Level, Proxy) then
      return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Definition.allowsSharedRouteCells = nil
  if Match3Failure.Try(Match3RouteGraph.Check, Level, Proxy) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Definition.allowsSharedRouteCells = true
  local Repeated = MakeLevel()
  Repeated.routes[1].nodes[3] = {r = 1, c = 2}
  if Match3Failure.Try(Match3RouteGraph.Check, Repeated, Proxy) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Hole = MakeLevel()
  Hole.cells[5] = {hole = true}
  if Match3Failure.Try(Match3RouteGraph.BuildIndex, Hole, Proxy) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Belt = MakeLevel()
  for _, Route in ipairs(Belt.routes) do
    Route.kind, Route.carryPolicy = "Transmission", "MovableContents"
  end
  if Match3Failure.Try(Match3RouteGraph.BuildIndex, Belt, Catalog) then
    return Match3Failure.Reject("\228\188\160\233\128\129\229\184\166\228\187\141\229\191\133\233\161\187\230\139\146\231\187\157\229\133\177\228\186\171\229\141\160\231\148\168")
  end
  local Board = {level = Level}
  if Match3Failure.Try(Match3RouteMotionResolver.Advance, Board, Proxy, {routeId = "Route.A"}, {}) then
    return Match3Failure.Reject("Tests/Match3RouteTopologyTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Level) ~= Before then
    return Match3Failure.Reject("\233\148\153\232\175\175\230\144\172\232\191\144\232\183\175\229\190\132\229\191\133\233\161\187\229\156\168\230\148\185\231\155\152/\232\174\176\229\142\187\233\135\141\229\137\141\230\139\146\231\187\157")
  end
end

return Match3Failure.Expose(Match3RouteTopologyTests)
