local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3RouteGraph = {}
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")

function Match3RouteGraph.Key(Position)
  return Position.r .. "," .. Position.c
end

function Match3RouteGraph.Check(Level, Catalog)
  local Routes = Level.routes or {}
  if type(Routes) ~= "table" then
    return Match3Failure.Reject("routes\229\191\133\233\161\187\228\184\186\230\149\176\231\187\132")
  end
  local Ids, Occupied = {}, {}
  for Key in pairs(Routes) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= #Routes) then
      return Match3Failure.Reject("routes\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132")
    end
  end
  for _, Route in ipairs(Routes) do
    if type(Route) ~= "table" then
      return Match3Failure.Reject("\232\183\175\231\186\191\229\191\133\233\161\187\228\184\186\230\149\176\230\141\174\232\161\168")
    end
    if not (type(Route.id) == "string" and #Route.id > 0 and #Route.id <= 128) or not not Ids[Route.id] then
      return Match3Failure.Reject("\232\183\175\231\186\191ID\231\188\186\229\164\177/\233\135\141\229\164\141")
    end
    Ids[Route.id] = true
    if "string" ~= type(Route.kind) then
      return Match3Failure.Reject("\232\183\175\231\186\191\231\188\186\229\176\145\230\156\186\229\136\182\231\177\187\229\158\139\239\188\154" .. Route.id)
    end
    local Definition = Catalog.Get("Mechanisms", Route.kind)
    if type(Definition.ValidateRoute) ~= "function" then
      return Match3Failure.Reject("\230\156\186\229\136\182\228\184\141\230\148\175\230\140\129\232\183\175\231\186\191\239\188\154" .. Route.kind)
    end
    local CommonFields = {
      id = true,
      kind = true,
      nodes = true,
      bLoop = true
    }
    for Field in pairs(Route) do
      if not CommonFields[Field] and not (Definition.routeFields or {})[Field] then
        return Match3Failure.Reject("\230\156\170\231\159\165\232\183\175\231\186\191\229\173\151\230\174\181\239\188\154" .. tostring(Field))
      end
    end
    local MinimumNodes = Definition.minimumRouteNodes or 2
    if type(MinimumNodes) ~= "number" or 0 ~= MinimumNodes % 1 or not (MinimumNodes >= 1) then
      return Match3Failure.Reject("\230\156\186\229\136\182\230\156\128\229\176\143\232\138\130\231\130\185\230\149\176\230\151\160\230\149\136")
    end
    if Definition.allowsSharedRouteCells ~= nil and type(Definition.allowsSharedRouteCells) ~= "boolean" then
      return Match3Failure.Reject("\230\156\186\229\136\182allowsSharedRouteCells\229\191\133\233\161\187\228\184\186bool\239\188\154" .. Route.kind)
    end
    if type(Route.bLoop) ~= "boolean" then
      return Match3Failure.Reject("\232\183\175\231\186\191bLoop\229\191\133\233\161\187\230\152\190\229\188\143\229\163\176\230\152\142\239\188\154" .. Route.id)
    end
    if not ("table" == type(Route.nodes) and MinimumNodes <= #Route.nodes) or not (#Route.nodes <= Level.rows * Level.cols) then
      return Match3Failure.Reject("\232\183\175\231\186\191\232\138\130\231\130\185\230\149\176\230\151\160\230\149\136\239\188\154" .. Route.id)
    end
    for Index in pairs(Route.nodes) do
      if not (type(Index) == "number" and 0 == Index % 1 and Index >= 1) or not (Index <= #Route.nodes) then
        return Match3Failure.Reject("\232\183\175\231\186\191nodes\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132\239\188\154" .. Route.id)
      end
    end
    Occupied[Route.kind] = Occupied[Route.kind] or {}
    local Visited = {}
    for Index, Position in ipairs(Route.nodes) do
      if type(Position) ~= "table" then
        return Match3Failure.Reject("\232\183\175\231\186\191\232\138\130\231\130\185\229\191\133\233\161\187\228\184\186\229\157\144\230\160\135\239\188\154" .. Route.id)
      end
      for Field in pairs(Position) do
        if "r" ~= Field and "c" ~= Field then
          return Match3Failure.Reject("\230\156\170\231\159\165\232\183\175\231\186\191\232\138\130\231\130\185\229\173\151\230\174\181\239\188\154" .. tostring(Field))
        end
      end
      for Field, Maximum in pairs({
        r = Level.rows,
        c = Level.cols
      }) do
        local Value = Position[Field]
        if not (type(Value) == "number" and 0 == Value % 1 and Value >= 1) or not (Maximum >= Value) then
          return Match3Failure.Reject("\232\183\175\231\186\191\229\157\144\230\160\135\232\182\138\231\149\140\239\188\154" .. Route.id)
        end
      end
      local Cell = (Level.cells or {})[(Position.r - 1) * Level.cols + Position.c] or {}
      if Cell.hole then
        return Match3Failure.Reject("\232\183\175\231\186\191\228\184\141\232\131\189\231\187\143\232\191\135\231\169\186\230\180\158\239\188\154" .. Route.id)
      end
      local Key = Match3RouteGraph.Key(Position)
      if Visited[Key] then
        return Match3Failure.Reject("\229\144\140\228\184\128\232\183\175\231\186\191\233\135\141\229\164\141\230\160\188\239\188\154" .. Route.id .. "/" .. Key)
      end
      if not Definition.allowsSharedRouteCells and not not Occupied[Route.kind][Key] then
        return Match3Failure.Reject("\229\144\140\231\177\187\232\183\175\231\186\191\233\135\141\229\143\160\239\188\154" .. Route.id .. "/" .. Key)
      end
      Visited[Key] = true
      Occupied[Route.kind][Key] = true
      if Index > 1 then
        local Previous = Route.nodes[Index - 1]
        if 1 ~= math.abs(Position.r - Previous.r) + math.abs(Position.c - Previous.c) then
          return Match3Failure.Reject("\232\183\175\231\186\191\229\134\133\233\131\168\232\138\130\231\130\185\228\184\141\231\155\184\233\130\187\239\188\154" .. Route.id)
        end
      end
    end
    Definition.ValidateRoute(Route)
  end
end

function Match3RouteGraph.BuildIndex(Level, Catalog)
  Match3RouteGraph.Check(Level, Catalog)
  local Index = {
    rows = Level.rows,
    cols = Level.cols,
    routes = {},
    members = {}
  }
  local Routes = {}
  for _, Route in ipairs(Level.routes or {}) do
    Routes[#Routes + 1] = Route
  end
  table.sort(Routes, function(Left, Right)
    return Left.id < Right.id
  end)
  for _, Route in ipairs(Routes) do
    local Copy = Match3Util.Copy(Route)
    Index.routes[Route.id] = Copy
    for NodeIndex, Position in ipairs(Route.nodes) do
      Copy.nodes[NodeIndex] = {
        r = Position.r,
        c = Position.c
      }
      local Key = Match3RouteGraph.Key(Position)
      local Members = Index.members[Key] or {}
      Index.members[Key] = Members
      Members[#Members + 1] = {
        routeId = Route.id,
        kind = Route.kind,
        nodeIndex = NodeIndex,
        bStart = not Route.bLoop and 1 == NodeIndex,
        bEnd = not Route.bLoop and NodeIndex == #Route.nodes
      }
    end
  end
  return Index
end

function Match3RouteGraph.GetMemberships(Index, RowIndex, ColumnIndex, Kind)
  if nil ~= Kind and type(Kind) ~= "string" then
    return Match3Failure.Reject("\232\183\175\231\186\191\230\136\144\229\145\152\230\159\165\232\175\162Kind\229\191\133\233\161\187\228\184\186\229\173\151\231\172\166\228\184\178\230\136\150nil")
  end
  local Members = {}
  if type(RowIndex) ~= "number" or type(ColumnIndex) ~= "number" or 0 ~= RowIndex % 1 or 0 ~= ColumnIndex % 1 or RowIndex < 1 or RowIndex > Index.rows or ColumnIndex < 1 or ColumnIndex > Index.cols then
    return Members
  end
  for _, Member in ipairs(Index.members[RowIndex .. "," .. ColumnIndex] or {}) do
    if not Kind or Member.kind == Kind then
      Members[#Members + 1] = {
        routeId = Member.routeId,
        kind = Member.kind,
        nodeIndex = Member.nodeIndex,
        bStart = Member.bStart,
        bEnd = Member.bEnd
      }
    end
  end
  return Members
end

return Match3Failure.Expose(Match3RouteGraph)
