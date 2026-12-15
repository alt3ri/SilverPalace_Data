local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Presentation/Match3ConfigLoader")
local Match3PlannerTableRows = require(Match3ModulePath .. "Data/Generated/Match3PlannerTableRows")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3TestConfigLoader = {}

function Match3TestConfigLoader.ReadPlannerTable(Sheet)
  return Match3Util.Copy(Match3PlannerTableRows[Sheet])
end

function Match3TestConfigLoader.Load(Options)
  local TestOptions = Match3Util.Copy(Options or {})
  TestOptions.ReadPlannerTable = TestOptions.ReadPlannerTable or Match3TestConfigLoader.ReadPlannerTable
  TestOptions.PlannerSource = TestOptions.PlannerSource or "OfflineWorkbookRows/C_Match3GameConfig.xlsx"
  return Match3ConfigLoader.Load(TestOptions)
end

Match3TestConfigLoader.Merge = Match3ConfigLoader.Merge
return Match3Failure.Expose(Match3TestConfigLoader)
