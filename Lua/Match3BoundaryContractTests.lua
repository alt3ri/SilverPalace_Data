local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Schema = require(Match3ModulePath .. "Contracts/Match3ConfigSchema")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Repository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Guide = require(Match3ModulePath .. "Session/Match3ObstacleGuide")
local Match3BoundaryContractTests = {}

function Match3BoundaryContractTests.CheckSchema()
  for Missing = 1, 4 do
    local Sparse = {
      1,
      1,
      1,
      1
    }
    Sparse[Missing] = nil
    local Before = Match3Util.Copy(Sparse)
    for _, Definition in ipairs({
      Match3Schema.GemStyles.Fields.Tint,
      Match3Schema.Diagnostics.Fields.SpeedSteps
    }) do
      for _, bPartial in ipairs({false, true}) do
        local bAccepted, Reason = Match3Failure.Try(Match3Schema.Validate, Sparse, Definition, "BoundarySparse", bPartial)
        local bDenseShort = nil == Definition.Count and 4 == Missing
        if bAccepted ~= bDenseShort or not bAccepted and not tostring(Reason):find("BoundarySparse", 1, true) then
          return Match3Failure.Reject("Schema\229\191\133\233\161\187\230\139\146\231\187\157\231\168\128\231\150\143\230\149\176\231\187\132\228\189\134\228\191\157\231\149\153\229\144\136\230\179\149\229\143\152\233\149\191\230\136\170\231\159\173\239\188\140\231\188\186\233\161\185=" .. Missing)
        end
      end
    end
    Match3Harness.Eq(Sparse, Before, "Schema\233\170\140\232\175\129\228\184\141\228\191\174\230\148\185\232\190\147\229\133\165")
  end
  local SparseTint = {
    1,
    1,
    1,
    1
  }
  SparseTint[2] = nil
  local Overrides = {
    GemStyles = {
      ["Gem.Blue"] = {Tint = SparseTint}
    }
  }
  local Before = Match3Util.Copy(Overrides)
  local bLoaded, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides})
  if bLoaded or not tostring(Reason):find("Tint", 1, true) then
    return Match3Failure.Reject("\231\156\159\229\174\158Loader\228\184\141\229\190\151\229\144\136\229\185\182/\229\134\187\231\187\147\231\188\186\229\176\145\228\184\173\233\151\180\229\136\134\233\135\143\231\154\132Tint")
  end
  Match3Harness.Eq(Overrides, Before)
  for _, Key in ipairs({
    0,
    -1,
    1.5,
    "2",
    false
  }) do
    local Invalid = {
      1,
      1,
      1,
      1
    }
    Invalid[Key] = 1
    if Match3Failure.Try(Match3Schema.Validate, Invalid, Match3Schema.GemStyles.Fields.Tint, "BadArrayKey", true) then
      return Match3Failure.Reject("\230\149\176\231\187\132\233\162\157\229\164\150\233\157\158\230\179\149\233\148\174\229\191\133\233\161\187\230\139\146\231\187\157\239\188\154" .. tostring(Key))
    end
  end
  for _, bPartial in ipairs({false, true}) do
    if not Match3Failure.Try(Match3Schema.Validate, {
      1,
      0.5,
      0,
      1
    }, Match3Schema.GemStyles.Fields.Tint, "DenseTint", bPartial) or not Match3Failure.Try(Match3Schema.Validate, {
      0.5,
      1,
      2
    }, Match3Schema.Diagnostics.Fields.SpeedSteps, "DenseSpeeds", bPartial) then
      return Match3Failure.Reject("\229\144\136\230\179\149\229\175\134\233\155\134\230\149\176\231\187\132\229\191\133\233\161\187\228\191\157\231\149\153")
    end
  end
  local Valid = Match3ConfigLoader.Load({
    LevelOverrides = {
      GemStyles = {
        ["Gem.Blue"] = {
          Tint = {
            1,
            0.5,
            0,
            1
          }
        }
      }
    }
  })
  Match3Harness.Eq(Valid.GemsByColor[1].Tint[2], 0.5, "\229\144\136\230\179\149\230\149\176\231\187\132\232\166\134\231\155\150\228\187\141\230\149\180\228\189\147\230\155\191\230\141\162")
