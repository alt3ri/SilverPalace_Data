local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3SeaFlagMechanismRule = {
  digInitializationPolicy = "GlobalBeforeFillV1"
}
local SeaTypes = {
  SeaPenguin = true,
  SeaSeal = true,
  SeaBear = true
}

function Match3SeaFlagMechanismRule.ValidateInitialization(Level, Definition, Catalog)
  for Field in pairs(Definition) do
    if not ({
      id = true,
      kind = true,
      selectionPolicy = true,
      groups = true
    })[Field] then
      return Match3Failure.Reject("SeaFlag\230\156\170\231\159\165\229\173\151\230\174\181\239\188\154" .. tostring(Field))
    end
  end
  if Definition.selectionPolicy ~= "SeededPackingV1" then
    return Match3Failure.Reject("SeaFlag.selectionPolicy\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169SeededPackingV1")
  end
  Match3EntitySpecValidator.CheckArray(Definition.groups, 1, 3, "SeaFlag.groups")
  local Types = {}
  for _, Group in ipairs(Definition.groups) do
    if type(Group) ~= "table" then
      return Match3Failure.Reject("SeaFlag\231\187\132\229\191\133\233\161\187\228\184\186\230\149\176\230\141\174\232\161\168")
    end
    for Field in pairs(Group) do
      if not ({
        entityType = true,
        count = true,
        states = true,
        cells = true
      })[Field] then
        return Match3Failure.Reject("SeaFlag\231\187\132\230\156\170\231\159\165\229\173\151\230\174\181\239\188\154" .. tostring(Field))
      end
    end
    if not SeaTypes[Group.entityType] or not not Types[Group.entityType] then
      return Match3Failure.Reject("SeaFlag\231\177\187\229\158\139\230\156\170\231\159\165/\233\135\141\229\164\141")
    end
    Types[Group.entityType] = true
    if not (type(Group.count) == "number" and 0 == Group.count % 1 and Group.count >= 1) or not (Group.count <= Level.rows * Level.cols) then
      return Match3Failure.Reject("SeaFlag.count\229\191\133\233\161\187\228\184\186\229\144\136\230\179\149\230\173\163\230\149\180\230\149\176\229\164\180\233\131\168\230\149\176\233\135\143")
    end
    Match3EntitySpecValidator.CheckArray(Group.states, 1, 2, "SeaFlag.states")
    local States = {}
    for _, State in ipairs(Group.states) do
      if type(State) ~= "number" or 0 ~= State % 1 or not not States[State] then
        return Match3Failure.Reject("SeaFlag\229\189\162\230\128\129\229\191\133\233\161\187\228\184\186\228\184\141\233\135\141\229\164\141\230\149\180\230\149\176")
      end
      States[State] = true
      Match3EntitySpecValidator.Check({
        type = Group.entityType,
        state = State
      }, "underlay", Catalog)
    end
    Match3EntitySpecValidator.CheckArray(Group.cells, 1, Level.rows * Level.cols, "SeaFlag.cells")
    local Seen = {}
    for _, Position in ipairs(Group.cells) do
      if type(Position) ~= "table" then
        return Match3Failure.Reject("SeaFlag\230\160\135\232\174\176\229\191\133\233\161\187\228\184\186\229\157\144\230\160\135")
      end
      for Field in pairs(Position) do
        if "r" ~= Field and "c" ~= Field then
          return Match3Failure.Reject("SeaFlag\230\160\135\232\174\176\230\156\170\231\159\165\229\173\151\230\174\181")
        end
      end
      local Row, Column = Position.r, Position.c
      if not (type(Row) == "number" and 0 == Row % 1 and Row >= 1 and Row <= Level.rows and type(Column) == "number" and 0 == Column % 1 and Column >= 1) or not (Column <= Level.cols) then
        return Match3Failure.Reject("SeaFlag\230\160\135\232\174\176\232\182\138\231\149\140")
      end
      local Index = (Row - 1) * Level.cols + Column
      if Seen[Index] or not not (Level.cells or {})[Index] or {}.hole then
        return Match3Failure.Reject("SeaFlag\230\160\135\232\174\176\233\135\141\229\164\141/\228\189\141\228\186\142\231\169\186\230\180\158")
      end
      Seen[Index] = true
    end
  end
end

