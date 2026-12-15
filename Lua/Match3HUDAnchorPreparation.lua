local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3GoalCollectionPresentation = require(Match3ModulePath .. "Presentation/Match3GoalCollectionPresentation")
local Match3InventoryPresentation = require(Match3ModulePath .. "Presentation/Match3InventoryPresentation")
local Match3HUDAnchorPreparation = {}

function Match3HUDAnchorPreparation.Preparation(Config)
  local Templates, Seen = {}, {}
  for _, Provider in ipairs({Match3GoalCollectionPresentation, Match3InventoryPresentation}) do
    for _, Template in ipairs(Provider.Preparation(Config)) do
      local Key = Template.resource .. ":" .. Template.labelWidgetName
      if not Seen[Key] then
        Templates[#Templates + 1] = Template
        Seen[Key] = true
      end
    end
  end
  return Templates
end

return Match3Failure.Expose(Match3HUDAnchorPreparation)