end

function Match3BoundaryContractTests.CheckReplay(Catalog)
  local Source = Match3Util.Copy(Match3Harness.Board(3, 4, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(4)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(4)
    },
    {
      content = Match3Harness.Animal(5)
    }
  }).level)
  local Session = Match3Session.New(Source, Catalog)
  local Empty = Match3Replay.Export(Session.board)
  Match3Harness.Eq(Match3Replay.Play(Empty, Catalog):Snapshot(), Session:Snapshot())
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Record = Match3Replay.Export(Session.board)
  local Before = Match3Util.Copy(Record)
  Match3Harness.Eq(Match3Replay.Play(Record, Catalog):Snapshot(), Session:Snapshot())
  Match3Harness.Eq(Record, Before)
  local Sparse = {
    Command,
    Command,
    Command,
    Command
  }
  Sparse[2] = nil
  local Arrays = {
    {Value = Sparse},
    {
      Value = {
        [2] = Command
      }
    },
    {
      Value = {Command, extra = Command}
    },
    {
      Value = {
        [0] = Command
      }
    },
    {
      Value = {
        [1.5] = Command
      }
    },
    {
      Value = {
        [false] = Command
      }
    },
    {
      Value = {false}
    },
    {
      Value = {"swap"}
    },
    {Value = false},
    {},
    {
      Value = setmetatable({Command}, {})
    },
    {
      Value = {
        setmetatable(Match3Util.Copy(Command), {})
      }
    }
  }
  local OriginalNew, Starts = Match3Session.New, 0
  
  function Match3Session.New(...)
    Starts = Starts + 1
    return OriginalNew(...)
  end
  
  local bChecked, CheckReason = Match3Failure.Try(function()
    for Index, Case in ipairs(Arrays) do
      local Invalid = {
        version = 1,
        level = Source,
        commands = Case.Value
      }
      local bAccepted, Reason = Match3Failure.Try(Match3Replay.Play, Invalid, Catalog)
      if bAccepted or 0 ~= Starts or not tostring(Reason):find("\229\155\158\230\148\190", 1, true) then
        return Match3Failure.Reject("\229\155\158\230\148\190\229\191\133\233\161\187\229\156\168\229\136\155\229\187\186\228\188\154\232\175\157\229\137\141\230\139\146\231\187\157\230\149\180\228\187\189\233\157\158\230\179\149\230\149\176\231\187\132\239\188\140\230\161\136\228\190\139=" .. Index)
      end
    end
    for _, Case in ipairs({
      {},
      {Value = false},
      {Value = "record"},
      {Value = 1},
      {
        Value = setmetatable(Match3Util.Copy(Record), {})
      }
    }) do
      local bAccepted, Reason = Match3Failure.Try(Match3Replay.Play, Case.Value, Catalog)
      if bAccepted or 0 ~= Starts or not tostring(Reason):find("\229\155\158\230\148\190", 1, true) then
        return Match3Failure.Reject("\233\157\158\230\179\149\229\155\158\230\148\190\229\164\150\229\163\179\229\191\133\233\161\187\229\189\162\230\136\144\230\153\174\233\128\154\230\139\146\231\187\157")
      end
    end
  end)
  Match3Session.New = OriginalNew
  if not bChecked then
    return Match3Failure.Reject(CheckReason)
  end
  Match3Harness.Eq(Record, Before, "\229\164\177\232\180\165\229\155\158\230\148\190\228\184\141\232\131\189\228\191\174\230\148\185\229\142\159\229\144\136\230\179\149\232\174\176\229\189\149")
end

