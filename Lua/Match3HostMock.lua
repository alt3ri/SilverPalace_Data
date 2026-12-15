local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3HostMock = {}

function Match3HostMock.New()
  local HostMock = {
    results = {}
  }
  
  function HostMock:Submit(SessionId, Result)
    if Result.status ~= "won" and Result.status ~= "lost" then
      return Match3Failure.Reject("\229\143\170\232\131\189\230\143\144\228\186\164\231\187\136\229\177\128")
    end
    if self.results[SessionId] then
      if Match3Util.Encode(self.results[SessionId]) ~= Match3Util.Encode(Result) then
        return Match3Failure.Reject("\229\144\140\228\184\128\228\188\154\232\175\157\231\187\147\230\158\156\229\134\178\231\170\129")
      end
      return false
    end
    self.results[SessionId] = Match3Util.Copy(Result)
    return true
  end
  
  return Match3Failure.Expose(HostMock)
end

return Match3Failure.Expose(Match3HostMock)
