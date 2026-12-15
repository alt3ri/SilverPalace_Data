local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AssetHandoffScenario = {}
Match3AssetHandoffScenario.CaseNames = {
  "AssetPaletteColors",
  "AssetPaletteDirections",
  "BalloonBlue",
  "BalloonGreen",
  "BalloonBrown",
  "BalloonPurple",
  "BalloonRed",
  "BalloonYellow",
  "BalloonMatch",
  "BalloonLastStep",
  "BalloonPair",
  "BalloonChain",
  "BalloonExpired",
  "BalloonDisabled",
  "BalloonNoDecoration",
  "BalloonUnbound",
  "BalloonReplacement",
  "BalloonMaterial",
  "BalloonUMG"
}

function Match3AssetHandoffScenario.Open(CaseName, Catalog)
  local bKnown = false
  for _, Name in ipairs(Match3AssetHandoffScenario.CaseNames) do
    bKnown = bKnown or Name == CaseName
  end
  if not bKnown then
    return Match3Failure.Reject("\230\156\170\231\159\165\232\181\132\228\186\167\228\186\164\230\142\165\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local bMatching = "BalloonMatch" == CaseName or "BalloonLastStep" == CaseName
  local bTurn = bMatching or "BalloonExpired" == CaseName
  local Level = Match3LevelRepository.Load("AssetPaletteDirections" == CaseName and "DirectionalPaletteDemo" or bTurn and "TurnLifecycleDemo" or "ColorPaletteDemo")
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }
  local Colors = {
    BalloonBlue = 1,
    BalloonGreen = 2,
    BalloonBrown = 3,
    BalloonPurple = 4,
    BalloonRed = 5,
    BalloonYellow = 6
  }
  Command.c = Colors[CaseName] or 1
  if "AssetPaletteColors" == CaseName then
    Command.r, Command.c = 7, 9
  elseif "AssetPaletteDirections" == CaseName then
    Command = {
      kind = "swap",
      r = 9,
      c = 4,
      tr = 8,
      tc = 4
    }
  elseif bTurn then
    Command = {
      kind = "swap",
      r = 1,
      c = 2,
      tr = 2,
      tc = 2
    }
    if bMatching then
      Level.cells[1].content = {
        type = "Balloon",
        color = 1,
        countDownVal = 1
      }
      Level.cells[21].content.countDownVal = 20
    end
    if "BalloonLastStep" == CaseName then
      Level.moves = 1
    end
  elseif "BalloonPair" == CaseName then
    Command.item = "RocketH"
  elseif "BalloonChain" == CaseName then
    Level.cells[7].content = {
      type = "Animal",
      color = 1,
      special = "LineH"
    }
    Command.c = 7
  end
  local Overrides = {}
  if "BalloonDisabled" == CaseName then
    Overrides.Effects = {
      BalloonBurst = {bEnabled = false}
    }
  elseif "BalloonUnbound" == CaseName then
    Overrides.Bindings = {
      EntityFeedbackEffectBindings = {
        Balloon = {ClearEffectId = ""}
      }
    }
  elseif "BalloonReplacement" == CaseName then
    Overrides.Effects = {
      BalloonBurst = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.6,
        ImpactNormalizedTime = 0.5,
        DecorativeScale = 1.3
      }
    }
  elseif "BalloonMaterial" == CaseName or "BalloonUMG" == CaseName then
    local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "BalloonUMG" == CaseName and "UMG" or "Material"
    local SourceStyle = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.ObstacleStyles = {
      ["Obstacle.Balloon.Blue"] = {
        Renderer = Renderer,
        ResourceId = SourceStyle.ResourceId,
        Material = Match3Util.Copy(SourceStyle.Material),
        Widget = Match3Util.Copy(SourceStyle.Widget)
      }
    }
    if "UMG" == Renderer then
      Overrides.ObstacleStyles["Obstacle.Balloon.Blue"].Widget.LabelWidgetName = "Text_Label"
    end
  end
  local Configuration = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  if "BalloonNoDecoration" == CaseName then
    Configuration = Match3Util.Copy(Configuration)
    Configuration.DecorationDensity = 0
  end
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  return Session, Before, Result, Configuration
end

return Match3Failure.Expose(Match3AssetHandoffScenario)
