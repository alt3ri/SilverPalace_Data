local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DigWindowMechanismRule = {}

local function Fields(Value, Allowed, Path)
  if type(Value) ~= "table" then
    return Match3Failure.Reject(Path .. "\239\188\154\229\191\133\233\161\187\230\152\175\232\161\168")
  end
  for Key in pairs(Value) do
    if not Allowed[Key] then
      return Match3Failure.Reject(Path .. "\239\188\154\230\156\170\231\159\165\229\173\151\230\174\181 " .. tostring(Key))
    end
  end
end

local function Array(Value, Minimum, Maximum, Path)
  if type(Value) ~= "table" then
    return Match3Failure.Reject(Path .. "\239\188\154\229\191\133\233\161\187\230\152\175\230\149\176\231\187\132")
  end
  local Count = 0
  for Key in pairs(Value) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= #Value) then
      return Match3Failure.Reject(Path .. "\239\188\154\233\157\158\230\179\149\230\149\176\231\187\132\233\148\174")
    end
    Count = Count + 1
  end
  if not (Count == #Value and Minimum <= Count) or not (Maximum >= Count) then
    return Match3Failure.Reject(Path .. "\239\188\154\230\149\176\231\187\132\230\149\176\233\135\143\230\136\150\232\191\158\231\187\173\230\128\167\230\151\160\230\149\136")
  end
end

function Match3DigWindowMechanismRule.Validate(Level, Catalog)
  local Definition = Level.digMode
  if nil == Definition then
    return
  end
  Fields(Definition, {
    policy = true,
    visibleRows = true,
    retirementPolicy = true,
    stages = true,
    footprintPolicy = true,
    routePolicy = true,
    edgePolicy = true,
    initializationPolicy = true,
    directionalCoverPolicy = true,
    randomSpecialPolicy = true
  }, "digMode")
  if Definition.policy ~= "WindowGatesV1" then
    return Match3Failure.Reject("digMode.policy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143WindowGatesV1")
  end
  if 9 ~= Definition.visibleRows or not (Level.rows > 9) then
    return Match3Failure.Reject("digMode.visibleRows\239\188\154\233\149\191\231\155\152\229\155\186\229\174\1549\232\161\140\232\167\134\231\170\151")
  end
  if Definition.retirementPolicy ~= "FreezeV1" then
    return Match3Failure.Reject("digMode.retirementPolicy\239\188\154\229\191\133\233\161\187\230\152\190\229\188\143FreezeV1")
  end
  if nil ~= Definition.footprintPolicy and Definition.footprintPolicy ~= "VisiblePartsAtomicV1" then
    return Match3Failure.Reject("digMode.footprintPolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143VisiblePartsAtomicV1")
  end
  if nil ~= Definition.routePolicy and Definition.routePolicy ~= "ActiveEdgesV1" then
    return Match3Failure.Reject("digMode.routePolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143ActiveEdgesV1")
  end
  if nil ~= Definition.edgePolicy and Definition.edgePolicy ~= "VisibleEndpointV1" then
    return Match3Failure.Reject("digMode.edgePolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143VisibleEndpointV1")
  end
  if nil ~= Definition.directionalCoverPolicy and Definition.directionalCoverPolicy ~= "ActiveOwnerChainV1" then
    return Match3Failure.Reject("digMode.directionalCoverPolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143ActiveOwnerChainV1")
  end
  Array(Definition.stages, 2, 22, "digMode.stages")
  if nil ~= Definition.initializationPolicy and Definition.initializationPolicy ~= "GlobalBeforeFillV1" then
    return Match3Failure.Reject("digMode.initializationPolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143GlobalBeforeFillV1")
  end
  if next(Level.initializers or {}) then
    if Definition.initializationPolicy ~= "GlobalBeforeFillV1" then
      return Match3Failure.Reject("digMode\239\188\154\229\136\157\229\167\139\229\140\150\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169initializationPolicy=GlobalBeforeFillV1")
    end
    if Definition.footprintPolicy ~= "VisiblePartsAtomicV1" then
      return Match3Failure.Reject("digMode\239\188\154\229\136\157\229\167\139\229\140\150\229\164\154\230\160\188\229\174\158\228\189\147\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169footprintPolicy=VisiblePartsAtomicV1")
    end
    for _, Initializer in ipairs(Level.initializers) do
      if "GlobalBeforeFillV1" ~= Catalog.Get("Mechanisms", Initializer.kind).digInitializationPolicy then
        return Match3Failure.Reject("digMode\239\188\154\229\136\157\229\167\139\229\140\150\230\156\186\229\136\182\230\156\170\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129\239\188\154" .. Initializer.kind)
      end
    end
  end
  if nil ~= next(Level.edgeObstacles or {}) and Definition.edgePolicy ~= "VisibleEndpointV1" then
    return Match3Failure.Reject("digMode\239\188\154\232\190\185\231\188\152\229\174\158\228\189\147\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169edgePolicy=VisibleEndpointV1")
  end
  for Key, Edge in pairs(Level.edgeObstacles or {}) do
    if "VisibleEndpointV1" ~= Catalog.Get("Entities", Edge.entity.type).digEdgePolicy then
      return Match3Failure.Reject("digMode\239\188\154\232\190\185\231\188\152\229\174\158\228\189\147\230\156\170\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129\239\188\154" .. Key)
    end
  end
  if nil ~= next(Level.routes or {}) and Definition.routePolicy ~= "ActiveEdgesV1" then
    return Match3Failure.Reject("digMode\239\188\154\232\183\175\231\186\191\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169routePolicy=ActiveEdgesV1")
  end
  local FootprintHeads = {}
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3InitialSpecialResolver").Validate(Level, Catalog)
  for CellIndex, Cell in pairs(Level.cells or {}) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      local Rule = Entity and Catalog.Get("Entities", Entity.type)
      if Rule and (Rule.directionalCover or Rule.directionalCoverMember) then
        if Definition.directionalCoverPolicy ~= "ActiveOwnerChainV1" then
          return Match3Failure.Reject("digMode\239\188\154\229\174\154\229\144\145\232\191\158\231\187\173\229\174\158\228\189\147\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169directionalCoverPolicy=ActiveOwnerChainV1")
        end
        if "ActiveOwnerChainV1" ~= Rule.digDirectionalCoverPolicy then
          return Match3Failure.Reject("digMode\239\188\154\229\174\154\229\144\145\232\191\158\231\187\173\229\174\158\228\189\147\230\156\170\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129\239\188\154" .. Entity.type)
        end
        if Rule.directionalCover and "ActiveOwnerChainV1" ~= Catalog.Get("Entities", Rule.directionalCover.memberType).digDirectionalCoverPolicy then
          return Match3Failure.Reject("digMode\239\188\154\229\174\154\229\144\145\232\191\158\231\187\173\233\131\168\228\187\182\230\156\170\229\163\176\230\152\142\232\183\168\231\170\151\230\148\175\230\140\129")
        end
      end
      if Rule and (Rule.footprints or Rule.isFootprintBody) then
        if Definition.footprintPolicy ~= "VisiblePartsAtomicV1" then
          return Match3Failure.Reject("digMode\239\188\154\229\164\154\230\160\188\229\174\158\228\189\147\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169footprintPolicy=VisiblePartsAtomicV1")
        end
        if Rule.footprints then
          local Shape = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint").Shape(Entity, Catalog)
          FootprintHeads[#FootprintHeads + 1] = {
            row = math.floor((CellIndex - 1) / Level.cols) + 1,
            shape = Shape
          }
        end
      end
    end
  end
  local UsedGates, PreviousTop = {}, 0
  for StageIndex, Stage in ipairs(Definition.stages) do
    local Path = "digMode.stages[" .. StageIndex .. "]"
    Fields(Stage, {topRow = true, gates = true}, Path)
    if not (type(Stage.topRow) == "number" and 0 == Stage.topRow % 1 and Stage.topRow >= 1 and Stage.topRow <= Level.rows - 8 and PreviousTop < Stage.topRow) or not (Stage.topRow - PreviousTop <= 9) then
      return Match3Failure.Reject(Path .. ".topRow\239\188\154\233\128\146\229\162\1581\226\128\1489\232\161\140\228\184\148\228\184\141\232\131\189\232\182\138\231\149\140/\232\183\179\232\191\135\230\156\170\230\143\173\231\164\186\232\161\140")
    end
    if 1 == StageIndex and 1 ~= Stage.topRow then
      return Match3Failure.Reject(Path .. ".topRow\239\188\154\229\136\157\229\167\139\229\191\133\233\161\187\228\184\1861")
    end
    local bLast = StageIndex == #Definition.stages
    Array(Stage.gates, bLast and 0 or 1, bLast and 0 or 81, Path .. ".gates")
    for GateIndex, Gate in ipairs(Stage.gates) do
      local GatePath = Path .. ".gates[" .. GateIndex .. "]"
      Fields(Gate, {
        r = true,
        c = true,
        slot = true
      }, GatePath)
      if not ("number" == type(Gate.r) and 0 == Gate.r % 1 and Gate.r >= Stage.topRow) or not (Gate.r < Stage.topRow + 9) then
        return Match3Failure.Reject(GatePath .. ".r\239\188\154\233\151\168\230\167\155\229\191\133\233\161\187\228\189\141\228\186\142\232\175\165\233\152\182\230\174\181\229\143\175\231\142\169\232\167\134\231\170\151")
      end
      if not ("number" == type(Gate.c) and 0 == Gate.c % 1 and Gate.c >= 1) or not (Gate.c <= Level.cols) then
        return Match3Failure.Reject(GatePath .. ".c\239\188\154\229\136\151\232\182\138\231\149\140")
      end
      if "content" ~= Gate.slot and "cover" ~= Gate.slot and "ground" ~= Gate.slot then
        return Match3Failure.Reject(GatePath .. ".slot\239\188\154\230\151\160\230\149\136")
      end
      local Cell = (Level.cells or {})[(Gate.r - 1) * Level.cols + Gate.c]
      if not Cell or Cell.hole or not Cell[Gate.slot] then
        return Match3Failure.Reject(GatePath .. "\239\188\154\229\191\133\233\161\187\230\140\135\229\174\154\229\136\157\229\167\139\229\155\186\229\174\154\229\174\158\228\189\147")
      end
      if Catalog.Get("Entities", Cell[Gate.slot].type).allowsDigGate == false then
        return Match3Failure.Reject(GatePath .. "\239\188\154\232\175\165\229\174\158\228\189\147\228\184\141\230\148\175\230\140\129\230\184\133\233\153\164\233\151\168\230\167\155\239\188\136\228\190\139\229\166\130\230\176\184\228\185\133\229\164\180\233\131\168\239\188\137")
      end
      local BoardModel = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3BoardModel")
      if BoardModel.QuerySlot(nil, Cell, Gate.slot, "movable", Catalog) or not not BoardModel.QuerySlot(nil, Cell, Gate.slot, "followsContent", Catalog) then
        return Match3Failure.Reject(GatePath .. "\239\188\154\231\167\187\229\138\168\233\151\168\230\167\155\229\143\175\232\131\189\233\128\128\229\156\186\229\144\142\230\176\184\228\185\133\229\141\161\229\133\179\239\188\140\229\191\133\233\161\187\228\189\191\231\148\168\229\155\186\229\174\154\229\174\158\228\189\147")
      end
      local Key = Gate.r .. "," .. Gate.c .. "/" .. Gate.slot
      if UsedGates[Key] then
        return Match3Failure.Reject(GatePath .. "\239\188\154\233\135\141\229\164\141\233\151\168\230\167\155\228\184\141\232\131\189\229\175\188\232\135\180\229\144\142\231\187\173\233\152\182\230\174\181\232\135\170\229\138\168\232\183\179\232\191\135")
      end
      UsedGates[Key] = true
    end
    PreviousTop = Stage.topRow
  end
  if PreviousTop ~= Level.rows - 8 then
    return Match3Failure.Reject("digMode.stages\239\188\154\230\156\128\229\144\142\233\152\182\230\174\181\229\191\133\233\161\187\229\136\176\232\190\190\230\163\139\231\155\152\229\186\149\233\131\168")
  end
  for _, Head in ipairs(FootprintHeads) do
    if not require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint").CanFullyReveal(Level, Head.row, Head.shape) then
      return Match3Failure.Reject("digMode.stages\239\188\154\229\164\154\230\160\188\229\174\158\228\189\147\229\156\168\230\137\128\230\156\137\233\152\182\230\174\181\229\157\135\230\151\160\230\179\149\229\174\140\230\149\180\230\152\190\233\156\178\239\188\140row=" .. Head.row)
    end
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RoutePlayfield").CheckStages(Level, Catalog)
end

return Match3Failure.Expose(Match3DigWindowMechanismRule)
