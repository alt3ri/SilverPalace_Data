local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3FailureTests = {}

function Match3FailureTests.Run()
  local OriginalLogger = _SP.Logger
  local Messages = {}
  local TestLogger = {}
  
  function TestLogger.LogError(Format, ...)
    Messages[#Messages + 1] = string.format(Format, ...)
  end
  
  _SP.Logger = TestLogger
  local bVerified, VerificationReason = Match3Failure.Try(function()
    local bContinued = false
    local bAccepted, Reason = Match3Failure.Try(function()
      local function InnerValidation()
        return Match3Failure.Reject("\232\190\147\229\133\165\233\157\158\230\179\149\239\188\154\229\174\140\230\136\144\231\142\135 50% / %s")
      end
      
      InnerValidation()
      bContinued = true
    end)
    if bAccepted or bContinued or "\232\190\147\229\133\165\233\157\158\230\179\149\239\188\154\229\174\140\230\136\144\231\142\135 50% / %s" ~= Reason or 1 ~= #Messages then
      return Match3Failure.Reject("\230\139\146\231\187\157\229\191\133\233\161\187\232\174\176\229\189\149\228\184\128\230\172\161\230\151\165\229\191\151\239\188\140\229\185\182\229\129\156\230\173\162\229\134\133\229\164\150\229\177\130\229\144\142\231\187\173\230\147\141\228\189\156")
    end
    if not Messages[1]:find("50% / %s", 1, true) then
      return Match3Failure.Reject("\230\151\165\229\191\151\228\184\141\232\131\189\230\138\138\233\148\153\232\175\175\230\150\135\230\156\172\228\184\173\231\154\132\231\153\190\229\136\134\229\143\183\229\189\147\228\189\156\230\160\188\229\188\143\229\143\130\230\149\176")
    end
    local bOuterCompleted = Match3Failure.Try(function()
      local bInnerCompleted = Match3Failure.Try(function()
        return Match3Failure.Reject("\233\162\132\230\156\159\231\154\132\229\177\128\233\131\168\230\139\146\231\187\157")
      end)
      if bInnerCompleted then
        return Match3Failure.Reject("\229\134\133\229\177\130\230\139\146\231\187\157\232\162\171\230\160\135\232\174\176\228\184\186\230\136\144\229\138\159")
      end
    end)
    if not bOuterCompleted then
      return Match3Failure.Reject("\229\183\178\229\164\132\231\144\134\231\154\132\229\134\133\229\177\130\230\139\146\231\187\157\228\184\141\232\131\189\230\177\161\230\159\147\229\164\150\229\177\130\231\187\147\230\158\156")
    end
    local ExampleAPI = {}
    
    function ExampleAPI.Read()
      return Match3Failure.Reject("\229\133\172\229\188\128\229\133\165\229\143\163\230\139\146\231\187\157")
    end
    
    function ExampleAPI.Values()
      return nil, false, 0, ""
    end
    
    Match3Failure.Expose(ExampleAPI)
    local IndependentCaller = coroutine.create(function()
      return ExampleAPI.Read()
    end)
    local bCalled, Value, PublicReason = coroutine.resume(IndependentCaller)
    if not bCalled or nil ~= Value or "\229\133\172\229\188\128\229\133\165\229\143\163\230\139\146\231\187\157" ~= PublicReason then
      return Match3Failure.Reject("\229\133\172\229\188\128\229\133\165\229\143\163\229\191\133\233\161\187\230\143\144\228\190\155\230\153\174\233\128\154\229\164\177\232\180\165\232\191\148\229\155\158\229\128\188")
    end
    local bSucceeded, First, Second, Third, Fourth = Match3Failure.Try(ExampleAPI.Values)
    if not bSucceeded or nil ~= First or false ~= Second or 0 ~= Third or "" ~= Fourth then
      return Match3Failure.Reject("\230\173\163\229\184\184\229\164\154\232\191\148\229\155\158\229\128\188\227\128\129nil\227\128\129false\227\128\1290\227\128\129\231\169\186\229\173\151\231\172\166\228\184\178\229\191\133\233\161\187\229\142\159\230\160\183\228\191\157\231\149\153")
    end
    local bUnexpected, UnexpectedReason = Match3Failure.Try(function()
      local MissingObject
      return MissingObject.Value
    end)
    if bUnexpected or not tostring(UnexpectedReason):find("nil", 1, true) then
      return Match3Failure.Reject("\231\172\172\228\184\137\230\150\185\230\132\143\229\164\150\232\191\144\232\161\140\233\148\153\232\175\175\229\191\133\233\161\187\232\191\148\229\155\158\229\164\177\232\180\165\239\188\140\228\184\141\229\190\151\232\174\176\228\189\156\230\181\139\232\175\149\233\128\154\232\191\135")
    end
    local bYielded, YieldReason = Match3Failure.Try(function()
      coroutine.yield("unsupported")
    end)
    if bYielded or not tostring(YieldReason):find("\228\184\141\229\133\129\232\174\184\229\188\130\230\173\165\230\140\130\232\181\183", 1, true) then
      return Match3Failure.Reject("\229\144\140\230\173\165\230\160\161\233\170\140\232\190\185\231\149\140\228\184\141\232\131\189\228\186\164\228\187\152\230\130\172\231\169\186\229\141\143\231\168\139")
    end
    local bSorted, SortReason = Match3Failure.Try(function()
      table.sort({2, 1}, function()
        return Match3Failure.Reject("\229\143\170\232\175\187\230\142\146\229\186\143\229\155\158\232\176\131\230\139\146\231\187\157")
      end)
    end)
    if bSorted or "\229\143\170\232\175\187\230\142\146\229\186\143\229\155\158\232\176\131\230\139\146\231\187\157" ~= SortReason then
      return Match3Failure.Reject("\228\184\141\229\143\175\230\140\130\232\181\183\231\154\132C\229\155\158\232\176\131\228\185\159\229\191\133\233\161\187\228\191\157\231\149\153\229\142\159\229\167\139\229\164\177\232\180\165\229\142\159\229\155\160\229\185\182\230\139\146\231\187\157\228\189\156\231\148\168\229\159\159")
    end
    local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
    local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
    local UnequalPairs = {
      {Actual = 1, Expected = "1"},
      {Actual = 1, Expected = 1.0000000000000002},
      {Actual = false, Expected = "false"},
      {Expected = "nil"},
      {
        Actual = {value = 1},
        Expected = {value = "1"}
      },
      {
        Actual = {
          {flag = false}
        },
        Expected = {
          {flag = "false"}
        }
      },
      {
        Actual = {
          [1] = "value"
        },
        Expected = {
          ["1"] = "value"
        }
      },
      {
        Actual = {
          [false] = "value"
        },
        Expected = {
          ["false"] = "value"
        }
      },
      {
        Actual = {},
        Expected = {flag = false}
      }
    }
    for Index, Pair in ipairs(UnequalPairs) do
      local ActualBefore = Match3Util.Copy(Pair.Actual)
      local ExpectedBefore = Match3Util.Copy(Pair.Expected)
      local bEqualAccepted, EqualReason = Match3Failure.Try(function()
        Match3Harness.Eq(Pair.Actual, Pair.Expected, "\231\177\187\229\158\139\228\184\165\230\160\188\230\142\162\233\146\136 50% / %s")
      end)
      if bEqualAccepted or not tostring(EqualReason):find("\231\177\187\229\158\139\228\184\165\230\160\188\230\142\162\233\146\136 50% / %s", 1, true) then
        return Match3Failure.Reject("\230\150\173\232\168\128\228\184\141\229\190\151\230\142\165\229\143\151\228\184\141\229\144\140\231\177\187\229\158\139/\233\148\174/\229\173\151\230\174\181\239\188\140\230\161\136\228\190\139=" .. Index)
      end
      if not Match3Util.Equal(Pair.Actual, ActualBefore) or not Match3Util.Equal(Pair.Expected, ExpectedBefore) then
        return Match3Failure.Reject("\230\150\173\232\168\128\229\164\177\232\180\165\228\184\141\232\131\189\228\191\174\230\148\185\228\187\187\228\184\128\230\175\148\232\190\131\229\175\185\232\177\161")
      end
    end
    local Shared = {
      flag = false,
      count = 0,
      text = ""
    }
    local EqualPairs = {
      {},
      {Actual = false, Expected = false},
      {Actual = 1, Expected = 1.0},
      {
        Actual = {},
        Expected = {}
      },
      {
        Actual = {
          [1] = "number key",
          ["1"] = "string key"
        },
        Expected = {
          ["1"] = "string key",
          [1] = "number key"
        }
      },
      {
        Actual = {Shared, Shared},
        Expected = {
          Match3Util.Copy(Shared),
          Match3Util.Copy(Shared)
        }
      }
    }
    for Index, Pair in ipairs(EqualPairs) do
      if not Match3Failure.Try(Match3Harness.Eq, Pair.Actual, Pair.Expected) then
        return Match3Failure.Reject("\229\144\140\231\177\187\229\158\139\231\186\175\230\149\176\230\141\174\231\155\184\231\173\137\228\184\141\232\131\189\232\162\171\230\139\146\231\187\157\239\188\140\230\161\136\228\190\139=" .. Index)
      end
    end
    local Match3CoreTests = require(Match3ModulePath .. "Tests/Match3CoreTests")
    local OriginalRun = Match3CoreTests.Run
    
    function Match3CoreTests.Run()
      return Match3Failure.Reject("\230\181\139\232\175\149\229\164\177\232\180\165\231\187\159\232\174\161\230\142\162\233\146\136")
    end
    
    local FailureReport = require(Match3ModulePath .. "Tests/Match3Runner").Run("Core")
    Match3CoreTests.Run = OriginalRun
    if 1 ~= FailureReport.failed or 0 ~= FailureReport.passed or not FailureReport.cases[1].reason:find("\230\181\139\232\175\149\229\164\177\232\180\165\231\187\159\232\174\161\230\142\162\233\146\136", 1, true) then
      return Match3Failure.Reject("\230\151\165\229\191\151\229\188\143\229\164\177\232\180\165\229\191\133\233\161\187\229\174\158\233\153\133\232\174\161\229\133\165 Runner.failed\239\188\140\228\184\141\232\131\189\229\143\170\232\190\147\229\135\186\230\151\165\229\191\151\231\132\182\229\144\142\232\174\176\228\189\156\233\128\154\232\191\135")
    end
    
    function Match3CoreTests.Run()
      Match3Harness.Eq({value = false}, {value = "false"}, "\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180\231\187\159\232\174\161\230\142\162\233\146\136")
    end
    
    local EqualityReport = require(Match3ModulePath .. "Tests/Match3Runner").Run("Core")
    Match3CoreTests.Run = OriginalRun
    if 1 ~= EqualityReport.failed or 0 ~= EqualityReport.passed or not tostring(EqualityReport.cases[1].reason):find("\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180\231\187\159\232\174\161\230\142\162\233\146\136", 1, true) then
      return Match3Failure.Reject("\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180\229\191\133\233\161\187\229\174\158\233\153\133\232\174\161\229\133\165Runner\229\164\177\232\180\165\239\188\140\228\184\141\232\131\189\229\143\170\232\190\147\229\135\186\230\151\165\229\191\151")
    end
    return true
  end)
  _SP.Logger = OriginalLogger
  if not bVerified then
    return Match3Failure.Reject(VerificationReason)
  end
  return true
end

return Match3FailureTests
