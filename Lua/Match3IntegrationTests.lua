local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Json = require("Util/Json/dkjson")

local function Match3IntegrationTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3)
    }
  })
  Board.items.Broken = 1
  local Proxy = {}
  
  function Proxy.Get(Category, Id)
    if "Items" == Category and "Broken" == Id then
      local BrokenItemRule = {}
      
      function BrokenItemRule.Build()
        local EffectRequests = {
          {kind = "shuffle"},
          {kind = "illegal"}
        }
        return EffectRequests
      end
      
      return Match3Failure.Expose(BrokenItemRule)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Before = Match3Util.Encode(Board)
  local Original, Result = Match3CommandExecutor.Execute(Board, {kind = "item", item = "Broken"}, Proxy)
  Match3Harness.Eq(Result.ok, false)
  if Original ~= Board then
    return Match3Failure.Reject("Tests/Match3IntegrationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board), Before)
  local Endless = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  Endless.level.refill = true
  Endless.level.allowDeadlock = true
  Endless.level.colorWeights = {
    1,
    0,
    0,
    0,
    0,
    0
  }
  local Fingerprint = Match3Util.Encode(Endless)
  local UnchangedBoard, Failed = Match3CommandExecutor.Execute(Endless, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if UnchangedBoard ~= Endless then
    return Match3Failure.Reject("Tests/Match3IntegrationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Failed.ok, false)
  if not Failed.reason:find("100") then
    return Match3Failure.Reject("Tests/Match3IntegrationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Endless), Fingerprint)
  local Reward = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 1}
    }
  })
  Reward.goals = {
    {
      definition = {
        kind = "EntityClear",
        type = "Snow",
        count = 1
      },
      progress = 0
    }
  }
  local Won, Success = Match3CommandExecutor.Execute(Reward, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if not Success.ok then
    return Match3Failure.Reject(Success.reason)
  end
  Match3Harness.Eq(Won.score, 1010)
  Match3Harness.Eq(Won.moves, 0)
  Match3Harness.Eq(Won.status, "won")
  local Match3HostMock = require(Match3ModulePath .. "Session/Match3HostMock").New()
  Match3Harness.Eq(Match3HostMock:Submit("s", {
    status = "won",
    score = Won.score
  }), true)
  Match3Harness.Eq(Match3HostMock:Submit("s", {
    status = "won",
    score = Won.score
  }), false)
  Match3Harness.Eq(Match3Failure.Try(Match3HostMock.Submit, Match3HostMock, "s", {status = "lost", score = 1}), false)
  local Bird = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1, "Bird")
    },
    {
      content = Match3Harness.Animal(1)
    }
  })
  Match3Harness.Eq(#require(Match3ModulePath .. "Core/Match3MatchResolver").Find(Bird, Catalog), 0)
  local Packet = Match3PresentationPlan.Build(Bird, nil, nil, Match3ConfigLoader.Load(), "session", 0)
  Match3Harness.Eq(Packet.nodes[1].position, {0.07, 0.07})
  Match3Harness.Eq(#Packet.nodes, 6)
  Match3Harness.Eq(Packet.toRevision, 0)
  local Native = {}
  
  function Native.GetCapabilities()
    return "{\"version\":2,\"lifecycle\":true,\"pooledUMG\":true,\"visualStateVersion\":1,\"textPresentationVersion\":1,\"imagePresentationVersion\":1,\"screenEffects\":true,\"anchorEffectsVersion\":1}"
  end
  
  function Native.SetInteractionPolicy()
  end
  
  function Native.SetVisualStateContext()
    return true
  end
  
  function Native.CancelSession()
  end
  
  function Native.ApplySnapshot()
    return true
  end
  
  function Native.SubmitBatch()
    return true
  end
  
  function Native.SetPlaybackState()
  end
  
  function Native.PrepareResources()
    return true
  end
  
  function Native.GetLastError()
    return ""
  end
  
  local Events = 0
  local Adapter = Match3NativeAdapter.New(Native, "new", require(Match3ModulePath .. "Tests/Match3TestConfigLoader").Load(), function()
    Events = Events + 1
  end)
  Adapter.PendingBatchId = 3
  Adapter.bPlaying = true
  Adapter.Revision = 8
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "old",
    batch = 3,
    revision = 8
  }))
  Match3Harness.Eq(Events, 0)
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "new",
    batch = 2,
    revision = 8
  }))
  Match3Harness.Eq(Events, 0)
  Adapter:Receive(Json.encode({
    kind = "idle",
    session = "new",
    batch = 3,
    revision = 8
  }))
  Match3Harness.Eq(Events, 1)
  Match3Harness.Eq(Adapter.bPlaying, false)
  Adapter:Cancel()
  Adapter:Receive(Json.encode({
    kind = "cell",
    session = "new",
    r = 0,
    c = 0
  }))
  Match3Harness.Eq(Events, 1)
  Match3Harness.Eq(Match3Failure.Try(Match3Replay.Play, {version = 2}, Catalog), false)
end

return Match3IntegrationTests
