local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ResolveTraceTests = {}

function Match3ResolveTraceTests.Run(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 2
  }
  local WithTrace, Recorded = Match3CommandExecutor.Execute(Board, Command, Catalog, true)
  local WithoutTrace, Unrecorded = Match3CommandExecutor.Execute(Board, Command, Catalog, false)
  if not (Recorded.ok and Unrecorded.ok and Recorded.trace) or not not Unrecorded.trace then
    return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(WithTrace) ~= Match3Util.Encode(WithoutTrace) then
    return Match3Failure.Reject("\232\174\176\229\189\149\228\184\141\229\190\151\230\148\185\229\143\152\232\167\132\229\136\153/\233\154\143\230\156\186/\228\186\139\228\187\182")
  end
  if WithTrace.trace or not not WithTrace.Records then
    return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local bFoundDamage = false
  for _, Record in ipairs(Recorded.trace.Records) do
    for _, Change in ipairs(Record.Changes or {}) do
      if Change.Before and Change.After and "Snow" == Change.Before.Entity.type then
        if 2 ~= Change.Before.Entity.hp or 1 ~= Change.After.Entity.hp then
          return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        bFoundDamage = true
      end
    end
  end
  if not bFoundDamage then
    return Match3Failure.Reject("\229\135\143\229\177\130\229\137\141\229\144\142\230\149\176\230\141\174\229\191\133\233\161\187\229\173\152\229\156\168")
  end
  local Same, Failed = Match3CommandExecutor.Execute(Board, {
    kind = "swap",
    r = 1,
    c = 1,
    tr = 3,
    tc = 1
  }, Catalog)
  if Same ~= Board or Failed.ok or Failed.trace ~= nil then
    return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Session = Match3Session.New({
    schemaVersion = 2,
    rows = 6,
    cols = 6,
    moves = 20,
    seed = 7,
    goals = {
      {kind = "Score", count = 9999999}
    }
  }, Catalog)
  local Moves = Match3CommandExecutor.LegalMoves(Session.board, Catalog)
  local Result = Session:Command(Moves[1])
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "swap" ~= Result.trace.Records[1].Kind then
    return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Spawned, Removed = {}, {}
  for _, Record in ipairs(Result.trace.Records) do
    for _, Change in ipairs(Record.Changes or {}) do
      if not Change.Before then
        Spawned[Change.Id] = true
        if not Change.After.Entity.color then
          return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
      if not Change.After then
        Removed[Change.Id] = true
        if not Change.Before.Entity.type then
          return Match3Failure.Reject("Tests/Match3ResolveTraceTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  if not next(Spawned) or not next(Removed) then
    return Match3Failure.Reject("\232\161\165\230\163\139\229\146\140\233\128\128\229\135\186\231\148\159\229\145\189\229\145\168\230\156\159\228\184\141\229\190\151\233\129\151\230\188\143")
  end
end

return Match3Failure.Expose(Match3ResolveTraceTests)
