local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3HUDGraphicPresentation = require(Match3ModulePath .. "Presentation/Match3HUDGraphicPresentation")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3HUDGraphicPresentationTests = {}

local function Near(Actual, Expected)
  if not (math.abs(Actual - Expected) < 1.0E-6) then
    return Match3Failure.Reject(tostring(Actual) .. " != " .. tostring(Expected))
  end
end

function Match3HUDGraphicPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      HUD = {ScoreCountDurationSeconds = 1}
    }
  })
  local Goals = {
    {
      definition = {
        kind = "AnimalCollect",
        color = 1,
        count = 2
      },
      progress = 0
    },
    {
      definition = {
        kind = "EntityClear",
        type = "Snow",
        count = 1
      },
      progress = 0
    },
    {
      definition = {kind = "Score", count = 300},
      progress = 0
    }
  }
  local Board = {
    score = 300,
    moves = 3,
    status = "playing",
    goals = Match3Util.Copy(Goals),
    level = {
      stars = {
        50,
        150,
        250
      }
    }
  }
  local Packet = {
    duration = 0.5,
    initialHUD = {
      Score = 0,
      Moves = 4,
      Goals = Goals
    },
    markers = {
      {
        time = 0,
        hud = {Score = 300, Moves = 3}
      },
      {
        time = 0.7,
        goalProgress = {index = 1, delta = 1}
      },
      {
        time = 0.9,
        goalProgress = {index = 1, delta = 1}
      },
      {
        time = 0.6,
        goalProgress = {index = 2, delta = 1}
      }
    }
  }
  Match3HUDPresentation.Append(Packet, Board, Config)
  local BeforeText = Match3Util.Encode(Packet.textTracks)
  Match3HUDGraphicPresentation.Append(Packet, Board, Config)
  if 9 ~= #Packet.imageTargets or BeforeText ~= Match3Util.Encode(Packet.textTracks) then
    return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.1", "color", 0.16)[4], 0)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.1", "color", 0.17)[4], 1)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.2", "color", 0.49)[4], 0)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.2", "color", 0.5)[4], 1)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.3", "color", 0.83)[4], 0)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.3", "color", 0.84)[4], 1)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.GoalIcon.1", "scale", 0.899)[1], 1)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.GoalIcon.1", "scale", 1.01)[1], Config.HUDGraphics.GoalPulseScale)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.GoalIcon.2", "scale", 0.71)[1], Config.HUDGraphics.GoalPulseScale)
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.StarLit.1", "color", 0.1)[4], 0)
  for _, Target in ipairs(Packet.imageTargets) do
    Near(Match3HUDGraphicPresentation.Sample(Packet, Target.id, "scale", Packet.duration)[1], 1)
  end
  Near(Match3HUDGraphicPresentation.Sample(Packet, "HUD.GoalIcon.1", "scale", 0.8)[1], 1)
  local SnapshotBoard = {
    score = 49,
    moves = 5,
    status = "playing",
    level = {
      stars = {
        50,
        150,
        250
      }
    },
    goals = {
      {
        definition = {
          kind = "EntityClear",
          type = "Snow",
          count = 1
        },
        progress = 1
      }
    }
  }
  local InitialPacket = {
    duration = 0,
    markers = {}
  }
  Match3HUDPresentation.Append(InitialPacket, SnapshotBoard, Config)
  Match3HUDGraphicPresentation.Append(InitialPacket, SnapshotBoard, Config)
  if 0 ~= #InitialPacket.imageTracks or 0 ~= InitialPacket.duration then
    return Match3Failure.Reject("\229\191\171\231\133\167\228\184\141\233\135\141\230\146\173\229\183\178\229\174\140\230\136\144\231\155\174\230\160\135")
  end
  for StarIndex = 1, 3 do
    Near(Match3HUDGraphicPresentation.Sample(InitialPacket, "HUD.StarLit." .. StarIndex, "color", 0)[4], 0)
  end
  for GoalIndex = 2, 3 do
    Near(Match3HUDGraphicPresentation.Sample(InitialPacket, "HUD.GoalIcon." .. GoalIndex, "color", 0)[4], 0)
  end
  local Replacement = Match3ConfigLoader.Load({
    LevelOverrides = {
      HUDGraphics = {
        StarLitResourceId = "Match3.Sprite.Technical",
        StarLitTint = {
          0.2,
          1,
          0.6,
          1
        },
        EntityIcons = {
          Snow = {
            ResourceId = "Match3.Style.GemMaterial",
            Tint = {
              0.4,
              0.5,
              1,
              1
            }
          }
        }
      }
    }
  })
  local ReplacementPacket = {
    duration = 0,
    markers = {}
  }
  Match3HUDPresentation.Append(ReplacementPacket, SnapshotBoard, Replacement)
  Match3HUDGraphicPresentation.Append(ReplacementPacket, SnapshotBoard, Replacement)
  if "Match3.Style.GemMaterial" ~= ReplacementPacket.imageTargets[1].resource then
    return Match3Failure.Reject("UI\230\157\144\232\180\168\229\155\190\230\160\135\229\191\133\233\161\187\231\156\159\230\173\163\232\191\155\229\133\165\229\141\143\232\174\174")
  end
  if "Match3.Sprite.Technical" ~= ReplacementPacket.imageTargets[5].resource then
    return Match3Failure.Reject("\229\143\170\230\148\185\233\133\141\231\189\174\229\141\179\229\143\175\230\155\191\230\141\162\228\186\174\230\152\159\232\181\132\230\186\144")
  end
  for ColorIndex = 1, 6 do
    if Match3HUDGraphicPresentation.ResolveGoalIcon({
      kind = "AnimalCollect",
      color = ColorIndex
    }, Config) ~= Config.HUDGraphics.ColorIcons[tostring(ColorIndex)] then
      return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3HUDGraphicPresentation.ResolveGoalIcon({
    kind = "EntityClear",
    type = "Snow"
  }, Config) ~= Config.HUDGraphics.EntityIcons.Snow then
    return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3HUDGraphicPresentation.ResolveGoalIcon({
    kind = "EntityClear",
    type = "Cage"
  }, Config) ~= Config.HUDGraphics.KindIcons.EntityClear then
    return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Override in ipairs({
    {GoalPulseScale = 5},
    {StarPulseDurationSeconds = -1},
    {Typo = true},
    {
      GoalWidgetNames = {
        "Image_Repeat",
        "Image_Repeat",
        "Image_Other"
      }
    },
    {
      StarLitResourceId = "Match3.Style.GemWidget"
    },
    {
      StarLitResourceId = "NotRegistered"
    },
    {
      EntityIcons = {
        Typo = {
          ResourceId = "Match3.Sprite.Technical",
          Tint = {
            1,
            1,
            1,
            1
          }
        }
      }
    },
    {
      ColorIcons = {
        ["7"] = {
          ResourceId = "Match3.Sprite.Technical",
          Tint = {
            1,
            1,
            1,
            1
          }
        }
      }
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {HUDGraphics = Override}
    }) then
      return Match3Failure.Reject("\233\148\153\232\175\175\229\155\190\230\160\135\233\133\141\231\189\174\228\184\141\232\131\189\233\157\153\233\187\152\233\128\154\232\191\135")
    end
  end
  local Session = Match3Session.New(Match3LevelRepository.Load("ResultLoseDemo"), Catalog)
  local Previous = Session:Snapshot()
  local Result = Session:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Config, "GraphicTest", 1)
  for _, Track in ipairs(Plan.imageTracks) do
    if not (Plan.duration + 1.0E-6 >= Track.delay + Track.duration + Config.HUD.ResultDelaySeconds) then
      return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Snapshot = Match3PresentationPlan.Build(Session.board, nil, nil, Config, "GraphicTest", 2)
  if 0 ~= Snapshot.duration or 0 ~= #Snapshot.imageTracks then
    return Match3Failure.Reject("\231\187\136\229\177\128\229\191\171\231\133\167\228\184\141\232\131\189\229\134\141\230\146\173\228\184\128\230\172\161\228\186\174\230\152\159")
  end
  local Disabled = Match3ConfigLoader.Load({
    LevelOverrides = {
      HUDGraphics = {bEnabled = false}
    }
  })
  local DisabledPlan = Match3PresentationPlan.Build(Session.board, Previous, Result.trace, Disabled, "Disabled", 1)
  if 0 ~= #DisabledPlan.imageTracks or 9 ~= #DisabledPlan.imageTargets then
    return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Target in ipairs(DisabledPlan.imageTargets) do
    if 0 ~= Target.color[4] then
      return Match3Failure.Reject("Tests/Match3HUDGraphicPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local OldWidget = {}
  
  function OldWidget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      visualStateVersion = 1,
      textPresentationVersion = 1,
      anchorEffectsVersion = 1,
      screenEffects = true
    })
  end
  
  function OldWidget:PrepareResources()
    return true
  end
  
  function OldWidget:GetLastError()
    return ""
  end
  
  function OldWidget:SetVisualStateContext()
    return true
  end
  
  function OldWidget:ApplySnapshot()
    return Match3Failure.Reject("\231\188\186\229\176\145\229\155\190\229\131\143\232\131\189\229\138\155\228\184\141\232\131\189\230\143\144\228\186\164\229\191\171\231\133\167")
  end
  
  local OldAdapter = Match3NativeAdapter.New(OldWidget, "OldGraphics", Config, function()
  end)
  
  function OldWidget:SetInteractionPolicy()
  end
  
  local bAccepted, Error = OldAdapter:Snapshot(Previous)
  if bAccepted or not tostring(Error):find("\229\155\190\229\131\143\232\161\168\231\142\176\229\141\143\232\174\174V1", 1, true) then
    return Match3Failure.Reject("\230\151\167\229\142\159\231\148\159\229\191\133\233\161\187\231\187\153\229\135\186\230\152\142\231\161\174\232\131\189\229\138\155\232\175\138\230\150\173")
  end
  if Authority ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("\229\155\190\230\160\135\227\128\129\229\133\179\233\151\173\229\146\140\229\191\171\231\133\167\228\184\141\229\190\151\230\148\185\229\143\152\232\167\132\229\136\153\230\136\150\233\154\143\230\156\186")
  end
end

return Match3Failure.Expose(Match3HUDGraphicPresentationTests)
