local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ShuffleResolver = {}

local function Candidates(Board, Catalog)
  local Cells, Entities = {}, {}
  for _, Cell in ipairs(Board.cells) do
    if Match3BoardModel.Query(Board, Cell, "movable", Catalog) and Match3BoardModel.Query(Board, Cell, "shuffleable", Catalog) then
      Cells[#Cells + 1] = Cell
      Entities[#Entities + 1] = Cell.content
    end
  end
  return Cells, Entities
end

function Match3ShuffleResolver.Shuffle(Board, Catalog)
  local Cells, Entities = Candidates(Board, Catalog)
  if #Entities < 2 then
    return Match3Failure.Reject("\229\143\175\230\180\151\231\137\140\229\138\168\231\137\169\228\184\141\232\182\179")
  end
  Match3Random.Shuffle(Board.rng, Entities)
  for Index, Cell in ipairs(Cells) do
    Cell.content = Entities[Index]
  end
  return #Entities
end

function Match3ShuffleResolver.Order(Board, Catalog)
  local _, Entities = Candidates(Board, Catalog)
  local Order = {}
  for Index, Entity in ipairs(Entities) do
    Order[Index] = Entity.id
  end
  return Order
end

function Match3ShuffleResolver.ApplyOrder(Board, Catalog, Order)
  local Cells, Entities = Candidates(Board, Catalog)
  if #Entities < 2 then
    return Match3Failure.Reject("\229\143\175\230\180\151\231\137\140\229\138\168\231\137\169\228\184\141\232\182\179")
  end
  if type(Order) ~= "table" or #Order ~= #Entities then
    return Match3Failure.Reject("\230\180\151\231\137\140\232\186\171\228\187\189\230\142\146\229\136\151\233\149\191\229\186\166\228\184\141\231\172\166")
  end
  for Key in pairs(Order) do
    if type(Key) ~= "number" or 0 ~= Key % 1 or Key < 1 or Key > #Entities then
      return Match3Failure.Reject("\230\180\151\231\137\140\232\186\171\228\187\189\230\142\146\229\136\151\229\191\133\233\161\187\228\184\186\229\174\140\230\149\180\230\149\176\231\187\132")
    end
  end
  local ById, Used, Placed = {}, {}, {}
  for _, Entity in ipairs(Entities) do
    ById[Entity.id] = Entity
  end
  for Index = 1, #Entities do
    local Id = Order[Index]
    if not ById[Id] or Used[Id] then
      return Match3Failure.Reject("\230\180\151\231\137\140\232\186\171\228\187\189\230\142\146\229\136\151\229\173\152\229\156\168\231\188\186\229\164\177\227\128\129\233\135\141\229\164\141\230\136\150\228\184\141\229\144\136\230\160\188\229\174\158\228\189\147")
    end
    Used[Id], Placed[Index] = true, ById[Id]
  end
  for Index, Cell in ipairs(Cells) do
    Cell.content = Placed[Index]
  end
  return #Entities
end

function Match3ShuffleResolver.Search(Board, Catalog, HasLegalMove, NodeBudget)
  NodeBudget = nil == NodeBudget and 20000 or NodeBudget
  if not (type(NodeBudget) == "number" and 0 == NodeBudget % 1 and NodeBudget >= 1) or not (NodeBudget <= 100000) then
    return Match3Failure.Reject("\229\144\136\230\179\149\230\180\151\231\137\140\230\144\156\231\180\162\233\162\132\231\174\151\229\191\133\233\161\187\228\184\1861\232\135\179100000\230\149\180\230\149\176")
  end
  if type(HasLegalMove) ~= "function" then
    return Match3Failure.Reject("\229\144\136\230\179\149\230\180\151\231\137\140\230\144\156\231\180\162\233\156\128\232\166\129\228\186\164\230\141\162\229\136\164\229\174\154\229\135\189\230\149\176")
  end
  local Working = Match3Util.Copy(Board)
  local Cells, Entities = Candidates(Working, Catalog)
  local Used = {}
  local Stats = {
    cells = #Cells,
    nodes = 0,
    arrangements = 0,
    budgetExhausted = false,
    exhaustive = false
  }
  if #Cells < 2 then
    Stats.status = "insufficient_entities"
    return Stats
  end
  for _, Cell in ipairs(Cells) do
    Cell.content = nil
  end
  if #Match3MatchResolver.Find(Working, Catalog) > 0 then
    Stats.status = "fixed_match"
    return Stats
  end
  
  local function Place(Position)
    if Position > #Cells then
      Stats.arrangements = Stats.arrangements + 1
      return HasLegalMove(Working, Catalog)
    end
    local Cell = Cells[Position]
    for Index, Entity in ipairs(Entities) do
      if not Used[Index] then
        if Stats.nodes >= NodeBudget then
          Stats.budgetExhausted = true
          return false
        end
        Stats.nodes = Stats.nodes + 1
        Used[Index], Cell.content = true, Entity
        if 0 == #Match3MatchResolver.Find(Working, Catalog) and Place(Position + 1) then
          return true
        end
        Used[Index], Cell.content = nil, nil
        if Stats.budgetExhausted then
          return false
        end
      end
    end
    return false
  end
  
  if not Place(1) then
    Stats.status = Stats.budgetExhausted and "search_budget_exhausted" or "no_playable_permutation"
    Stats.exhaustive = not Stats.budgetExhausted
    return Stats
  end
  Stats.status, Stats.candidateOrder = "playable_permutation_found", {}
  for Index, Cell in ipairs(Cells) do
    Stats.candidateOrder[Index] = Cell.content.id
  end
  return Stats
end

return Match3Failure.Expose(Match3ShuffleResolver)
