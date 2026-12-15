local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InitialHostResolver = {}
local AssignmentBudget = 8192

local function InitialSlots(Level, Catalog)
  local CellIndices = {}
  local Layout = {
    level = Level,
    rows = Level.rows,
    cols = Level.cols
  }
  for CellIndex = 1, Level.rows * Level.cols do
    local Definition = (Level.cells or {})[CellIndex] or {}
    local bSpecialAlreadySeeded = Definition.randomSpecial and Level.digMode and Level.digMode.randomSpecialPolicy == "SeedInitialSpecialsV1"
    if Definition.randomAnimal == true and Definition.cover and not Definition.content and not Definition.hole and not bSpecialAlreadySeeded then
      local Cell = {
        r = math.floor((CellIndex - 1) / Level.cols) + 1,
        c = (CellIndex - 1) % Level.cols + 1,
        cover = Definition.cover
      }
      if not Match3BoardModel.CanReceiveContent(Layout, Cell, Catalog) then
        CellIndices[#CellIndices + 1] = CellIndex
      end
    end
  end
  return CellIndices
end

function Match3InitialHostResolver.Validate(Level, Catalog)
  for _, CellIndex in ipairs(InitialSlots(Level, Catalog)) do
    local Definition = Level.cells[CellIndex]
    local Path = "cells[" .. CellIndex .. "].randomAnimal"
    if Level.refill == false then
      return Match3Failure.Reject(Path .. "\239\188\154\229\176\129\233\151\173\232\166\134\231\155\150\233\154\143\230\156\186\229\174\191\228\184\187\233\156\128\232\166\129\230\173\163\229\184\184\232\161\165\230\163\139")
    end
    local HostProperty = Catalog.Get("Entities", Definition.cover.type).hostProperty or "matchable"
    if not Catalog.Get("Entities", "Animal")[HostProperty] then
      return Match3Failure.Reject(Path .. "\239\188\154\232\166\134\231\155\150\231\137\169\228\184\141\230\142\165\229\143\151Animal\229\174\191\228\184\187")
    end
    for _, Route in ipairs(Level.routes or {}) do
      local Start = (Route.nodes or {})[1]
      if Route.producer and Route.producer.initialCount > 0 and Start and (Start.r - 1) * Level.cols + Start.c == CellIndex then
        return Match3Failure.Reject(Path .. "\239\188\154\228\184\141\232\131\189\228\184\142\232\183\175\231\186\191\231\148\159\228\186\167\229\143\163\231\154\132\229\136\157\229\167\139\230\188\148\229\145\152\228\186\137\231\148\168\229\134\133\229\174\185\230\167\189")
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

local function ColorDecision(Candidate, Layout, Catalog, CellIndex)
  local Cell = Candidate.cells[CellIndex]
  local Special = Candidate.level.cells[CellIndex].randomSpecial
  local Weights = Candidate.level.colorWeights or {
    1,
    1,
    1,
    1,
    1,
    1
  }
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
  local Decision = {
    colors = {},
    nextChoice = 1
  }
  if TotalWeight > 0 then
    local Pick = Match3Random.Index(Candidate.rng, TotalWeight)
    for ChoiceIndex, Choice in ipairs(Choices) do
      if Pick <= Choice.cumulativeWeight then
        for Offset = 0, #Choices - 1 do
          Decision.colors[#Decision.colors + 1] = Choices[(ChoiceIndex + Offset - 1) % #Choices + 1].color
        end
        break
      end
    end
  end
  Decision.rngAfter = Candidate.rng.state
  return Decision
end

local function AssignColors(Candidate, Layout, Catalog, CellIndices)
  local Decisions, Position, Assignments, FirstConflict = {}, 1, 0
  while Position > 0 and Position <= #CellIndices do
    local CellIndex = CellIndices[Position]
    local Cell = Candidate.cells[CellIndex]
    local Decision = Decisions[Position]
    if not Decision then
      Decision = ColorDecision(Candidate, Layout, Catalog, CellIndex)
      Decisions[Position] = Decision
      if 0 == #Decision.colors and not FirstConflict then
        FirstConflict = CellIndex
      end
    end
    local Color = Decision.colors[Decision.nextChoice]
    if Color then
      if Assignments >= AssignmentBudget then
        return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\230\144\156\231\180\162\232\182\133\232\191\1358192\230\172\161\232\181\139\232\137\178\239\188\140\230\156\170\232\175\129\230\152\142\230\151\160\232\167\163\239\188\154cells[" .. CellIndex .. "]")
      end
      Assignments = Assignments + 1
      Decision.nextChoice = Decision.nextChoice + 1
      Candidate.rng.state = Decision.rngAfter
      Cell.content = {
        type = "Animal",
        color = Color,
        special = Candidate.level.cells[CellIndex].randomSpecial
      }
      Position = Position + 1
    else
      Cell.content, Decisions[Position] = nil, nil
      Position = Position - 1
    end
  end
  if 0 == Position then
    return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\230\151\160\229\144\136\230\179\149\233\162\156\232\137\178\239\188\154cells[" .. FirstConflict .. "]")
  end
end

function Match3InitialHostResolver.Apply(Board, Catalog)
  local CellIndices = InitialSlots(Board.level, Catalog)
  if 0 == #CellIndices then
    return Board
  end
  Match3InitialHostResolver.Validate(Board.level, Catalog)
  if Board.initialHostResults then
    return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\228\184\141\232\131\189\233\135\141\229\164\141\231\148\159\230\136\144")
  end
  local Candidate = Match3Util.Copy(Board)
  Candidate.initialHostResults = {}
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
  for _, CellIndex in ipairs(CellIndices) do
    local Cell = Candidate.cells[CellIndex]
    if not (not Cell.content and Cell.cover) or not not Cell.hole then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\230\143\144\228\186\164\229\134\178\231\170\129\239\188\154cells[" .. CellIndex .. "]")
    end
  end
  AssignColors(Candidate, Layout, Catalog, CellIndices)
  for _, CellIndex in ipairs(CellIndices) do
    local Cell = Candidate.cells[CellIndex]
    Cell.content = Match3BoardModel.Entity(Candidate, Cell.content)
    Candidate.initialHostResults[#Candidate.initialHostResults + 1] = {
      id = Cell.content.id,
      coverId = Cell.cover.id,
      r = Cell.r,
      c = Cell.c,
      color = Cell.content.color,
      special = Cell.content.special
    }
  end
  Match3InitialHostResolver.Check(Candidate, Catalog)
  return Candidate
end

function Match3InitialHostResolver.Check(Board, Catalog)
  local Expected = InitialSlots(Board.level, Catalog)
  local History = Board.initialHostResults
  if 0 == #Expected then
    if nil ~= History then
      return Match3Failure.Reject("\230\151\160\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\231\154\132\229\133\179\229\141\161\228\184\141\232\131\189\233\153\132\229\138\160\229\174\191\228\184\187\229\142\134\229\143\178")
    end
    return
  end
  if type(History) ~= "table" or #History ~= #Expected then
    return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\230\149\176\233\135\143\228\184\141\228\184\128\232\135\180")
  end
  local Count, Seen = 0, {}
  for Key in pairs(History) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= #Expected) then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132")
    end
    Count = Count + 1
  end
  if Count ~= #Expected then
    return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\228\184\141\232\131\189\230\156\137\229\173\148\230\180\158")
  end
  for EntryIndex, CellIndex in ipairs(Expected) do
    local Entry = History[EntryIndex]
    if type(Entry) ~= "table" then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\233\161\185\231\188\186\229\164\177")
    end
    for Key in pairs(Entry) do
      if "id" ~= Key and "coverId" ~= Key and "r" ~= Key and "c" ~= Key and "color" ~= Key and "special" ~= Key then
        return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\230\156\170\231\159\165\229\173\151\230\174\181")
      end
    end
    for _, Identity in ipairs({
      Entry.id,
      Entry.coverId
    }) do
      if not (type(Identity) == "number" and 0 == Identity % 1 and Identity > 0 and Identity < Board.nextId) or not not Seen[Identity] then
        return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\232\186\171\228\187\189\230\151\160\230\149\136/\233\135\141\229\164\141")
      end
      Seen[Identity] = true
    end
    if "number" ~= type(Entry.id) or "number" ~= type(Entry.coverId) then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\232\186\171\228\187\189\231\188\186\229\164\177")
    end
    if Entry.r ~= math.floor((CellIndex - 1) / Board.cols) + 1 or Entry.c ~= (CellIndex - 1) % Board.cols + 1 or Entry.special ~= Board.level.cells[CellIndex].randomSpecial then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\229\157\144\230\160\135/\231\137\185\230\174\138\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180")
    end
    if not ("number" == type(Entry.color) and 0 == Entry.color % 1 and Entry.color >= 1 and Entry.color <= 6) or not ((Board.level.colorWeights or {
      1,
      1,
      1,
      1,
      1,
      1
    })[Entry.color] > 0) then
      return Match3Failure.Reject("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\233\162\156\232\137\178\230\151\160\230\149\136")
    end
    if Board.digState and Entry.r > Board.digState.revealedBottomRow then
      local Cell = Board.cells[CellIndex]
      if not (Cell.content and Cell.content.id == Entry.id and Cell.content.type == "Animal" and Cell.content.color == Entry.color and Cell.content.special == Entry.special and Cell.cover) or Cell.cover.id ~= Entry.coverId or Cell.cover.type ~= Board.level.cells[CellIndex].cover.type then
        return Match3Failure.Reject("\230\156\170\230\143\173\231\164\186\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187/\232\166\134\231\155\150\231\137\169\228\184\141\232\131\189\230\148\185\229\134\153\227\128\129\231\167\187\229\138\168\230\136\150\231\167\187\233\153\164")
      end
    end
  end
end

return Match3Failure.Expose(Match3InitialHostResolver)
