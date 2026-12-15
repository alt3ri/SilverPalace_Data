local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3GoalSchemaTests = {}

local function LevelFor(Goal)
  local Level = Match3Util.Copy(Match3Harness.Board(1, 1).level)
  Level.items = {}
  Level.goals = {
    Match3Util.Copy(Goal)
  }
  if Goal.kind == "QuotaCollect" then
    Level.collectionQuotas = {
      Dog = {count = 8}
    }
  elseif Goal.kind == "DigDepth" then
    Level = Match3LevelRepository.Load("DigWindowDemo")
    Level.goals = {
      Match3Util.Copy(Goal)
    }
  end
  return Level
end

local function Rejects(Level, Catalog, ExpectedReason)
  local Before = Match3Util.Encode(Level)
  for _, Entry in ipairs({
    Match3LevelValidator.Check,
    Match3Session.New
  }) do
    local bOk, Reason = Match3Failure.Try(Entry, Level, Catalog)
    Match3Harness.Eq(bOk, false, "\230\156\170\230\182\136\232\180\185/\231\149\184\229\189\162\231\155\174\230\160\135\229\173\151\230\174\181\229\191\133\233\161\187\230\139\146\231\187\157")
    Match3Harness.Eq(type(Reason), "string")
    Match3Harness.Eq(Reason:find(ExpectedReason, 1, true) ~= nil, true, Reason)
    Match3Harness.Eq(Match3Util.Encode(Level), Before, "\229\138\160\232\189\189\230\139\146\231\187\157\228\184\141\229\190\151\228\191\174\230\148\185\229\133\179\229\141\161")
  end
end

