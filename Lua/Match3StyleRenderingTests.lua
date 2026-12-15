local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3MaterialTimeline = require(Match3ModulePath .. "Presentation/Match3MaterialTimeline")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3StyleRenderingTests = {}

local function ExpectError(Overrides, Fragment)
  local bSuccess, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {ProfileId = "StyleDemo", LevelOverrides = Overrides})
  if bSuccess or not tostring(Reason):find(Fragment, 1, true) then
    return Match3Failure.Reject(tostring(Reason))
  end
end

function Match3StyleRenderingTests.Run(Catalog)
  local ScreenConfig = Match3ConfigLoader.Load({ProfileId = "ScreenDemo"})
  if ScreenConfig.Effects.ColumnClear.Layer ~= "ScreenEffects" or ScreenConfig.Effects.BombExplosion.DecorativeScale ~= 1.2 then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Config = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  local Blue = Match3StyleResolver.Build({
    Entity = {
      id = 1,
      type = "Animal",
      color = 1
    },
    Row = 1,
    Column = 1,
    Slot = "content"
  }, Config, 1)
  if Blue.renderer ~= "UMG" or 128 ~= Blue.widget.maxConcurrent or Blue.widget.animation ~= "" then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Green = Match3StyleResolver.Build({
    Entity = {
      id = 2,
      type = "Animal",
      color = 2
    },
    Row = 1,
    Column = 2,
    Slot = "content"
  }, Config, 2)
  if Green.renderer ~= "Material" or 1 ~= Green.material.Scalars.GemBrightness then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LayerConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      ObstacleStyles = {
        ["Obstacle.Snow"] = {
          Layers = {
            {
              Label = "\229\137\165\229\177\130",
              Opacity = 0.8,
              ResourceId = "Match3.Sprite.Technical",
              Tint = {
                1,
                0.5,
                0.2,
                1
              },
              SizeCells = {0.7, 0.8},
              OffsetCells = {0.15, 0.1}
            },
            {Label = "\229\174\140\230\149\180", Opacity = 1}
          }
        }
      }
    }
  })
  local SnowState = {
    Entity = {
      id = 3,
      type = "Snow",
      hp = 1
    },
    Row = 2,
    Column = 2,
    Slot = "content"
  }
  local Snow = Match3StyleResolver.Build(SnowState, LayerConfig, 3)
  if "\229\137\165\229\177\130" ~= Snow.label or 0.7 ~= Snow.size[1] or Snow.color[4] ~= 0.8 then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Snow.position[1] ~= 1.15 or Snow.color[2] ~= 0.5 then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  SnowState.Entity.hp = 2
  local FullSnow = Match3StyleResolver.Build(SnowState, LayerConfig, 4)
  if "\229\174\140\230\149\180" ~= FullSnow.label or FullSnow.size[1] == Snow.size[1] then
    return Match3Failure.Reject("\230\156\170\232\166\134\231\155\150\229\173\151\230\174\181\229\186\148\228\189\191\231\148\168\229\159\186\231\161\128\230\160\183\229\188\143")
  end
  local Prepared = Match3StyleResolver.BuildPreparationStyles(LayerConfig)
  if Prepared["Obstacle.Snow.Layer1"].Tint[4] ~= Snow.color[4] then
    return Match3Failure.Reject("\230\137\128\230\156\137\229\177\130\229\157\135\231\186\179\229\133\165\229\142\159\231\148\159\232\181\132\230\186\144/\229\143\130\230\149\176\230\160\161\233\170\140")
  end
  ExpectError({
    ObstacleStyles = {
      ["Obstacle.Snow"] = {
        Layers = {
          {
            Label = "\233\148\153\232\175\175\229\177\130",
            Opacity = 1,
            ResourceId = "MissingLayerTexture"
          }
        }
      }
    }
  }, "Layers[1].ResourceId")
  local Packet = {
    tracks = {}
  }
  Match3MaterialTimeline.Append(Packet, Green, "Hit", 0.5, 0.08)
  if 2 ~= #Packet.tracks then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Packet.tracks[1].channel ~= "materialScalar" or "GemBrightness" ~= Packet.tracks[1].parameter then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Packet.tracks[2].channel ~= "materialVector" or Packet.tracks[2].parameter ~= "GemTint" then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0.08 ~= Packet.tracks[1].duration or 0.5 ~= Packet.tracks[2].delay then
    return Match3Failure.Reject("\228\184\141\229\187\182\233\149\191\230\137\128\229\177\158\229\159\186\231\161\128\229\138\168\228\189\156")
  end
  local First = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  local Second = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  local Before = First:Snapshot()
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  }
  local Result, OtherResult = First:Command(Command), Second:Command(Command)
  if not Result.ok or not OtherResult.ok then
    return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Plan = Match3PresentationPlan.Build(First.board, Before, Result.trace, Config, "styles", 1)
  local MaterialTrackCount = 0
  for _, Track in ipairs(Plan.tracks) do
    if Track.channel == "materialScalar" or Track.channel == "materialVector" then
      MaterialTrackCount = MaterialTrackCount + 1
      local Node = Plan.nodes[Track.id]
      if not (Node.renderer == "Material" and Track.delay >= Node.birth) or not (Track.delay + Track.duration <= Node.death) then
        return Match3Failure.Reject("Tests/Match3StyleRenderingTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (MaterialTrackCount > 0) then
    return Match3Failure.Reject("\231\156\159\229\174\158\229\135\186\231\148\159/\230\182\136\233\153\164\232\191\135\231\168\139\229\191\133\233\161\187\229\184\166\230\157\144\232\180\168\232\189\168\233\129\147")
  end
  if Match3Util.Encode(First.board) ~= Match3Util.Encode(Second.board) then
    return Match3Failure.Reject("\230\141\162\232\130\164\231\188\150\230\142\146\228\184\141\232\131\189\228\191\174\230\148\185\230\157\131\229\168\129\231\142\169\230\179\149")
  end
  local Snapshot = Match3PresentationPlan.Build(First.board, nil, nil, Config, "styles", 1)
  if 0 ~= #Snapshot.tracks or 0 ~= Snapshot.duration then
    return Match3Failure.Reject("\229\191\171\231\133\167\228\184\141\233\135\141\230\150\176\230\146\173\230\148\190\229\135\186\231\148\159\229\138\168\231\148\187")
  end
  ExpectError({
    GemStyles = {
      ["Gem.Blue"] = {
        Renderer = "Sprite",
        ResourceId = "Match3.Sprite.Technical"
      }
    }
  }, "Widget")
  ExpectError({
    GemStyles = {
      ["Gem.Blue"] = {
        Widget = {PoolPrewarm = 100, MaxConcurrent = 64}
      }
    }
  }, "\230\177\160\229\143\130\230\149\176")
  ExpectError({
    GemStyles = {
      ["Gem.Green"] = {
        Material = {
          ScalarTracks = {
            {
              Parameter = "GemOpacity",
              Trigger = "Clear",
              From = 1,
              To = 0,
              DurationSeconds = 0.1,
              Curve = "Linear"
            },
            {
              Parameter = "GemOpacity",
              Trigger = "Clear",
              From = 1,
              To = 0,
              DurationSeconds = 0.2,
              Curve = "Linear"
            }
          }
        }
      }
    }
  }, "\233\135\141\229\164\141\229\143\130\230\149\176\232\189\168\233\129\147")
end

return Match3Failure.Expose(Match3StyleRenderingTests)
