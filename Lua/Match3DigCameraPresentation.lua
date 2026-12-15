local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DigCameraPresentation = {}

function Match3DigCameraPresentation.Initialize(Packet, Board, Previous)
  local State = (Previous or Board).digState
  if State then
    Packet.camera = {
      offsetRows = State.topRow - 1,
      bAllowManualScroll = false
    }
    Packet.cameraTracks = {}
  end
end

function Match3DigCameraPresentation.Append(Packet, Record, Configuration, StartTimeSeconds)
  if not Packet.camera or "camera" ~= Record.Kind then
    return Match3Failure.Reject("\231\188\186\229\176\145\230\140\150\229\156\176camera\229\144\136\229\144\140")
  end
  local Tracks = Packet.cameraTracks
  local PreviousOffset = #Tracks > 0 and Tracks[#Tracks].to or Packet.camera.offsetRows
  if Record.Details.FromTopRow - 1 ~= PreviousOffset then
    return Match3Failure.Reject("\230\140\150\229\156\176\232\191\135\231\168\139camera\228\184\141\232\191\158\231\187\173")
  end
  Tracks[#Tracks + 1] = {
    delay = StartTimeSeconds,
    duration = Configuration.DigCamera.DurationSeconds,
    from = PreviousOffset,
    to = Record.Details.ToTopRow - 1,
    curve = Configuration.DigCamera.Curve
  }
  return StartTimeSeconds + Configuration.DigCamera.DurationSeconds
end

return Match3Failure.Expose(Match3DigCameraPresentation)
