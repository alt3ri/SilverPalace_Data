local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3PlayableLevelTests = {}

function Match3PlayableLevelTests.Run(Catalog)
  local Entries = Match3LevelRepository.List()
  local Seen = {}
  for _, Entry in ipairs(Entries) do
    if Seen[Entry.Id] then
      return Match3Failure.Reject("\233\135\141\229\164\141\229\143\175\232\167\134\229\140\150\229\133\179\229\141\161ID\239\188\154" .. Entry.Id)
    end
    Seen[Entry.Id] = true
    if Entry.Module and Match3Session.New(Match3LevelRepository.Load(Entry.Id), Catalog).board.status ~= "playing" then
      return Match3Failure.Reject("Tests/Match3PlayableLevelTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  Entries[1].Id = "Changed"
  if Match3LevelRepository.List()[1].Id ~= "Technical" then
    return Match3Failure.Reject("\233\128\137\230\139\169\229\153\168\228\184\141\232\131\189\228\191\174\230\148\185\229\133\177\228\186\171\229\174\154\228\185\137")
  end
  local Level = Match3LevelRepository.Load("GravityPortalDemo")
  Level.moves = 1
  if 20 ~= Match3LevelRepository.Load("GravityPortalDemo").moves then
    return Match3Failure.Reject("Tests/Match3PlayableLevelTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Session = Match3Session.New(Match3LevelRepository.Load("GravityPortalDemo"), Catalog)
  local Before = Session:Snapshot()
  local AnimalId = Before.cells[1].content.id
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 2,
    c = 1
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if Session.board.cells[18].content.id ~= AnimalId or Session.board.moves ~= Before.moves then
    return Match3Failure.Reject("Tests/Match3PlayableLevelTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), "playable-level", 1)
  local bPortal, bLongFall = false, false
  for _, Track in ipairs(Packet.tracks) do
    if Track.channel == "position" then
      bPortal = bPortal or Track.path[1].point[1] ~= Track.path[#Track.path].point[1]
      bLongFall = bLongFall or #Track.path >= 5
    end
  end
  if not bPortal or not bLongFall then
    return Match3Failure.Reject("\230\149\153\231\168\139\229\191\133\233\161\187\231\187\143\232\191\135\231\156\159\229\174\158\228\188\160\233\128\129\228\184\142\229\144\136\229\185\182\231\154\132\233\149\191\232\183\175\229\190\132")
  end
  local bUnknown, UnknownReason = Match3Failure.Try(Match3LevelRepository.Load, "../../OtherModule")
  if bUnknown or not tostring(UnknownReason):find("\230\156\170\230\179\168\229\134\140", 1, true) then
    return Match3Failure.Reject("Tests/Match3PlayableLevelTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bMissing, MissingReason = Match3Failure.Try(Match3LevelRepository.Load, "Source001", function()
    return nil
  end)
  if bMissing or not tostring(MissingReason):find("\229\133\179\229\141\161\232\181\132\230\186\144\231\188\186\229\164\177", 1, true) then
    return Match3Failure.Reject("Tests/Match3PlayableLevelTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3PlayableLevelTests)
