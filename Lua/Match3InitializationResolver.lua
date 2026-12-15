local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3InitializationResolver = {}

function Match3InitializationResolver.Check(Level, Catalog)
  local Initializers = Level.initializers
  if nil == Initializers then
    Initializers = {}
  end
  Match3EntitySpecValidator.CheckArray(Initializers, 0, 16, "initializers")
  local Seen = {}
  for _, Definition in ipairs(Initializers) do
    if type(Definition) ~= "table" then
      return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\233\161\185\229\191\133\233\161\187\230\152\175\230\149\176\230\141\174\232\161\168")
    end
    if not (type(Definition.id) == "string" and #Definition.id > 0 and #Definition.id <= 128) or not not Seen[Definition.id] then
      return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150ID\231\188\186\229\164\177/\233\135\141\229\164\141")
    end
    Seen[Definition.id] = true
    local Mechanism = Catalog.Get("Mechanisms", Definition.kind)
    if type(Mechanism.ValidateInitialization) ~= "function" or "function" ~= type(Mechanism.BuildInitialization) then
      return Match3Failure.Reject("\230\156\186\229\136\182\230\178\161\230\156\137\229\136\157\229\167\139\229\140\150\232\131\189\229\138\155\239\188\154" .. tostring(Definition.kind))
    end
    Mechanism.ValidateInitialization(Level, Definition, Catalog)
  end
end

local function PlaceFootprint(Board, Catalog, Request)
  if type(Request) ~= "table" then
    return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\231\148\159\230\136\144\232\175\183\230\177\130\229\191\133\233\161\187\230\152\175\230\149\176\230\141\174\232\161\168")
  end
  for Field in pairs(Request) do
    if "r" ~= Field and "c" ~= Field and "entity" ~= Field then
      return Match3Failure.Reject("\230\156\170\231\159\165\229\136\157\229\167\139\229\140\150\231\148\159\230\136\144\229\173\151\230\174\181\239\188\154" .. tostring(Field))
    end
  end
  local HeadCell = Match3BoardModel.Get(Board, Request.r, Request.c)
  if not HeadCell or not not HeadCell.hole then
    return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\229\164\180\233\131\168\229\157\144\230\160\135\230\151\160\230\149\136")
  end
  Match3EntitySpecValidator.Check(Request.entity, "underlay", Catalog)
  local Shape = Match3Footprint.Shape(Request.entity, Catalog)
  if not Match3Footprint.CanFullyReveal(Board, Request.r, Shape) then
    return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\229\164\154\230\160\188\229\174\158\228\189\147\229\156\168\230\137\128\230\156\137\233\152\182\230\174\181\229\157\135\230\151\160\230\179\149\229\174\140\230\149\180\230\152\190\233\156\178\239\188\154" .. Request.entity.type .. "/row=" .. Request.r)
  end
  local Targets = {}
  for RowOffset = 0, Shape.rows - 1 do
    for ColumnOffset = 0, Shape.cols - 1 do
      local Cell = Match3BoardModel.Get(Board, Request.r + RowOffset, Request.c + ColumnOffset)
      if not Cell or Cell.hole or not not Cell.underlay then
        return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\229\164\154\230\160\188\232\140\131\229\155\180\232\182\138\231\149\140/\231\169\186\230\180\158/\229\141\160\231\148\168")
      end
      Targets[#Targets + 1] = Cell
    end
  end
  HeadCell.underlay = Match3BoardModel.Entity(Board, Request.entity)
  for Index = 2, #Targets do
    Targets[Index].underlay = Match3BoardModel.Entity(Board, {
      type = "Body",
      headItemType = Request.entity.type,
      headPos = {
        r = Request.r,
        c = Request.c
      }
    })
  end
  return HeadCell.underlay.id
end

function Match3InitializationResolver.Apply(Board, Catalog)
  if Board.level.initializers == nil then
    return Board
  end
  Match3InitializationResolver.Check(Board.level, Catalog)
  if 0 == #Board.level.initializers then
    return Board
  end
  if Board.initializationResults then
    return Match3Failure.Reject("\229\144\140\228\184\128\230\163\139\231\155\152\228\184\141\232\131\189\233\135\141\229\164\141\229\186\148\231\148\168\229\136\157\229\167\139\229\140\150\230\156\186\229\136\182")
  end
  local Candidate = Match3Util.Copy(Board)
  Candidate.initializationResults = {}
  local Ordered = Match3Util.Copy(Board.level.initializers)
  table.sort(Ordered, function(Left, Right)
    return Left.id < Right.id
  end)
  for _, Definition in ipairs(Ordered) do
    local Mechanism = Catalog.Get("Mechanisms", Definition.kind)
    local Requests = Mechanism.BuildInitialization(Match3Util.Copy(Candidate), Definition, Catalog, Candidate.rng)
    Match3EntitySpecValidator.CheckArray(Requests, 0, Candidate.rows * Candidate.cols, "\229\136\157\229\167\139\229\140\150\231\148\159\230\136\144\232\175\183\230\177\130")
    local Created = {}
    for _, Request in ipairs(Requests) do
      local HeadId = PlaceFootprint(Candidate, Catalog, Request)
      Created[#Created + 1] = {
        id = HeadId,
        type = Request.entity.type,
        r = Request.r,
        c = Request.c,
        state = Request.entity.state or 0
      }
    end
    Candidate.initializationResults[#Candidate.initializationResults + 1] = {
      id = Definition.id,
      kind = Definition.kind,
      count = #Created,
      heads = Created
    }
  end
  if not Match3BoardModel.Check(Candidate, Catalog) then
    return Match3Failure.Reject("Core/Match3InitializationResolver.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return Candidate
end

return Match3Failure.Expose(Match3InitializationResolver)
