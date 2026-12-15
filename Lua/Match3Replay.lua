local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = {}

function Match3Replay.Export(Board)
  local ReplayRecord = {
    version = 1,
    level = Match3Util.Copy(Board.level),
    commands = Match3Util.Copy(Board.commands)
  }
  return ReplayRecord
end

function Match3Replay.Play(Record, Catalog)
  if type(Record) ~= "table" or getmetatable(Record) ~= nil then
    return Match3Failure.Reject("\229\155\158\230\148\190\229\191\133\233\161\187\228\184\186\228\184\141\229\184\166\229\133\131\232\161\168\231\154\132\230\149\176\230\141\174\232\161\168")
  end
  if 1 ~= Record.version then
    return Match3Failure.Reject("\229\155\158\230\148\190\232\167\132\229\136\153\231\137\136\230\156\172\228\184\141\230\148\175\230\140\129")
  end
  local Commands = Record.commands
  if type(Commands) ~= "table" or getmetatable(Commands) ~= nil then
    return Match3Failure.Reject("\229\155\158\230\148\190\229\145\189\228\187\164\229\191\133\233\161\187\228\184\186\228\184\141\229\184\166\229\133\131\232\161\168\231\154\132\232\191\158\231\187\173\230\149\176\231\187\132")
  end
  local Count = #Commands
  for Key, Command in pairs(Commands) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= Count) then
      return Match3Failure.Reject("\229\155\158\230\148\190\229\145\189\228\187\164\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132\239\188\140\233\157\158\230\179\149\231\180\162\229\188\149\239\188\154" .. tostring(Key))
    end
    if type(Command) ~= "table" or getmetatable(Command) ~= nil then
      return Match3Failure.Reject("\229\155\158\230\148\190\231\172\172" .. Key .. "\230\157\161\229\191\133\233\161\187\228\184\186\228\184\141\229\184\166\229\133\131\232\161\168\231\154\132\229\145\189\228\187\164\232\161\168")
    end
  end
  for Index = 1, Count do
    if nil == Commands[Index] then
      return Match3Failure.Reject("\229\155\158\230\148\190\229\145\189\228\187\164\230\149\176\231\187\132\231\188\186\229\164\177\231\180\162\229\188\149\239\188\154" .. Index)
    end
  end
  local Session = Match3Session.New(Record.level, Catalog)
  for Index, Command in ipairs(Record.commands) do
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject("\229\155\158\230\148\190\231\172\172" .. Index .. "\230\157\161\229\164\177\232\180\165\239\188\154" .. tostring(Result.reason))
    end
  end
  return Session
end

return Match3Failure.Expose(Match3Replay)
