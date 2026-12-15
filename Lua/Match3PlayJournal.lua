local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Json = require("Util/Json/dkjson")
local Match3PlayJournal = {}

function Match3PlayJournal.Build(Board, Configuration, Rejected)
  local Record = {
    schemaVersion = 1,
    kind = "match3_play_path",
    acceptanceEligible = false,
    replay = Match3Replay.Export(Board),
    configurationDigest = Configuration and Configuration.VersionDigest,
    rulesVersion = Board.rulesVersion,
    result = {
      status = Board.status,
      score = Board.score,
      moves = Board.moves,
      revision = Board.revision
    },
    rejected = Match3Util.Copy(Rejected),
    experimental = Board.level.source and Board.level.source.kind == "experimental_experience" or false
  }
  return Record
end

function Match3PlayJournal.Path(Value)
  if type(Value) ~= "string" or #Value > 200 then
    return nil, "\232\175\183\232\190\147\229\133\165Saved/Match3GameTest/Paths\228\184\139\231\154\132JSON\230\150\135\228\187\182\229\144\141\230\136\150\231\155\184\229\175\185\232\183\175\229\190\132"
  end
  local Name = Value:match("^%s*(.-)%s*$")
  Name = Name:gsub("\\", "/")
  Name = Name:gsub("^Match3GameTest/Paths/", "")
  if not Name:match("^[%w_%-]+%.json$") then
    return nil, "\228\187\133\229\133\129\232\174\184Paths\231\155\174\229\189\149\229\134\133\231\154\132JSON\230\150\135\228\187\182\229\144\141\239\188\140\228\184\141\230\142\165\229\143\151\231\187\157\229\175\185\232\183\175\229\190\132\230\136\150\228\184\138\231\186\167\231\155\174\229\189\149"
  end
  return "Match3GameTest/Paths/" .. Name
end

function Match3PlayJournal.Save(Board, Configuration, Rejected, Boundary)
  Boundary = Boundary or {}
  local bSaved, PathOrReason = Match3Failure.Try(function()
    local Id = Boundary.newId and Boundary.newId() or UE.UKismetGuidLibrary.Conv_GuidToString(UE.UKismetGuidLibrary.NewGuid())
    if not (type(Id) == "string" and Id:match("^[%w%-]+$")) or #Id > 64 then
      return Match3Failure.Reject("\232\183\175\229\190\132\230\150\135\228\187\182\230\160\135\232\175\134\230\151\160\230\149\136")
    end
    local LevelId = Board.level.id
    if type(LevelId) ~= "string" or not LevelId:match("^[%w_%-]+$") then
      return Match3Failure.Reject("\229\133\179\229\141\161\230\150\135\228\187\182\230\160\135\232\175\134\230\151\160\230\149\136")
    end
    local Path = Match3PlayJournal.Path(LevelId .. "_" .. Id .. ".json")
    local Text = Json.encode(Match3PlayJournal.Build(Board, Configuration, Rejected), {indent = true})
    local bWritten
    if Boundary.write then
      bWritten = Boundary.write(Path, Text)
    else
      bWritten = _SP.LoadManager:SaveStringToFile(Path, Text, _SP.PathUtil.DirectoryType.Saved)
    end
    if true ~= bWritten then
      return Match3Failure.Reject("\232\183\175\229\190\132JSON\229\134\153\231\155\152\229\164\177\232\180\165\239\188\154" .. Path)
    end
    return Path
  end)
  local Result = {
    ok = bSaved,
    path = bSaved and PathOrReason or nil,
    reason = not bSaved and tostring(PathOrReason) or nil
  }
  return Result
end

function Match3PlayJournal.Decode(Text)
  if type(Text) ~= "string" or 0 == #Text or #Text > 4194304 then
    return Match3Failure.Reject("\232\183\175\229\190\132JSON\228\184\186\231\169\186\230\136\150\232\182\133\232\191\1354MB")
  end
  local Depth, InString, Escaped = 0, false, false
  for Index = 1, #Text do
    local Char = Text:sub(Index, Index)
    if InString then
      if Escaped then
        Escaped = false
      elseif "\\" == Char then
        Escaped = true
      elseif "\"" == Char then
        InString = false
      end
    elseif "\"" == Char then
      InString = true
    elseif "{" == Char or "[" == Char then
      Depth = Depth + 1
      if Depth > 64 then
        return Match3Failure.Reject("\232\183\175\229\190\132JSON\229\181\140\229\165\151\232\182\133\232\191\13564\229\177\130")
      end
    elseif "}" == Char or "]" == Char then
      Depth = Depth - 1
    end
  end
  local Record, Position, Reason = Json.decode(Text, 1, Json.null, nil, nil)
  if Reason or Record == Json.null or type(Record) ~= "table" or Text:sub(Position):match("%S") then
    return Match3Failure.Reject("\232\183\175\229\190\132JSON\230\160\188\229\188\143\233\148\153\232\175\175\239\188\154" .. tostring(Reason or "\229\176\190\233\154\143\230\149\176\230\141\174"))
  end
  return Record
end

