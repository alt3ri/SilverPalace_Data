local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Json = require("Util/Json/dkjson")
local Match3FailureArtifact = {}

function Match3FailureArtifact.Build(Context)
  local Board, Configuration = Context.board, Context.configuration
  local Artifact = {
    schemaVersion = 1,
    kind = "diagnostic_failure",
    acceptanceEligible = false,
    stage = Context.stage,
    reason = tostring(Context.reason),
    failure = Match3Util.Copy(Context.failure),
    generation = Context.generation,
    levelId = Board and Board.level.id or Context.levelId,
    lastSubmittedCommand = Match3Util.Copy(Context.lastSubmittedCommand),
    presentation = Match3Util.Copy(Context.presentation),
    configuration = Configuration and {
      versionDigest = Configuration.VersionDigest,
      profileId = Configuration.ProfileId,
      platformId = Configuration.PlatformId,
      loadMode = Configuration.LoadMode,
      plannerSource = Configuration.PlannerSource
    } or nil
  }
  if Board then
    Artifact.rulesVersion = Board.rulesVersion
    Artifact.seed = Board.level.seed or 1
    Artifact.source = Match3Util.Copy(Board.level.source)
    Artifact.initialInventory = Match3Util.Copy(Board.level.items or {})
    Artifact.initialMoves = Board.level.moves
    Artifact.replay = Match3Replay.Export(Board)
    Artifact.committedBoard = Match3Util.Copy(Board)
  end
  return Artifact
end

function Match3FailureArtifact.Save(Context, Boundary)
  Boundary = Boundary or {}
  local bSaved, PathOrReason = Match3Failure.Try(function()
    local Artifact = Match3FailureArtifact.Build(Context)
    local Id
    if Boundary.newId then
      Id = Boundary.newId()
    else
      Id = UE.UKismetGuidLibrary.Conv_GuidToString(UE.UKismetGuidLibrary.NewGuid())
    end
    if type(Id) ~= "string" or 0 == #Id or #Id > 64 or not Id:match("^[%w%-]+$") then
      return Match3Failure.Reject("\230\149\133\233\154\156\229\183\165\228\187\182\230\150\135\228\187\182\230\160\135\232\175\134\230\151\160\230\149\136")
    end
    local Path = "Match3GameTest/Failures/" .. Id .. ".json"
    local Text = (Boundary.encode or Json.encode)(Artifact)
    if type(Text) ~= "string" or "" == Text then
      return Match3Failure.Reject("\230\149\133\233\154\156\229\183\165\228\187\182JSON\231\188\150\231\160\129\230\156\170\232\191\148\229\155\158\229\134\133\229\174\185")
    end
    local bWritten
    if Boundary.write then
      bWritten = Boundary.write(Path, Text)
    else
      bWritten = _SP.LoadManager:SaveStringToFile(Path, Text, _SP.PathUtil.DirectoryType.Saved)
    end
    if true ~= bWritten then
      return Match3Failure.Reject("\230\149\133\233\154\156\229\183\165\228\187\182\229\134\153\231\155\152\229\164\177\232\180\165\239\188\154" .. Path)
    end
    return Path
  end)
  local SaveResult = {
    ok = bSaved,
    path = bSaved and PathOrReason or nil,
    reason = not bSaved and tostring(PathOrReason) or nil
  }
  return SaveResult
end

return Match3Failure.Expose(Match3FailureArtifact)
