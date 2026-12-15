local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigWindowDemoLevel = require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel")

local function Match3DigWindowMechanismRuleTests(Catalog)
  local Rule = Catalog.Get("Mechanisms", "DigWindow")
  Rule.Validate(Match3DigWindowDemoLevel, Catalog)
  Rule.Validate({
    cells = {}
  }, Catalog)
  local Mutations = {
    function(Level)
      Level.digMode.policy = "GuessCloudCount"
    end,
    function(Level)
      Level.digMode.unknown = true
    end,
    function(Level)
      Level.digMode.visibleRows = 8
    end,
    function(Level)
      Level.digMode.retirementPolicy = nil
    end,
    function(Level)
      Level.digMode.stages[2].topRow = 1
    end,
    function(Level)
      Level.digMode.stages[3].topRow = 10
    end,
    function(Level)
      Level.digMode.stages[1].gates = {}
    end,
    function(Level)
      Level.digMode.stages[1].gates[1].r = 10
    end,
    function(Level)
      Level.digMode.stages[1].gates[1].c = 0
    end,
    function(Level)
      Level.digMode.stages[1].gates[1].slot = "underlay"
    end,
    function(Level)
      Level.digMode.stages[1].gates[2] = Level.digMode.stages[1].gates[1]
    end,
    function(Level)
      Level.digMode.stages[2].gates[1] = Level.digMode.stages[1].gates[1]
    end,
    function(Level)
      Level.digMode.stages[3].gates = {
        {
          r = 17,
          c = 5,
          slot = "content"
        }
      }
    end,
    function(Level)
      Level.digMode.stages.stray = true
    end,
    function(Level)
      Level.digMode.stages[1].gates[1].unknown = 1
    end,
    function(Level)
      Level.cells[77].content = nil
    end,
    function(Level)
      Level.routes = {
        {}
      }
    end,
    function(Level)
      Level.edgeObstacles = {
        {}
      }
    end,
    function(Level)
      Level.initializers = {
        {}
      }
    end,
    function(Level)
      Level.cells[100].randomSpecial = "LineH"
    end,
    function(Level)
      Level.cells[77].content = {type = "Animal", color = 1}
    end,
    function(Level)
      Level.cells[100].content = {type = "Cupboard", hp = 1}
    end,
    function(Level)
      Level.cells[100].content = {type = "Body"}
    end,
    function(Level)
      Level.cells[100].content = {type = "Mimosa", hp = 1}
    end
  }
  for MutationIndex, Mutate in ipairs(Mutations) do
    local Level = Match3Util.Copy(Match3DigWindowDemoLevel)
    Mutate(Level)
    if Match3Failure.Try(Rule.Validate, Level, Catalog) then
      return Match3Failure.Reject("\230\140\150\229\156\176\233\157\158\230\179\149\233\133\141\231\189\174\230\156\170\230\139\146\231\187\157\239\188\154" .. MutationIndex)
    end
  end
end

return Match3DigWindowMechanismRuleTests
