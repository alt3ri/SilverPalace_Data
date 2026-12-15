local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3MaterialTimeline = {}

function Match3MaterialTimeline.Append(Packet, Node, Trigger, StartSeconds, AvailableSeconds)
  if not (Node and Node.material) or AvailableSeconds <= 0 then
    return
  end
  for _, Kind in ipairs({
    "ScalarTracks",
    "VectorTracks"
  }) do
    for _, Definition in ipairs(Node.material[Kind] or {}) do
      if Definition.Trigger == Trigger then
        Packet.tracks[#Packet.tracks + 1] = {
          id = Node.id,
          channel = "ScalarTracks" == Kind and "materialScalar" or "materialVector",
          parameter = Definition.Parameter,
          delay = StartSeconds,
          duration = math.min(Definition.DurationSeconds, AvailableSeconds),
          curve = Definition.Curve,
          from = Match3Util.Copy(Definition.From),
          to = Match3Util.Copy(Definition.To)
        }
      end
    end
  end
end

return Match3Failure.Expose(Match3MaterialTimeline)