function Match3BoundaryContractTests.CheckRandom()
  local OriginalNext = Match3Random.Next
  local Calls = 0
  
  function Match3Random.Next(Stream)
    Calls = Calls + 1
    if Calls > 3 then
      return Match3Failure.Reject("\230\181\139\232\175\149\229\174\136\229\141\171\239\188\154\233\157\158\230\179\149\232\140\131\229\155\180\229\183\178\232\191\155\229\133\165\230\139\146\231\187\157\233\135\135\230\160\183\229\190\170\231\142\175")
    end
    return OriginalNext(Stream)
  end
  
  local bChecked, CheckReason = Match3Failure.Try(function()
    for _, Case in ipairs({
      {Value = 4294967297},
      {Value = 0},
      {Value = -1},
      {Value = 1.5},
      {
        Value = math.huge
      },
      {
        Value = -math.huge
      },
      {
        Value = 0 / 0
      },
      {Value = "6"},
      {Value = false},
      {}
    }) do
      Calls = 0
      local Stream = Match3Random.New(1)
      local State = Stream.state
      local bAccepted, Reason = Match3Failure.Try(Match3Random.Index, Stream, Case.Value)
      if bAccepted or 0 ~= Calls or Stream.state ~= State or not tostring(Reason):find("\233\154\143\230\156\186\232\140\131\229\155\180", 1, true) then
        return Match3Failure.Reject("\233\157\158\230\179\149\233\154\143\230\156\186\232\140\131\229\155\180\229\191\133\233\161\187\229\156\168Next\229\137\141\230\139\146\231\187\157\228\184\148\228\191\157\230\140\129\229\142\159\233\154\143\230\156\186\230\181\129")
      end
    end
  end)
  Match3Random.Next = OriginalNext
  if not bChecked then
    return Match3Failure.Reject(CheckReason)
  end
  local Largest = Match3Random.New(1)
  Match3Harness.Eq(Match3Random.Index(Largest, 4294967296), 270370)
  Match3Harness.Eq(Largest.state, 270369)
  Match3Harness.Eq(Match3Random.Index(Match3Random.New(1), 1), 1)
  Match3Harness.Eq(Match3Random.Index(Match3Random.New(1), 6), 4)
end