function Match3GoalSchemaTests.Run(Catalog)
  local Cases = {
    {
      goal = {
        kind = "AnimalCollect",
        color = 1,
        count = 8
      },
      event = {
        kind = "removed",
        type = "Animal",
        color = 1
      },
      delta = 1
    },
    {
      goal = {
        kind = "EntityClear",
        type = "Animal",
        count = 8
      },
      event = {
        kind = "removed",
        type = "Animal",
        color = 2
      },
      delta = 1
    },
    {
      goal = {
        kind = "LayerClear",
        type = "Ice",
        count = 8
      },
      event = {
        kind = "damaged",
        type = "Ice",
        amount = 2
      },
      delta = 2
    },
    {
      goal = {
        kind = "ExitCollect",
        type = "Pod",
        count = 8
      },
      event = {kind = "collected", type = "Pod"},
      delta = 1
    },
    {
      goal = {
        kind = "Rescue",
        type = "SeaBear",
        count = 8
      },
      event = {kind = "rescued", type = "SeaBear"},
      delta = 1
    },
    {
      goal = {kind = "Score", count = 8},
      event = {kind = "score", amount = 3},
      delta = 3
    },
    {
      goal = {kind = "DigDepth", count = 8},
      event = {
        kind = "digAdvanced",
        amount = 2
      },
      delta = 2
    },
    {
      goal = {
        kind = "QuotaCollect",
        quotaId = "Dog",
        count = 8
      },
      event = {
        kind = "quotaCollected",
        quotaId = "Dog",
        amount = 2
      },
      delta = 2
    }
  }
  for _, Case in ipairs(Cases) do
    local Level = LevelFor(Case.goal)
    Match3Harness.Eq(Match3LevelValidator.Check(Level, Catalog), true)
    local Session = Match3Session.New(Level, Catalog)
    Match3Harness.Eq(Session.board.goals[1].progress, 0)
    Match3GoalTracker.Emit(Session.board, Catalog, Match3Util.Copy(Case.event))
    Match3Harness.Eq(Session.board.goals[1].progress, Case.delta, Case.goal.kind .. "\231\156\159\229\174\158\228\186\139\228\187\182\230\182\136\232\180\185")
    Match3GoalTracker.Emit(Session.board, Catalog, {
      kind = "unrelated",
      type = "Animal",
      amount = 9
    })
    Match3Harness.Eq(Session.board.goals[1].progress, Case.delta, "\230\151\160\229\133\179\228\186\139\228\187\182\228\184\141\229\190\151\230\183\183\232\174\161")
    if not (Catalog.Get("Goals", Case.goal.kind).configFields or {}).color then
      for _, Color in ipairs({1, false}) do
        local Invalid = Match3Util.Copy(Level)
        Invalid.goals[1].color = Color
        Rejects(Invalid, Catalog, Case.goal.kind .. ".color")
      end
    end
    local RequiredType = Catalog.Get("Goals", Case.goal.kind).requiresType
    if RequiredType then
      local Missing = Match3Util.Copy(Level)
      Missing.goals[1].type = nil
      Rejects(Missing, Catalog, "\231\155\174\230\160\135\231\188\186\229\176\145\229\174\158\228\189\147\231\177\187\229\158\139")
      for _, InvalidType in ipairs({
        false,
        1,
        "",
        {}
      }) do
        local Invalid = Match3Util.Copy(Level)
        Invalid.goals[1].type = InvalidType
        Rejects(Invalid, Catalog, "\231\155\174\230\160\135\229\174\158\228\189\147\231\177\187\229\158\139\229\191\133\233\161\187\228\184\186\233\157\158\231\169\186\229\173\151\231\172\166\228\184\178")
      end
    else
      for _, InvalidType in ipairs({"Animal", false}) do
        local Invalid = Match3Util.Copy(Level)
        Invalid.goals[1].type = InvalidType
        Rejects(Invalid, Catalog, Case.goal.kind .. ".type")
      end
    end
  end
  for _, Color in ipairs({
    false,
    true,
    0,
    7,
    1.5,
    "1",
    {}
  }) do
    Rejects(LevelFor({
      kind = "AnimalCollect",
      count = 8,
      color = Color
    }), Catalog, "\231\155\174\230\160\135\233\162\156\232\137\178\230\151\160\230\149\136")
  end
  for Color = 1, 6 do
    local Session = Match3Session.New(LevelFor({
      kind = "AnimalCollect",
      count = 8,
      color = Color
    }), Catalog)
    Match3GoalTracker.Emit(Session.board, Catalog, {
      kind = "removed",
      type = "Animal",
      color = Color % 6 + 1
    })
    Match3Harness.Eq(Session.board.goals[1].progress, 0, "\229\138\168\231\137\169\231\155\174\230\160\135\229\191\133\233\161\187\229\174\158\233\153\133\231\173\155\232\137\178")
    Match3GoalTracker.Emit(Session.board, Catalog, {
      kind = "removed",
      type = "Animal",
      color = Color
    })
    Match3Harness.Eq(Session.board.goals[1].progress, 1)
  end
  local Malformed = LevelFor({kind = "Score", count = 8})
  for _, Goal in ipairs({
    false,
    1,
    "Score",
    {},
    {kind = false, count = 8},
    {kind = "", count = 8}
  }) do
    Malformed.goals = {Goal}
    Rejects(Malformed, Catalog, "\231\155\174\230\160\135\229\191\133\233\161\187\228\184\186\229\144\171\230\156\137\230\149\136kind\231\154\132\232\161\168")
  end
  for _, Goals in ipairs({
    {
      {kind = "Score", count = 8},
      hidden = {kind = "Score", count = 9}
    },
    {
      [1] = {kind = "Score", count = 8},
      [3] = {kind = "Score", count = 9}
    },
    {
      [1] = {kind = "Score", count = 8},
      [1.5] = {kind = "Score", count = 9}
    },
    {
      [0] = {kind = "Score", count = 8},
      [1] = {kind = "Score", count = 9}
    }
  }) do
    Malformed.goals = Goals
    Rejects(Malformed, Catalog, "\231\155\174\230\160\135\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132")
  end
  local Level = Match3Harness.Board(2, 3, {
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
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(3)
    }
  }).level
  Level.items = {}
  Level.goals = {
    {
      kind = "AnimalCollect",
      color = 1,
      count = 99
    },
    {
      kind = "AnimalCollect",
      color = 2,
      count = 99
    },
    {
      kind = "AnimalCollect",
      count = 99
    }
  }
  local Before = Match3Util.Encode(Level)
  local Session = Match3Session.New(Level, Catalog)
  local Result = Session:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  Match3Harness.Eq(Result.ok, true)
  Match3Harness.Eq(Session.board.goals[1].progress, 3)
  Match3Harness.Eq(Session.board.goals[2].progress, 0)
  Match3Harness.Eq(Session.board.goals[3].progress, 3)
  local Replayed = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
  Match3Harness.Eq(Replayed:Snapshot(), Session:Snapshot(), "\231\156\159\229\174\158\228\186\164\230\141\162\228\184\142\230\150\176\228\188\154\232\175\157\233\135\141\230\188\148\231\187\159\232\174\161\228\184\128\232\135\180")
  Match3Harness.Eq(Match3Util.Encode(Level), Before, "\230\173\163\229\144\145\229\138\160\232\189\189\228\185\159\228\184\141\228\191\174\230\148\185\232\167\132\230\160\188")
end

return Match3Failure.Expose(Match3GoalSchemaTests)