local function BuildCandidates(Layout, Group, Catalog)
  local Mask, States, Candidates = {}, {}, {}
  for _, Position in ipairs(Group.cells) do
    Mask[(Position.r - 1) * Layout.cols + Position.c] = true
  end
  for _, State in ipairs(Group.states) do
    States[#States + 1] = State
  end
  table.sort(States)
  for RowIndex = 1, Layout.rows do
    for ColumnIndex = 1, Layout.cols do
      for _, State in ipairs(States) do
        local Entity = {
          type = Group.entityType,
          state = State
        }
        local Shape = Match3Footprint.Shape(Entity, Catalog)
        local Parts, bValid = {}, true
        for RowOffset = 0, Shape.rows - 1 do
          for ColumnOffset = 0, Shape.cols - 1 do
            local Row, Column = RowIndex + RowOffset, ColumnIndex + ColumnOffset
            local Index = (Row - 1) * Layout.cols + Column
            local Cell = (Layout.cells or {})[Index] or {}
            if not (not (Row > Layout.rows) and not (Column > Layout.cols) and Mask[Index]) or Cell.hole or Cell.underlay then
              bValid = false
            end
            Parts[#Parts + 1] = Index
          end
        end
        if bValid and Match3Footprint.CanFullyReveal(Layout, RowIndex, Shape) then
          Candidates[#Candidates + 1] = {
            Parts = Parts,
            Request = {
              r = RowIndex,
              c = ColumnIndex,
              entity = Entity
            }
          }
        end
      end
    end
  end
  return Candidates
end

function Match3SeaFlagMechanismRule.BuildInitialization(Layout, Definition, Catalog, RandomState)
  Match3SeaFlagMechanismRule.ValidateInitialization(Layout, Definition, Catalog)
  local Groups = {}
  for GroupIndex, Group in ipairs(Definition.groups) do
    local Candidates = BuildCandidates(Layout, Group, Catalog)
    if not (#Candidates >= Group.count) then
      return Match3Failure.Reject("SeaFlag\229\174\140\230\149\180\229\144\136\230\179\149\229\128\153\233\128\137\228\184\141\232\182\179\239\188\154" .. Group.entityType)
    end
    for Index = #Candidates, 2, -1 do
      local Other = Match3Random.Index(RandomState, Index)
      Candidates[Index], Candidates[Other] = Candidates[Other], Candidates[Index]
    end
    Groups[#Groups + 1] = {
      Index = GroupIndex,
      Count = Group.count,
      Candidates = Candidates
    }
  end
  table.sort(Groups, function(Left, Right)
    local LeftSlack, RightSlack = #Left.Candidates / Left.Count, #Right.Candidates / Right.Count
    if LeftSlack == RightSlack then
      return Left.Index < Right.Index
    end
    return LeftSlack < RightSlack
  end)
  local Occupied, Requests, Checks = {}, {}, 0
  
  local function Search(GroupIndex, Remaining, FirstCandidate)
    local Group = Groups[GroupIndex]
    if not Group then
      return true
    end
    if 0 == Remaining then
      local NextGroup = Groups[GroupIndex + 1]
      return not NextGroup or Search(GroupIndex + 1, NextGroup.Count, 1)
    end
    for Index = FirstCandidate, #Group.Candidates - Remaining + 1 do
      Checks = Checks + 1
      if not (Checks <= 100000) then
        return Match3Failure.Reject("SeaFlag\232\163\133\229\161\171\230\144\156\231\180\162\232\182\133\232\191\135100000\230\172\161\239\188\140\232\175\183\231\174\128\229\140\150\230\160\135\232\174\176\229\140\186\229\159\159\230\136\150\230\152\190\229\188\143\232\176\131\230\149\180\229\133\179\229\141\161")
      end
      local Candidate, bFree = Group.Candidates[Index], true
      for _, CellIndex in ipairs(Candidate.Parts) do
        if Occupied[CellIndex] then
          bFree = false
        end
      end
      if bFree then
        for _, CellIndex in ipairs(Candidate.Parts) do
          Occupied[CellIndex] = true
        end
        Requests[#Requests + 1] = Candidate.Request
        if Search(GroupIndex, Remaining - 1, Index + 1) then
          return true
        end
        Requests[#Requests] = nil
        for _, CellIndex in ipairs(Candidate.Parts) do
          Occupied[CellIndex] = nil
        end
      end
    end
    return false
  end
  
  if not Search(1, Groups[1].Count, 1) then
    return Match3Failure.Reject("SeaFlag\230\151\160\230\179\149\230\151\160\233\135\141\229\143\160\231\148\159\230\136\144\229\133\168\233\131\168\230\140\135\229\174\154\231\148\159\231\137\169\239\188\140\230\139\146\231\187\157\229\176\145\231\148\159\230\136\144")
  end
  return Requests
end

return Match3Failure.Expose(Match3SeaFlagMechanismRule)