function Match3BoundaryContractTests.CheckGuide(Catalog)
  local function Present(Level)
    local Board = Match3Session.New(Level, Catalog).board
    
    local Before = Match3Util.Copy(Board)
    local Features = Match3Guide.FindPresent(Board)
    Match3Harness.Eq(Board, Before, "\230\156\186\229\136\182\229\143\145\231\142\176\228\184\141\229\190\151\228\191\174\230\148\185\228\187\187\228\189\149\230\157\131\229\168\129\231\138\182\230\128\129")
    return Features, Board
  end
  
  local SharedLevel = Match3Repository.Load("SharedProductionDemo")
  local Shared, Board = Present(SharedLevel)
  if not (Shared["Mechanisms/SharedProduction"] and Shared["Mechanisms/SpawnLimit"]) or Shared["Entities/Coin"] or Shared["Entities/SugarJar"] then
    return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\228\186\167/\233\153\144\233\162\157\233\166\150\230\172\161\228\187\139\231\187\141\233\129\151\230\188\143\239\188\140\230\136\150\229\176\134\229\176\154\230\156\170\229\135\186\231\148\159\233\133\141\230\150\185\228\188\170\232\163\133\229\183\178\229\135\186\231\142\176")
  end
  local Config = Match3ConfigLoader.Load()
  local Guide = Match3Guide.New()
  Guide:Start(Board, Config)
  local Cards = {}
  for _, Card in ipairs(Guide.Cards) do
    Cards[Card.Key] = (Cards[Card.Key] or 0) + 1
  end
  Match3Harness.Eq(Cards["Mechanisms/SharedProduction"], Config.Guide.Entries["Mechanisms/SharedProduction"].bAutoIntroduce and 1 or nil)
  Match3Harness.Eq(Cards["Mechanisms/SpawnLimit"], 1)
  local Enabled = Match3ConfigLoader.Load({
    LevelOverrides = {
      Guide = {
        Entries = {
          ["Mechanisms/SharedProduction"] = {bAutoIntroduce = true},
          ["Mechanisms/DigWindow"] = {bAutoIntroduce = true}
        }
      }
    }
  })
  Guide:Start(Board, Enabled)
  local SharedCards = 0
  for _, Card in ipairs(Guide.Cards) do
    if "Mechanisms/SharedProduction" == Card.Key then
      SharedCards = SharedCards + 1
    end
  end
  Match3Harness.Eq(SharedCards, 1, "\230\152\190\229\188\143\229\144\175\231\148\168\229\144\142\229\191\133\233\161\187\229\174\158\233\153\133\232\191\155\229\133\165\232\135\170\229\138\168\228\187\139\231\187\141\233\152\159\229\136\151\228\184\148\229\142\187\233\135\141")
  local Unlimited = Match3Util.Copy(SharedLevel)
  for _, Rule in pairs(Unlimited.sharedProduction.rules) do
    Rule.aliveMax, Rule.totalMax, Rule.perCommandMax = nil, nil, nil
    Rule.minimumSwaps, Rule.intervalSwaps = 0, 0
    Rule.aliveScope, Rule.aliveSelector = nil, nil
  end
  local UnlimitedFeatures = Present(Unlimited)
  if not UnlimitedFeatures["Mechanisms/SharedProduction"] or UnlimitedFeatures["Mechanisms/SpawnLimit"] then
    return Match3Failure.Reject("\230\151\160\228\184\138\233\153\144/\233\155\182\233\151\168\230\167\155\228\184\141\232\131\189\228\188\170\232\163\133\230\156\137\233\153\144\233\162\157")
  end
  local Zero = Match3Util.Copy(Unlimited)
  Zero.sharedProduction.rules.CoinQuota.totalMax = 0
  if not Present(Zero)["Mechanisms/SpawnLimit"] then
    return Match3Failure.Reject("\233\155\182\228\184\138\233\153\144\230\152\175\230\156\137\230\149\136\233\153\144\229\136\182\239\188\140\228\185\159\229\191\133\233\161\187\228\187\139\231\187\141")
  end
  local Unused = Match3Util.Copy(SharedLevel)
  Unused.producers = {}
  if Match3Failure.Try(Match3Session.New, Unused, Catalog) then
    return Match3Failure.Reject("\230\178\161\230\156\137\229\174\158\233\153\133\231\148\159\230\136\144\229\143\163\229\188\149\231\148\168\231\154\132\229\133\177\228\186\171\231\187\132\229\191\133\233\161\187\232\162\171\230\173\163\229\188\143Session\230\139\146\231\187\157")
  end
  local UnusedQuery = Match3Util.Copy(Board)
  UnusedQuery.level.producers = {}
  local UnusedBefore = Match3Util.Copy(UnusedQuery)
  local UnusedFeatures = Match3Guide.FindPresent(UnusedQuery)
  Match3Harness.Eq(UnusedQuery, UnusedBefore)
  if UnusedFeatures["Mechanisms/SharedProduction"] or UnusedFeatures["Mechanisms/SpawnLimit"] then
    return Match3Failure.Reject("\230\156\170\232\162\171\231\156\159\229\174\158\231\148\159\228\186\167\229\143\163\229\188\149\231\148\168\231\154\132\232\167\132\229\136\153\228\184\141\232\131\189\229\136\182\233\128\160\233\166\150\230\172\161\228\187\139\231\187\141")
  end
  local DigFeatures, DigBoard = Present(Match3Repository.Load("DigWindowDemo"))
  if not DigFeatures["Mechanisms/DigWindow"] then
    return Match3Failure.Reject("\231\156\159\229\174\158\230\140\150\229\156\176\228\188\154\232\175\157\229\191\133\233\161\187\228\187\139\231\187\141DigWindow")
  end
  Guide:Start(DigBoard, Enabled)
  local DigCards = 0
  for _, Card in ipairs(Guide.Cards) do
    if Card.Key == "Mechanisms/DigWindow" then
      DigCards = DigCards + 1
    end
  end
  Match3Harness.Eq(DigCards, 1)
  if Shared["Mechanisms/DigWindow"] then
    return Match3Failure.Reject("\230\153\174\233\128\154\231\155\152\228\184\141\232\131\189\229\136\182\233\128\160\230\140\150\229\156\176\228\187\139\231\187\141")
  end
end

function Match3BoundaryContractTests.Run(Catalog)
  Match3BoundaryContractTests.CheckSchema()
  Match3BoundaryContractTests.CheckReplay(Catalog)
  Match3BoundaryContractTests.CheckRandom()
  Match3BoundaryContractTests.CheckGuide(Catalog)
end

return Match3Failure.Expose(Match3BoundaryContractTests)