function Match3PlayJournal.Prepare(Record, Catalog, LoadLevel)
  if type(Record) ~= "table" or getmetatable(Record) ~= nil then
    return Match3Failure.Reject("\232\183\175\229\190\132\229\191\133\233\161\187\230\152\175\231\186\175\230\149\176\230\141\174\229\175\185\232\177\161")
  end
  local Replay, Expected
  if Record.kind == "normal_campaign_replay" and 1 == Record.schemaVersion then
    if type(Record.levelId) ~= "string" or not Record.levelId:match("^Campaign%d%d%d$") then
      return Match3Failure.Reject("\230\173\163\229\188\143\232\183\175\229\190\132\229\133\179\229\141\161ID\230\151\160\230\149\136")
    end
    local Level = LoadLevel(Record.levelId)
    if not Level.source or Level.source.kind ~= "normal_campaign_candidate" or Level.source.hash ~= Record.sourceHash or Level.source.fileSha256 ~= Record.sourceFileSha256 or Level.moves ~= Record.initialMoves or nil ~= next(Level.items or {}) then
      return Match3Failure.Reject("\233\128\154\229\133\179\232\183\175\229\190\132\228\184\142\229\189\147\229\137\141\230\173\163\229\188\143\230\157\165\230\186\144/\229\136\157\229\167\139\230\157\161\228\187\182\228\184\141\228\184\128\232\135\180")
    end
    Level.seed = Record.seed
    Replay = {
      version = 1,
      level = Level,
      commands = Match3Util.Copy(Record.commands)
    }
    Expected = Record.result
  elseif Record.kind == "match3_play_path" and 1 == Record.schemaVersion then
    Replay, Expected = Match3Util.Copy(Record.replay), Record.result
  elseif Record.kind == "diagnostic_failure" and 1 == Record.schemaVersion and Record.replay then
    Replay = Match3Util.Copy(Record.replay)
  else
    return Match3Failure.Reject("\228\184\141\230\148\175\230\140\129\231\154\132\232\183\175\229\190\132JSON\231\177\187\229\158\139\239\188\155\230\148\175\230\140\129\228\189\147\233\170\140\232\183\175\229\190\132\227\128\129\230\173\163\229\184\184\233\128\154\229\133\179\229\183\165\228\187\182\229\146\140\233\161\181\233\157\162\230\149\133\233\154\156\229\183\165\228\187\182")
  end
  if type(Replay) ~= "table" or "table" ~= type(Replay.commands) or #Replay.commands > 10000 then
    return Match3Failure.Reject("\232\183\175\229\190\132\229\145\189\228\187\164\230\151\160\230\149\136\230\136\150\232\182\133\232\191\13510000\230\157\161")
  end
  if Record.kind ~= "diagnostic_failure" and (type(Expected) ~= "table" or "string" ~= type(Expected.status) or type(Expected.score) ~= "number" or type(Expected.moves) ~= "number" or "number" ~= type(Expected.revision)) then
    return Match3Failure.Reject("\232\183\175\229\190\132\231\188\186\229\176\145\229\174\140\230\149\180\231\187\136\230\128\129\230\145\152\232\166\129")
  end
  if Record.kind == "match3_play_path" and 1 ~= Record.rulesVersion then
    return Match3Failure.Reject("\232\183\175\229\190\132\232\167\132\229\136\153\231\137\136\230\156\172\228\184\141\230\148\175\230\140\129")
  end
  for _, Command in pairs(Replay.commands) do
    if Command == Json.null or type(Command) ~= "table" or nil == next(Command) then
      return Match3Failure.Reject("\232\183\175\229\190\132\229\145\189\228\187\164\228\184\141\232\131\189\228\184\186null\230\136\150\231\169\186\229\175\185\232\177\161")
    end
  end
  local Verified = Match3Replay.Play(Replay, Catalog)
  if Expected then
    for _, Field in ipairs({
      "status",
      "score",
      "moves",
      "revision"
    }) do
      if Expected[Field] ~= Verified.board[Field] then
        return Match3Failure.Reject("\232\183\175\229\190\132\231\187\136\230\128\129\229\164\141\233\170\140\228\184\141\228\184\128\232\135\180\239\188\154" .. Field)
      end
    end
  end
  if Record.kind == "normal_campaign_replay" and Verified.board.status ~= "won" then
    return Match3Failure.Reject("\228\191\157\229\173\152\231\154\132\233\128\154\229\133\179\230\160\135\231\173\190\230\156\170\229\156\168\230\150\176Session\229\174\158\233\153\133\232\142\183\232\131\156")
  end
  if Record.rejected and Record.rejected ~= Json.null then
    if "table" ~= type(Record.rejected) or "table" ~= type(Record.rejected.command) or "string" ~= type(Record.rejected.reason) then
      return Match3Failure.Reject("\230\139\146\231\187\157\229\145\189\228\187\164\232\174\176\229\189\149\230\151\160\230\149\136")
    end
    local Attempt = Verified:Command(Record.rejected.command)
    if Attempt.ok or tostring(Attempt.reason):match([[
^[^
]*]]) ~= tostring(Record.rejected.reason):match([[
^[^
]*]]) then
      return Match3Failure.Reject("\228\191\157\229\173\152\231\154\132\230\139\146\231\187\157\229\145\189\228\187\164\230\151\160\230\179\149\231\139\172\231\171\139\229\164\141\231\142\176")
    end
  end
  local Prepared = {
    replay = Replay,
    verifiedBoard = Match3Util.Copy(Verified.board),
    rejected = Match3Util.Copy(Record.rejected),
    configurationDigest = Record.configurationDigest
  }
  return Prepared
end

return Match3Failure.Expose(Match3PlayJournal)
