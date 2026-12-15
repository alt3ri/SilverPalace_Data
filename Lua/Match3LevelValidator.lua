local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3LevelValidator = {}

local function Integer(Count, Min, Max)
  return type(Count) == "number" and 0 == Count % 1 and Min <= Count and Count <= Max
end

function Match3LevelValidator.Check(Level, Catalog)
  local Fields = {
    schemaVersion = true,
    id = true,
    name = true,
    rows = true,
    cols = true,
    moves = true,
    seed = true,
    goals = true,
    items = true,
    cells = true,
    colorWeights = true,
    stars = true,
    producers = true,
    producerPolicy = true,
    collectors = true,
    restrictions = true,
    ropes = true,
    portals = true,
    source = true,
    itemSlots = true,
    refill = true,
    allowInitialMatches = true,
    allowDeadlock = true,
    presentationOverrides = true,
    routes = true,
    initializers = true,
    edgeObstacles = true,
    collectionQuotas = true,
    digMode = true,
    sharedProduction = true
  }
  for Key in pairs(Level) do
    if not Fields[Key] then
      return Match3Failure.Reject("\230\156\170\231\159\165\229\133\179\229\141\161\229\173\151\230\174\181\239\188\154" .. tostring(Key))
    end
  end
  if 2 ~= Level.schemaVersion then
    return Match3Failure.Reject("\228\187\133\230\148\175\230\140\129schema v2")
  end
  if Level.producerPolicy ~= nil and Level.producerPolicy ~= "ExplicitMouthsV1" then
    return Match3Failure.Reject("\230\156\170\231\159\165\231\148\159\228\186\167\229\143\163\230\139\147\230\137\145\231\173\150\231\149\165")
  end
  require(Match3ModulePath .. "Core/Match3CollectionQuotaResolver").Validate(Level)
  if not Integer(Level.rows, 1, 30) or not Integer(Level.cols, 1, 9) then
    return Match3Failure.Reject("\231\155\152\233\157\162\229\176\186\229\175\184\228\184\141\230\148\175\230\140\129")
  end
  if not Integer(Level.moves, 1, 999) then
    return Match3Failure.Reject("\230\173\165\230\149\176\229\191\133\233\161\187\228\184\1861\226\128\148999")
  end
  if not Integer(Level.seed or 1, 0, 4294967295) then
    return Match3Failure.Reject("\231\167\141\229\173\144\229\191\133\233\161\187\228\184\186uint32")
  end
  if not (type(Level.goals) == "table" and #Level.goals >= 1) or not (#Level.goals <= 3) then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\156\1371\226\128\1483\228\184\170\231\155\174\230\160\135")
  end
  local GoalCount = 0
  for Key in pairs(Level.goals) do
    if not Integer(Key, 1, #Level.goals) then
      return Match3Failure.Reject("\231\155\174\230\160\135\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132\239\188\140\228\184\141\232\131\189\229\144\171\230\156\170\230\182\136\232\180\185\231\154\132\233\148\174")
    end
    GoalCount = GoalCount + 1
  end
  if GoalCount ~= #Level.goals then
    return Match3Failure.Reject("\231\155\174\230\160\135\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132\239\188\140\228\184\141\232\131\189\229\144\171\231\169\186\230\180\158")
  end
  for _, Goal in ipairs(Level.goals) do
    if type(Goal) ~= "table" or type(Goal.kind) ~= "string" or Goal.kind == "" then
      return Match3Failure.Reject("\231\155\174\230\160\135\229\191\133\233\161\187\228\184\186\229\144\171\230\156\137\230\149\136kind\231\154\132\232\161\168")
    end
    local GoalDef = Catalog.Get("Goals", Goal.kind)
    if not Integer(Goal.count, 1, 1000000000) then
      return Match3Failure.Reject("\231\155\174\230\160\135\230\149\176\233\135\143\230\151\160\230\149\136")
    end
    for Key in pairs(Goal) do
      if "kind" ~= Key and "count" ~= Key and ("type" ~= Key or not GoalDef.requiresType) and not (GoalDef.configFields or {})[Key] then
        return Match3Failure.Reject("\231\155\174\230\160\135\232\167\132\229\136\153\228\184\141\230\142\165\229\143\151\229\173\151\230\174\181\239\188\154" .. Goal.kind .. "." .. tostring(Key))
      end
    end
    if GoalDef.requiresType and nil == Goal.type then
      return Match3Failure.Reject("\231\155\174\230\160\135\231\188\186\229\176\145\229\174\158\228\189\147\231\177\187\229\158\139")
    end
    if nil ~= Goal.type then
      if type(Goal.type) ~= "string" or Goal.type == "" then
        return Match3Failure.Reject("\231\155\174\230\160\135\229\174\158\228\189\147\231\177\187\229\158\139\229\191\133\233\161\187\228\184\186\233\157\158\231\169\186\229\173\151\231\172\166\228\184\178")
      end
      local EntityDefinition = Catalog.Get("Entities", Goal.type)
      if EntityDefinition.allowsGoal == false then
        return Match3Failure.Reject("\229\141\160\228\189\141\229\174\158\228\189\147\228\184\141\232\131\189\228\189\156\228\184\186\231\139\172\231\171\139\231\155\174\230\160\135\239\188\154" .. Goal.type)
      end
      if EntityDefinition.goalKinds and not EntityDefinition.goalKinds[Goal.kind] then
        return Match3Failure.Reject("\229\174\158\228\189\147\228\184\141\230\148\175\230\140\129\232\175\165\231\155\174\230\160\135\229\141\149\228\189\141\239\188\154" .. Goal.type .. "/" .. Goal.kind)
      end
      if GoalDef.requiresProperty and not EntityDefinition[GoalDef.requiresProperty] then
        return Match3Failure.Reject("\231\155\174\230\160\135\229\174\158\228\189\147\228\184\141\230\148\175\230\140\129\239\188\154" .. Goal.kind .. "/" .. Goal.type)
      end
    end
    if nil ~= Goal.color and not Integer(Goal.color, 1, 6) then
      return Match3Failure.Reject("\231\155\174\230\160\135\233\162\156\232\137\178\230\151\160\230\149\136")
    end
    if GoalDef.Validate then
      GoalDef.Validate(Goal, Level)
    end
  end
  for Name, Count in pairs(Level.items or {}) do
    Catalog.Get("Items", Name)
    if not Integer(Count, 0, 999) then
      return Match3Failure.Reject("\233\129\147\229\133\183\229\186\147\229\173\152\230\151\160\230\149\136")
    end
  end
  
  local function Entity(Entity, Slot)
    Match3EntitySpecValidator.Check(Entity, Slot, Catalog)
  end
  
  local Cells = Level.cells or {}
  for Key, Cell in pairs(Cells) do
    if not Integer(Key, 1, Level.rows * Level.cols) then
      return Match3Failure.Reject("\230\160\188\229\173\144\231\180\162\229\188\149\232\182\138\231\149\140")
    end
    local CellFields = {
      content = true,
      cover = true,
      ground = true,
      underlay = true,
      hole = true,
      randomAnimal = true,
      randomSpecial = true,
      initialEmpty = true
    }
    for Field in pairs(Cell) do
      if not CellFields[Field] then
        return Match3Failure.Reject("\230\156\170\231\159\165\230\160\188\229\173\144\229\173\151\230\174\181\239\188\154" .. tostring(Field))
      end
    end
    if nil ~= Cell.hole and type(Cell.hole) ~= "boolean" then
      return Match3Failure.Reject("hole\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
    end
    if nil ~= Cell.randomAnimal then
      if type(Cell.randomAnimal) ~= "boolean" then
        return Match3Failure.Reject("cells[" .. Key .. "].randomAnimal\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
      end
      if Cell.randomAnimal and Cell.hole then
        return Match3Failure.Reject("cells[" .. Key .. "].randomAnimal\228\184\141\232\131\189\228\189\141\228\186\142\231\169\186\230\180\158")
      end
    end
    if nil ~= Cell.initialEmpty then
      if true ~= Cell.initialEmpty then
        return Match3Failure.Reject("cells[" .. Key .. "].initialEmpty\229\143\170\232\131\189\230\152\190\229\188\143\228\184\186true")
      end
      if Cell.hole or Cell.content or Cell.randomAnimal or Cell.randomSpecial then
        return Match3Failure.Reject("cells[" .. Key .. "].initialEmpty\228\184\142\231\169\186\230\180\158/\229\136\157\231\155\152\229\134\133\229\174\185\231\137\169\229\134\178\231\170\129")
      end
    end
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      if Cell[Slot] then
        if Cell.hole then
          return Match3Failure.Reject("\231\169\186\230\180\158\228\184\141\232\131\189\230\148\190\229\174\158\228\189\147")
        end
        Entity(Cell[Slot], Slot)
      end
    end
    if Cell.cover and not Catalog.Get("Entities", Cell.cover.type).allowsEmptyContent then
      local CoverDefinition = Catalog.Get("Entities", Cell.cover.type)
      if CoverDefinition.hostProperty and Cell.content and not Catalog.Get("Entities", Cell.content.type)[CoverDefinition.hostProperty] then
        return Match3Failure.Reject("\232\166\134\231\155\150\229\177\130\229\174\191\228\184\187\228\184\141\230\148\175\230\140\129\239\188\154" .. Cell.cover.type)
      end
      if (not Cell.content or not Catalog.Get("Entities", Cell.content.type).matchable) and not Cell.randomAnimal then
        return Match3Failure.Reject("\232\166\134\231\155\150\229\177\130\229\191\133\233\161\187\229\140\133\229\144\171\229\138\168\231\137\169\230\136\150\230\152\190\229\188\143\233\154\143\230\156\186\229\138\168\231\137\169")
      end
    end
    if Cell.randomSpecial then
      Catalog.Get("Specials", Cell.randomSpecial)
    end
  end
  Catalog.Get("Mechanisms", "DigWindow").Validate(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3InitialHostResolver").Validate(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3Footprint").Check(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").CheckLevel(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3RouteGraph").Check(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3RouteObstacleResolver").CheckLevel(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3RouteQueueResolver").CheckLevel(Level, Catalog)
  require(Match3ModulePath .. "Core/Match3InitializationResolver").Check(Level, Catalog)
  
  local function Position(Key)
    local RowIndex, ColumnIndex = Key:match("^(%d+),(%d+)$")
    RowIndex, ColumnIndex = tonumber(RowIndex), tonumber(ColumnIndex)
    if not (RowIndex and Integer(RowIndex, 1, Level.rows)) or not Integer(ColumnIndex, 1, Level.cols) then
      return Match3Failure.Reject("\230\151\160\230\149\136\230\160\188\229\157\144\230\160\135\239\188\154" .. Key)
    end
    if (Cells[(RowIndex - 1) * Level.cols + ColumnIndex] or {}).hole then
      return Match3Failure.Reject("\230\156\186\229\136\182\228\189\141\228\186\142\231\169\186\230\180\158\239\188\154" .. Key)
    end
    return RowIndex, ColumnIndex
  end
  
  for Key, Types in pairs(Level.collectors or {}) do
    Position(Key)
    if not (#Types > 0) then
      return Match3Failure.Reject("\230\148\182\233\155\134\229\143\163\231\188\186\229\176\145\231\177\187\229\158\139")
    end
    for _, Id in ipairs(Types) do
      if not Catalog.Get("Entities", Id).collectible then
        return Match3Failure.Reject("\230\148\182\233\155\134\229\143\163\231\177\187\229\158\139\228\184\141\229\143\175\230\148\182\233\155\134")
      end
    end
  end
  for Key, Flags in pairs(Level.restrictions or {}) do
    Position(Key)
    Catalog.Get("Mechanisms", "ThrowRestriction").Validate(Flags, Catalog, "restrictions[" .. Key .. "]")
  end
  local Allowed = {
    entity = true,
    aliveMax = true,
    totalMax = true,
    repeatCount = true,
    useLevelColors = true,
    colorWeights = true
  }
  for Key, Producer in pairs(Level.producers or {}) do
    Position(Key)
    for Field in pairs(Producer) do
      if "queue" ~= Field and "queuePolicy" ~= Field and "cycleTimes" ~= Field and "sharedGroup" ~= Field then
        return Match3Failure.Reject("\230\156\170\231\159\165\231\148\159\228\186\167\229\173\151\230\174\181\239\188\154" .. Field)
      end
    end
    if nil ~= Producer.sharedGroup then
      if "string" ~= type(Producer.sharedGroup) or not Level.sharedProduction then
        return Match3Failure.Reject("\231\148\159\228\186\167sharedGroup\229\191\133\233\161\187\229\188\149\231\148\168\230\152\190\229\188\143\229\133\177\228\186\171\231\148\159\228\186\167\233\133\141\231\189\174")
      end
      if nil ~= Producer.queue and Producer.queuePolicy ~= "FiniteSequenceV1" then
        return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167\229\143\170\232\131\189\230\151\160\233\152\159\229\136\151\230\136\150\230\142\165\230\156\137\233\153\144\229\137\141\231\188\128\239\188\140\228\184\141\232\131\189\230\142\165\230\176\184\228\184\141\232\128\151\229\176\189\231\154\132\229\190\170\231\142\175\233\152\159\229\136\151")
      end
    end
    if nil ~= Producer.queuePolicy and Producer.queuePolicy ~= "FiniteSequenceV1" and Producer.queuePolicy ~= "WeightedFallbackV1" then
      return Match3Failure.Reject("\230\156\170\231\159\165\231\148\159\228\186\167\233\152\159\229\136\151\231\173\150\231\149\165")
    end
    if Producer.queuePolicy ~= "FiniteSequenceV1" and nil ~= Producer.cycleTimes then
      return Match3Failure.Reject("cycleTimes\228\187\133\233\153\144FiniteSequenceV1")
    end
    local bWeighted = Producer.queuePolicy == "WeightedFallbackV1"
    if bWeighted and (nil ~= Producer.queue or nil ~= Producer.sharedGroup) then
      return Match3Failure.Reject("\230\153\174\233\128\154\229\138\160\230\157\131\231\148\159\228\186\167\229\143\163\228\184\141\232\131\189\230\183\183\229\133\165\233\152\159\229\136\151\230\136\150\229\133\177\228\186\171\231\187\132")
    end
    if not bWeighted and (not (nil == Producer.queue and Producer.sharedGroup) or Producer.queuePolicy) and ("table" ~= type(Producer.queue) or not (#Producer.queue > 0)) then
      return Match3Failure.Reject("\231\148\159\228\186\167\233\152\159\229\136\151\228\184\186\231\169\186")
    end
    for _, Entry in ipairs(Producer.queue or {}) do
      for Field in pairs(Entry) do
        if not Allowed[Field] then
          return Match3Failure.Reject("\230\156\170\231\159\165\233\152\159\229\136\151\229\173\151\230\174\181\239\188\154" .. Field)
        end
      end
      if not Producer.queuePolicy and nil ~= Entry.repeatCount then
        return Match3Failure.Reject("repeatCount\228\187\133\233\153\144FiniteSequenceV1")
      end
      local ProbeSpec = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Mechanisms/Match3ProducerColorSelectionRule").Validate(Entry, Catalog)
      for _, Field in ipairs({"aliveMax", "totalMax"}) do
        if nil ~= Entry[Field] and not Integer(Entry[Field], 0, 1000000) then
          return Match3Failure.Reject("\231\148\159\228\186\167\233\153\144\229\136\182\230\151\160\230\149\136")
        end
      end
      if not Match3BoardModel.QuerySlot(nil, {content = ProbeSpec}, "content", "movable", Catalog) then
        return Match3Failure.Reject("\231\148\159\228\186\167\229\174\158\228\189\147\229\191\133\233\161\187\229\143\175\230\142\137\232\144\189")
      end
    end
    if Producer.queuePolicy == "FiniteSequenceV1" then
      require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Mechanisms/Match3FiniteSequenceProducerRule").Validate(Producer)
    end
  end
  Catalog.Get("Mechanisms", "SharedProduction").Validate(Level, Catalog)
  local Weights = Level.colorWeights or {
    1,
    1,
    1,
    1,
    1,
    1
  }
  if 6 ~= #Weights then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\143\144\228\190\155\229\133\173\232\137\178\230\157\131\233\135\141")
  end
  local Total = 0
  for _, Weight in ipairs(Weights) do
    if not Integer(Weight, 0, 10000) then
      return Match3Failure.Reject("\233\162\156\232\137\178\230\157\131\233\135\141\230\151\160\230\149\136")
    end
    Total = Total + Weight
  end
  if not (Total > 0) then
    return Match3Failure.Reject("\233\162\156\232\137\178\230\157\131\233\135\141\228\184\141\232\131\189\229\133\168\233\155\182")
  end
  local Edges, Incoming = {}, {}
  local Portal = Catalog.Get("Mechanisms", "Portal")
  local Rope = Catalog.Get("Mechanisms", "Rope")
  for Key, Target in pairs(Level.portals or {}) do
    Position(Key)
    Position(tostring(Target.r) .. "," .. tostring(Target.c))
  end
  for Key, Value in pairs(Level.ropes or {}) do
    local SourceCell, Board = Key:match("^([^:]+):([^:]+)$")
    if not (SourceCell and Board) or true ~= Value then
      return Match3Failure.Reject("\231\187\179\232\190\185\230\160\188\229\188\143\233\148\153\232\175\175")
    end
    local RowIndex, ColumnIndex = Position(SourceCell)
    local TargetRowIndex, TargetColumnIndex = Position(Board)
    if 1 ~= math.abs(RowIndex - TargetRowIndex) + math.abs(ColumnIndex - TargetColumnIndex) or Match3BoardModel.Edge(RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex) ~= Key then
      return Match3Failure.Reject("\231\187\179\232\190\185\228\184\141\230\152\175\232\167\132\232\140\131\231\155\184\233\130\187\232\190\185")
    end
  end
  for RowIndex = 1, Level.rows do
    for ColumnIndex = 1, Level.cols do
      local Index = (RowIndex - 1) * Level.cols + ColumnIndex
      local TargetRowIndex, TargetColumnIndex = Portal.Destination(Level, RowIndex, ColumnIndex)
      local OtherIndex = (TargetRowIndex - 1) * Level.cols + TargetColumnIndex
      if not (Cells[Index] or {}).hole and TargetRowIndex >= 1 and TargetRowIndex <= Level.rows and TargetColumnIndex >= 1 and TargetColumnIndex <= Level.cols and not (Cells[OtherIndex] or {}).hole and not Rope.Blocks(Level, RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex) then
        if Incoming[OtherIndex] then
          return Match3Failure.Reject("\230\142\137\232\144\189\229\155\190\230\156\137\229\164\154\228\184\170\232\190\147\229\133\165\239\188\154" .. OtherIndex)
        end
        Incoming[OtherIndex] = true
        Edges[Index] = OtherIndex
      end
    end
  end
  local Visiting, Done = {}, {}
  
  local function Visit(Index)
    if Visiting[Index] then
      return Match3Failure.Reject("\230\142\137\232\144\189\229\155\190\229\173\152\229\156\168\231\142\175")
    end
    if Done[Index] then
      return
    end
    Visiting[Index] = true
    if Edges[Index] then
      Visit(Edges[Index])
    end
    Visiting[Index] = nil
    Done[Index] = true
  end
  
  for Index = 1, Level.rows * Level.cols do
    Visit(Index)
  end
  if Level.stars then
    if 3 ~= #Level.stars then
      return Match3Failure.Reject("\228\184\137\230\152\159\233\152\136\229\128\188\230\149\176\233\135\143\233\148\153\232\175\175")
    end
    if not (Level.stars[1] > 0 and Level.stars[2] >= Level.stars[1]) or not (Level.stars[3] >= Level.stars[2]) then
      return Match3Failure.Reject("\228\184\137\230\152\159\233\152\136\229\128\188\229\191\133\233\161\187\233\128\146\229\162\158")
    end
  end
  if Level.itemSlots then
    if not (#Level.itemSlots >= 2) or not (#Level.itemSlots <= 4) then
      return Match3Failure.Reject("\230\184\184\231\142\169\230\168\161\229\188\143\229\191\133\233\161\187\230\152\190\231\164\1862\226\128\1484\228\184\170\233\129\147\229\133\183\230\167\189")
    end
    local Seen = {}
    for _, Id in ipairs(Level.itemSlots) do
      Catalog.Get("Items", Id)
      if Seen[Id] then
        return Match3Failure.Reject("\233\135\141\229\164\141\233\129\147\229\133\183\230\167\189")
      end
      Seen[Id] = true
    end
  end
  
  local function ValidateEntityLevelReferences(Value, Depth)
    if type(Value) ~= "table" then
      return
    end
    if not (Depth <= 40) then
      return Match3Failure.Reject("\229\133\179\229\141\161\229\174\158\228\189\147\229\188\149\231\148\168\229\181\140\229\165\151\232\191\135\230\183\177/\229\190\170\231\142\175")
    end
    local Definition = type(Value.type) == "string" and Catalog.loaded["Entities/" .. Value.type]
    if Definition and Definition.ValidateLevel then
      Definition.ValidateLevel(Value, Level)
    end
    for _, Child in pairs(Value) do
      ValidateEntityLevelReferences(Child, Depth + 1)
    end
  end
  
  for _, Root in ipairs({
    "cells",
    "producers",
    "routes",
    "initializers"
  }) do
    ValidateEntityLevelReferences(Level[Root], 0)
  end
  return true
end

return Match3Failure.Expose(Match3LevelValidator)
