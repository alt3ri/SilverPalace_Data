local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3MatchResolver = require(Match3ModulePath .. "Core/Match3MatchResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Session = {}

function Match3Session.New(Level, Catalog)
  Match3LevelValidator.Check(Level, Catalog)
  local Board = Match3BoardModel.New(Level)
  Board = require(Match3ModulePath .. "Core/Match3InitialSpecialResolver").Apply(Board, Catalog)
  Board = require(Match3ModulePath .. "Core/Match3InitializationResolver").Apply(Board, Catalog)
  Board = require(Match3ModulePath .. "Core/Match3InitialHostResolver").Apply(Board, Catalog)
  local Missing = {}
  for Index, Cell in ipairs(Board.cells) do
    if Match3BoardModel.CanReceiveContent(Board, Cell, Catalog) and not (Level.cells or {})[Index] or {}.initialEmpty and not require(Match3ModulePath .. "Core/Match3RouteQueueResolver").BlocksGeneration(Board, Cell) then
      Missing[#Missing + 1] = Index
    end
  end
  if Level.refill ~= false then
    local bReady = false
    for Attempt = 1, 100 do
      for _, CellIndex in ipairs(Missing) do
        local Weights = Level.colorWeights or {
          1,
          1,
          1,
          1,
          1,
          1
        }
        local Total = 0
        for _, Weight in ipairs(Weights) do
          Total = Total + Weight
        end
        local Choices = {}
        for Color = 1, 6 do
          if Weights[Color] > 0 then
            Choices[#Choices + 1] = Color
          end
        end
        local Pick = Match3Random.Index(Board.rng, Total)
        local Color = 1
        while Pick > Weights[Color] do
          Pick = Pick - Weights[Color]
          Color = Color + 1
        end
        table.insert(Choices, 1, Color)
        local Cell = Board.cells[CellIndex]
        for _, Candidate in ipairs(Choices) do
          local Spec = (Level.cells or {})[CellIndex] or {}
          Cell.content = Match3BoardModel.Entity(Board, {
            type = "Animal",
            color = Candidate,
            special = Spec.randomSpecial
          })
          local bInvalid = false
          for _, Group in ipairs(Match3MatchResolver.Find(Board, Catalog)) do
            for _, MatchedCellIndex in ipairs(Group.cells) do
              if MatchedCellIndex == CellIndex then
                bInvalid = true
              end
            end
          end
          if not bInvalid then
            break
          end
        end
      end
      if (Level.allowInitialMatches or 0 == #Match3MatchResolver.Find(Board, Catalog)) and (Level.allowDeadlock or #Match3CommandExecutor.LegalMoves(Board, Catalog) > 0) then
        bReady = true
        break
      end
      for _, Index in ipairs(Missing) do
        Board.cells[Index].content = nil
      end
    end
    if not bReady then
      return Match3Failure.Reject("\228\191\157\231\149\153\229\155\186\229\174\154\230\163\139\229\173\144\229\144\142\230\151\160\230\179\149\231\148\159\230\136\144\230\151\160\230\132\143\229\164\150\229\140\185\233\133\141\228\184\148\229\143\175\230\147\141\228\189\156\231\154\132\231\155\152\233\157\162")
    end
  end
  Match3CommandExecutor.InitializeStable(Board, Catalog)
  local bValid, Reason = Match3BoardModel.Check(Board, Catalog)
  if not bValid then
    return Match3Failure.Reject(Reason)
  end
  local Session = {
    board = Board,
    paused = false,
    cancelled = false
  }
  
  function Session:Snapshot()
    return Match3Util.Copy(self.board)
  end
  
  function Session:Command(Command)
    if self.cancelled or self.paused then
      local RejectedCommandResult = {
        ok = false,
        reason = "\228\188\154\232\175\157\229\143\150\230\182\136\230\136\150\230\154\130\229\129\156",
        events = {}
      }
      return RejectedCommandResult
    end
    local NextBoard, Result = Match3CommandExecutor.Execute(self.board, Command, Catalog)
    if Result.ok then
      self.board = NextBoard
    end
    return Result
  end
  
  function Session:Pause(bPaused)
    self.paused = true == bPaused
  end
  
  function Session:Cancel()
    self.cancelled = true
  end
  
  return Match3Failure.Expose(Session)
end

return Match3Failure.Expose(Match3Session)
