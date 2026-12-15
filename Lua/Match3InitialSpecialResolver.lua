local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InitialSpecialResolver = {}

local function Indices(Level)
  local OrderedIndices = {}
  for CellIndex = 1, Level.rows * Level.cols do
    if (Level.cells or {})[CellIndex] or {}.randomSpecial then
      OrderedIndices[#OrderedIndices + 1] = CellIndex
    end
  end
  return OrderedIndices
end

function Match3InitialSpecialResolver.Validate(Level, Catalog)
  local Policy = Level.digMode and Level.digMode.randomSpecialPolicy
  if nil ~= Policy and "SeedInitialSpecialsV1" ~= Policy then
    return Match3Failure.Reject("digMode.randomSpecialPolicy\239\188\154\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143SeedInitialSpecialsV1")
  end
  for _, CellIndex in ipairs(Indices(Level)) do
    local Definition = Level.cells[CellIndex]
    Catalog.Get("Specials", Definition.randomSpecial)
    if not (CellIndex <= 9 * Level.cols) and not Policy then
      return Match3Failure.Reject("digMode\239\188\154\233\154\144\232\151\143randomSpecial\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169randomSpecialPolicy=SeedInitialSpecialsV1")
    end
    if Policy then
      local Path = "cells[" .. CellIndex .. "].randomSpecial"
      if Level.refill == false then
        return Match3Failure.Reject(Path .. "\239\188\154SeedInitialSpecialsV1\233\156\128\232\166\129\230\173\163\229\184\184\232\161\165\230\163\139")
      end
      if Definition.randomAnimal ~= true or Definition.content or not not Definition.hole then
        return Match3Failure.Reject(Path .. "\239\188\154\229\191\133\233\161\187\230\152\175\230\152\190\229\188\143randomAnimal=true\231\154\132\233\157\158\231\169\186\230\180\158\231\169\186\229\134\133\229\174\185\230\167\189\239\188\140\228\184\141\232\131\189\232\166\134\231\155\150\229\155\186\229\174\154\229\174\158\228\189\147")
      end
      for _, Route in ipairs(Level.routes or {}) do
        local Start = (Route.nodes or {})[1]
        if Route.producer and Route.producer.initialCount > 0 and Start and (Start.r - 1) * Level.cols + Start.c == CellIndex then
          return Match3Failure.Reject(Path .. "\239\188\154\228\184\141\232\131\189\228\184\142\232\183\175\231\186\191\231\148\159\228\186\167\229\143\163\231\154\132\229\136\157\229\167\139\230\188\148\229\145\152\228\186\137\231\148\168\229\134\133\229\174\185\230\167\189")
        end
      end
    end
  end
end

local function ParticipatesInMatch(Layout, Catalog, CellIndex)
  for _, Group in ipairs(Match3MatchResolver.Find(Layout, Catalog)) do
    for _, MatchedIndex in ipairs(Group.cells) do
      if MatchedIndex == CellIndex then
        return true
      end
    end
  end
  return false
end

function Match3InitialSpecialResolver.Apply(Board, Catalog)
  if not Board.level.digMode or Board.level.digMode.randomSpecialPolicy == nil then
    return Board
  end
  Match3InitialSpecialResolver.Validate(Board.level, Catalog)
  if Board.initialSpecialResults then
    return Match3Failure.Reject("\229\136\157\231\155\152\233\154\143\230\156\186\231\137\185\230\174\138\228\184\141\232\131\189\233\135\141\229\164\141\229\136\157\229\167\139\229\140\150")
  end
  local Candidate = Match3Util.Copy(Board)
  Candidate.initialSpecialResults = {}
  local Layout = setmetatable({
    cells = Candidate.cells,
    rows = Candidate.rows,
    cols = Candidate.cols
  }, {
    __index = function(_, Key)
      if "digState" ~= Key then
        return Candidate[Key]
      end
    end
  })
  local Weights = Candidate.level.colorWeights or {
    1,
    1,
    1,
    1,
    1,
    1
  }
  for _, CellIndex in ipairs(Indices(Candidate.level)) do
    local Cell = Candidate.cells[CellIndex]
    local Special = Candidate.level.cells[CellIndex].randomSpecial
    if Cell.content or not not Cell.hole then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\230\143\144\228\186\164\229\134\178\231\170\129\239\188\154cells[" .. CellIndex .. "]")
    end
    local Choices, TotalWeight = {}, 0
    for ColorIndex = 1, 6 do
      if Weights[ColorIndex] > 0 then
        Cell.content = {
          type = "Animal",
          color = ColorIndex,
          special = Special
        }
        if Candidate.level.allowInitialMatches or not ParticipatesInMatch(Layout, Catalog, CellIndex) then
          TotalWeight = TotalWeight + Weights[ColorIndex]
          Choices[#Choices + 1] = {color = ColorIndex, cumulativeWeight = TotalWeight}
        end
        Cell.content = nil
      end
    end
    if not (TotalWeight > 0) then
      return Match3Failure.Reject("\229\136\157\231\155\152\233\154\143\230\156\186\231\137\185\230\174\138\230\151\160\229\144\136\230\179\149\233\162\156\232\137\178\239\188\154cells[" .. CellIndex .. "]")
    end
    local Pick = Match3Random.Index(Candidate.rng, TotalWeight)
    for _, Choice in ipairs(Choices) do
      if Pick <= Choice.cumulativeWeight then
        Cell.content = Match3BoardModel.Entity(Candidate, {
          type = "Animal",
          color = Choice.color,
          special = Special
        })
        break
      end
    end
    Candidate.initialSpecialResults[#Candidate.initialSpecialResults + 1] = {
      id = Cell.content.id,
      r = Cell.r,
      c = Cell.c,
      special = Special,
      color = Cell.content.color
    }
  end
  Match3InitialSpecialResolver.Check(Candidate)
  return Candidate
end

function Match3InitialSpecialResolver.Check(Board)
  local Policy = Board.level.digMode and Board.level.digMode.randomSpecialPolicy
  if nil ~= Policy ~= (nil ~= Board.initialSpecialResults) then
    return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\231\173\150\231\149\165/\229\142\134\229\143\178\228\184\141\228\184\128\232\135\180")
  end
  if not Policy then
    return
  end
  if "SeedInitialSpecialsV1" ~= Policy then
    return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\231\173\150\231\149\165\233\157\158\230\179\149")
  end
  local Expected, Seen = Indices(Board.level), {}
  local History = Board.initialSpecialResults
  if type(History) ~= "table" or #History ~= #Expected then
    return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\230\149\176\233\135\143\228\184\141\228\184\128\232\135\180")
  end
  local Count = 0
  for Key in pairs(History) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= #Expected) then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132")
    end
    Count = Count + 1
  end
  if Count ~= #Expected then
    return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\228\184\141\232\131\189\230\156\137\229\173\148\230\180\158")
  end
  for EntryIndex, CellIndex in ipairs(Expected) do
    local Entry, Definition = History[EntryIndex], Board.level.cells[CellIndex]
    if type(Entry) ~= "table" then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\233\161\185\231\188\186\229\164\177")
    end
    for Key in pairs(Entry) do
      if "id" ~= Key and "r" ~= Key and "c" ~= Key and "special" ~= Key and "color" ~= Key then
        return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\230\156\170\231\159\165\229\173\151\230\174\181")
      end
    end
    if not ("number" == type(Entry.id) and 0 == Entry.id % 1 and Entry.id > 0 and Entry.id < Board.nextId) or not not Seen[Entry.id] then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\232\186\171\228\187\189\230\151\160\230\149\136/\233\135\141\229\164\141")
    end
    Seen[Entry.id] = true
    if Entry.r ~= math.floor((CellIndex - 1) / Board.cols) + 1 or Entry.c ~= (CellIndex - 1) % Board.cols + 1 or Entry.special ~= Definition.randomSpecial then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\229\157\144\230\160\135/\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180")
    end
    if not ("number" == type(Entry.color) and 0 == Entry.color % 1 and Entry.color >= 1 and Entry.color <= 6) or not ((Board.level.colorWeights or {
      1,
      1,
      1,
      1,
      1,
      1
    })[Entry.color] > 0) then
      return Match3Failure.Reject("\229\136\157\231\155\152\231\137\185\230\174\138\229\142\134\229\143\178\233\162\156\232\137\178\230\151\160\230\149\136")
    end
    if Entry.r > Board.digState.revealedBottomRow then
      local Entity = Board.cells[CellIndex].content
      if not Entity or Entity.id ~= Entry.id or Entity.type ~= "Animal" or Entity.special ~= Entry.special or Entity.color ~= Entry.color then
        return Match3Failure.Reject("\230\156\170\230\143\173\231\164\186\229\136\157\231\155\152\231\137\185\230\174\138\228\184\141\232\131\189\230\148\185\229\134\153/\231\167\187\229\138\168/\231\167\187\233\153\164")
      end
    end
  end
end

return Match3Failure.Expose(Match3InitialSpecialResolver)
