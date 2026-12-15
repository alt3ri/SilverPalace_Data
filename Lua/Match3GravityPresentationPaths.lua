local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GravityPresentationPaths = {}

local function CopyRecord(Record)
  local Result = {}
  for Key, Value in pairs(Record) do
    Result[Key] = Value
  end
  Result.Changes = {}
  return Result
end

local function CopyChange(Change)
  local Result = {}
  for Key, Value in pairs(Change) do
    Result[Key] = Value
  end
  return Result
end

local function CanJoin(Previous, Change)
  local Before, After = Change.Before, Change.After
  local Last = Previous and Previous.After
  return Last and Before and After and Last.Row == Before.Row and Last.Column == Before.Column and Last.Slot == Before.Slot and Before.Slot == After.Slot and After.Column == Before.Column and After.Row == Before.Row + 1
end

function Match3GravityPresentationPaths.BuildRecords(Records)
  local Result, Pending = {}, {}
  for _, Record in ipairs(Records or {}) do
    local bGravity = Record.Kind == "move" or Record.Kind == "spawn"
    local bPortal = Record.Kind == "move" and Record.Details.bPortal
    if not bGravity or bPortal then
      Pending = {}
    end
    if bGravity then
      local Output = CopyRecord(Record)
      for _, Change in ipairs(Record.Changes or {}) do
        local Previous = Pending[Change.Id]
        if Record.Kind == "move" and not bPortal and CanJoin(Previous, Change) then
          Previous.MotionPath[#Previous.MotionPath + 1] = Change.After
          Previous.After = Change.After
        else
          local Motion = CopyChange(Change)
          Motion.MotionPath = Change.Before and {
            Change.Before,
            Change.After
          } or {
            Change.After
          }
          Output.Changes[#Output.Changes + 1] = Motion
          if not bPortal and Change.After then
            Pending[Change.Id] = Motion
          end
        end
      end
      Result[#Result + 1] = Output
    else
      Result[#Result + 1] = Record
    end
  end
  return Result
end

return Match3Failure.Expose(Match3GravityPresentationPaths)
