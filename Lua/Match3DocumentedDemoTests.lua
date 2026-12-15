local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3DocumentedDemoTests = {}

function Match3DocumentedDemoTests.Run(Catalog)
  for _, Name in ipairs({
    "ColumnClear",
    "BombExplosion"
  }) do
    local Level = require(Match3ModulePath .. "Data/Match3" .. Name .. "DemoLevel")
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command({
      kind = "item",
      item = "Hammer",
      r = 3,
      c = 3
    })
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Config = Match3ConfigLoader.Load()
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "documentation", 1)
    local bFound = false
    for _, Effect in ipairs(Packet.effects) do
      if Effect.effectId == Name then
        if "ColumnClear" == Name then
          if 1 ~= Effect.size[1] or 4 ~= Effect.size[2] then
            return Match3Failure.Reject("\233\147\182\229\184\129\230\136\170\230\150\173\229\136\151\230\137\171\231\186\191\239\188\140\228\184\141\232\131\189\230\146\173\230\148\190\229\174\140\230\149\1805\232\161\140")
          end
          if Effect.position[1] ~= 2.5 or 3 ~= Effect.position[2] then
            return Match3Failure.Reject("Tests/Match3DocumentedDemoTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          bFound = true
        elseif 3 == Effect.size[1] and 3 == Effect.size[2] then
          bFound = true
        end
      end
    end
    if not bFound then
      return Match3Failure.Reject(Name .. "\230\149\153\231\168\139\229\191\133\233\161\187\232\131\189\228\186\167\231\148\159\229\175\185\229\186\148\231\156\159\229\174\158\230\188\148\229\135\186")
    end
    if Session.board.items.Hammer ~= Before.items.Hammer - 1 or Session.board.moves ~= Before.moves then
      return Match3Failure.Reject("Tests/Match3DocumentedDemoTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Packet.duration > 0 and #Packet.tracks > 0) or not (#Packet.markers > 0) then
      return Match3Failure.Reject("Tests/Match3DocumentedDemoTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3DocumentedDemoTests)
