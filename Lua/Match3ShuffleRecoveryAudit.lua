local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ShuffleResolver = require(Match3ModulePath .. "Core/Match3ShuffleResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ShuffleRecoveryAudit = {}

function Match3ShuffleRecoveryAudit.Inspect(Board, Catalog, NodeBudget)
  return Match3ShuffleResolver.Search(Board, Catalog, function(Candidate, CandidateCatalog)
    return #Match3CommandExecutor.LegalMoves(Candidate, CandidateCatalog) > 0
  end, NodeBudget)
end

return Match3Failure.Expose(Match3ShuffleRecoveryAudit)
