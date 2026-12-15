local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigMimosaDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigMimosaDemoLevel.id = "DigMimosaDemo"
Match3DigMimosaDemoLevel.name = "\230\140\150\229\156\176\239\188\154\229\144\171\231\190\158\232\141\137\230\180\187\233\147\190\239\188\143\229\129\156\233\149\191\239\188\143\233\128\128\229\156\186\229\134\187\231\187\147"
Match3DigMimosaDemoLevel.allowDeadlock = nil
Match3DigMimosaDemoLevel.digMode.directionalCoverPolicy = "ActiveOwnerChainV1"
Match3DigMimosaDemoLevel.cells[77].content.hp = 1
for _, Position in ipairs({
  {3, 7},
  {8, 9},
  {10, 8}
}) do
  Match3DigMimosaDemoLevel.cells[(Position[1] - 1) * 9 + Position[2]].content = {
    type = "Mimosa",
    state = 20,
    growthPolicy = "ValidSwapEndV1"
  }
end
Match3DigMimosaDemoLevel.source = {
  kind = "synthetic",
  adaptations = {
    "\232\183\168\231\170\151\229\144\171\231\190\158\232\141\137\228\189\191\231\148\168\233\161\185\231\155\174ActiveOwnerChainV1\239\188\140\228\184\141\230\129\162\229\164\141\229\174\152\230\150\185\230\156\170\230\143\144\228\190\155\231\154\132\230\187\154\229\177\143/\231\148\159\233\149\191\231\174\151\230\179\149\227\128\130"
  }
}
return Match3DigMimosaDemoLevel
