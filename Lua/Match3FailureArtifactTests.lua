local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3FailureArtifact = require(Match3ModulePath .. "Diagnostics/Match3FailureArtifact")
local Json = require("Util/Json/dkjson")
local Match3FailureArtifactTests = {}

function Match3FailureArtifactTests.Run(Catalog)
  local Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  Match3Harness.Eq(Session:Command(Command).ok, true)
  local Authority = Match3Util.Encode(Session.board)
  local Context = {
    board = Session.board,
    stage = "presentation",
    reason = "BuildRejected",
    generation = 4,
    lastSubmittedCommand = Command,
    failure = {
      reason = "BuildRejected",
      recoveryReason = "SnapshotRejected",
      state = "faulted"
    },
    configuration = {VersionDigest = "TestDigest", PlannerSource = "TestOnly"},
    presentation = {state = "faulted", revision = 0}
  }
  local SavedText, Writes = nil, 0
  local Boundary = {
    newId = function()
      return "1234-ABCD"
    end,
    write = function(Path, Text)
      Writes = Writes + 1
      Match3Harness.Eq(Path, "Match3GameTest/Failures/1234-ABCD.json")
      SavedText = Text
      return true
    end
  }
  local Saved = Match3FailureArtifact.Save(Context, Boundary)
  Match3Harness.Eq(Saved.ok, true)
  Match3Harness.Eq(Writes, 1)
  local Record = Json.decode(SavedText)
  Match3Harness.Eq(Record.kind, "diagnostic_failure")
  Match3Harness.Eq(Record.acceptanceEligible, false)
  Match3Harness.Eq(Record.failure.reason, "BuildRejected")
  Match3Harness.Eq(Record.failure.recoveryReason, "SnapshotRejected")
  Match3Harness.Eq(Record.committedBoard.revision, 1)
  Match3Harness.Eq(Record.presentation.revision, 0)
  Match3Harness.Eq(Record.configuration.versionDigest, "TestDigest")
  local bTaggedAccepted, TaggedReason = Match3Failure.Try(Match3Replay.Play, Record.replay, Catalog)
  if bTaggedAccepted or not tostring(TaggedReason):find("\229\155\158\230\148\190", 1, true) then
    return Match3Failure.Reject("\233\187\152\232\174\164JSON\231\177\187\229\158\139\230\160\135\232\174\176\228\184\141\232\131\189\232\191\155\229\133\165\229\155\158\230\148\190")
  end
  local Plain = Json.decode(SavedText, 1, nil, nil, nil)
  Match3Harness.Eq(Match3Util.Encode(Match3Replay.Play(Plain.replay, Catalog).board), Authority)
  local Artifact = Match3FailureArtifact.Build(Context)
  Artifact.committedBoard.moves = -10
  Artifact.replay.commands[1].item = "Changed"
  Artifact.failure.reason = "Changed"
  Match3Harness.Eq(Context.failure.reason, "BuildRejected")
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority, "\232\175\138\230\150\173\231\148\159\230\136\144\228\184\141\230\148\185\229\143\152\229\183\178\230\143\144\228\186\164\232\167\132\229\136\153")
  local Empty = Match3FailureArtifact.Build({
    stage = "initialization",
    reason = "MissingConfig"
  })
  Match3Harness.Eq(Empty.reason, "MissingConfig")
  Match3Harness.Eq(Empty.replay, nil)
  Match3Harness.Eq(Empty.committedBoard, nil)
  for _, Id in ipairs({
    "../Escape",
    "A/B",
    "",
    string.rep("a", 65)
  }) do
    function Boundary.newId()
      return Id
    end
    
    local Rejected = Match3FailureArtifact.Save(Context, Boundary)
    Match3Harness.Eq(Rejected.ok, false)
    Match3Harness.Eq(Rejected.path, nil)
    Match3Harness.Eq(Writes, 1, "\233\157\158\230\179\149\230\150\135\228\187\182\230\160\135\232\175\134\228\184\141\232\176\131\231\148\168IO")
  end
  
  function Boundary.newId()
    return nil
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).ok, false)
  
  function Boundary.newId()
    return "Valid"
  end
  
  function Boundary.encode()
    return nil
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).ok, false)
  Match3Harness.Eq(Writes, 1)
  
  function Boundary.encode()
    return Match3Failure.Reject("EncodeRejected")
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).reason, "EncodeRejected")
  Boundary.encode = nil
  
  function Boundary.write()
    return false
  end
  
  local RejectedWrite = Match3FailureArtifact.Save(Context, Boundary)
  Match3Harness.Eq(RejectedWrite.ok, false)
  Match3Harness.Eq(RejectedWrite.path, nil)
  Match3Harness.Eq(nil ~= RejectedWrite.reason:find("\229\134\153\231\155\152\229\164\177\232\180\165", 1, true), true)
  
  function Boundary.write()
    return nil
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).ok, false)
  
  function Boundary.write()
    return Match3Failure.Reject("DiskRejected")
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).reason, "DiskRejected")
  
  function Boundary.write()
    return Boundary.MissingInterface()
  end
  
  Match3Harness.Eq(Match3FailureArtifact.Save(Context, Boundary).ok, false)
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority)
end

return Match3Failure.Expose(Match3FailureArtifactTests)
