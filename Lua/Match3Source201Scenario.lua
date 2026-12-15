local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Source201Scenario = {}

function Match3Source201Scenario.New(Level, Catalog)
  if Level.id ~= "Source201" then
    return Match3Failure.Reject("\229\143\170\230\142\165\229\143\151\229\174\158\233\153\133\230\157\165\230\186\144201")
  end
  local DiagnosticLevel = Match3Util.Copy(Level)
  DiagnosticLevel.items.RocketV = 200
  return Match3Session.New(DiagnosticLevel, Catalog)
end

function Match3Source201Scenario.NextCommand(Session, Catalog)
  if Session.board.status ~= "playing" then
    return Match3Failure.Reject("\229\183\178\231\187\147\230\157\159\231\154\132\229\133\179\229\141\161\228\184\141\232\131\189\231\187\167\231\187\173\231\148\159\230\136\144\229\145\189\228\187\164")
  end
  if #Session.board.commands < 3 then
    local ValidatedReturnValue = Match3CommandExecutor.LegalMoves(Session.board, Catalog)[1]
    if not ValidatedReturnValue then
      return Match3Failure.Reject("\230\157\165\230\186\144201\229\137\141\228\184\137\230\173\165\229\191\133\233\161\187\229\173\152\229\156\168\229\144\136\230\179\149\230\153\174\233\128\154\228\186\164\230\141\162")
    end
    return ValidatedReturnValue
  end
  for _, EntityType in ipairs({"MusicBox", "Pod"}) do
    for _, Cell in ipairs(Session.board.cells) do
      if Cell.content and Cell.content.type == EntityType then
        local Command = {
          kind = "item",
          item = "RocketV",
          r = Cell.r,
          c = Cell.c
        }
        return Command
      end
    end
  end
  return Match3Failure.Reject("\230\157\165\230\186\144201\231\155\174\230\160\135\230\156\170\229\174\140\230\136\144\229\141\180\229\183\178\230\151\160\232\183\175\231\186\191\230\136\150\232\177\134\232\141\154\239\188\140\233\156\128\230\163\128\230\159\165\229\133\177\228\186\171\230\128\187\233\135\143\239\188\143\230\148\182\233\155\134\230\181\129\231\168\139")
end

return Match3Failure.Expose(Match3Source201Scenario)
