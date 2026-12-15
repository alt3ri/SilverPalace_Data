local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ProducedEntityNativeCase = {}

function Match3ProducedEntityNativeCase.Build(CaseName)
  local Cases = {
    ProducedPaletteSpawn = {Column = 0},
    ProducedPaletteMaterial = {Column = 0},
    ProducedPaletteUMG = {Column = 0},
    ProducedPaletteLineH = {Column = 1, Hits = 1},
    ProducedPaletteLineV = {Column = 3, Hits = 1},
    ProducedPaletteBomb = {Column = 5, Hits = 1},
    ProducedPaletteBird = {Column = 7, Hits = 1},
    ProducedPaletteMissile = {Column = 6, Hits = 3},
    ProducedPaletteBox = {Column = 9, Hits = 3},
    ProducedPaletteWin = {bCompleteGoals = true},
    ProducedPaletteReplacement = {Column = 5, Hits = 1},
    ProducedPaletteNoDecoration = {Column = 5, Hits = 1}
  }
  local Case = Cases[CaseName]
  if not Case then
    return Match3Failure.Reject("\230\156\170\231\159\165\231\148\159\228\186\167\231\137\169\229\142\159\231\148\159\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Session = Match3Session.New(Match3LevelRepository.Load("ProductionPaletteDemo"), Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "RocketH",
    r = 1,
    c = 1
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Produced = Session:Snapshot()
  local Commands = {}
  if Case.bCompleteGoals then
    Commands = {
      {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = 2
      },
      {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = 8
      },
      {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = 8
      },
      {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = 8
      },
      {
        kind = "item",
        item = "RocketV",
        r = 1,
        c = 4
      }
    }
  else
    for _ = 1, Case.Hits or 0 do
      Commands[#Commands + 1] = {
        kind = "item",
        item = "Hammer",
        r = 1,
        c = Case.Column
      }
    end
  end
  for _, Command in ipairs(Commands) do
    Before = Session:Snapshot()
    Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
  end
  local DefaultConfig = Match3ConfigLoader.Load()
  local Overrides = {}
  if "ProducedPaletteMaterial" == CaseName or "ProducedPaletteUMG" == CaseName then
    local StyleConfig = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "ProducedPaletteMaterial" == CaseName and "Material" or "UMG"
    local SourceStyle = StyleConfig.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    Overrides.GemStyles = {}
    for StyleId in pairs(DefaultConfig.GemStyles) do
      Overrides.GemStyles[StyleId] = {
        Renderer = Renderer,
        ResourceId = SourceStyle.ResourceId,
        Widget = Match3Util.Copy(SourceStyle.Widget),
        Material = Match3Util.Copy(SourceStyle.Material)
      }
    end
  elseif "ProducedPaletteReplacement" == CaseName then
    Overrides.Effects = {
      BombExplosion = {
        WidgetResourceId = "Match3.Effect.ColumnClear",
        DurationSeconds = 0.6,
        ImpactNormalizedTime = 0.5
      }
    }
  elseif "ProducedPaletteNoDecoration" == CaseName then
    Overrides.Effects = {}
    for EffectId in pairs(DefaultConfig.Effects) do
      Overrides.Effects[EffectId] = {bEnabled = false}
    end
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  local ProductionStates, ProducedEntities = {}, {}
  for ColumnIndex = 1, 9 do
    ProductionStates[ColumnIndex] = Match3Util.Copy(Produced.production["1," .. ColumnIndex])
    ProducedEntities[ColumnIndex] = Match3Util.Copy(Produced.cells[ColumnIndex].content)
  end
  local Fixture = {
    Resources = Match3Util.Copy({
      Resources = Config.Resources,
      Effects = Config.Effects,
      Input = Config.Input,
      Styles = Match3StyleResolver.BuildPreparationStyles(Config),
      VisualStates = Config.VisualStates,
      VisualStateBindings = Config.VisualStateBindings,
      ConfigDigest = Config.VersionDigest,
      AnchorTemplates = Match3HUDAnchorPreparation.Preparation(Config)
    }),
    Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "NativeCase." .. CaseName, 0),
    Batch = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "NativeCase." .. CaseName, 1),
    ProducedEntityEvidence = {
      commandCount = #Commands + 1,
      producedEntities = ProducedEntities,
      productionStates = ProductionStates,
      goals = Match3Util.Copy(Session.board.goals),
      status = Session.board.status,
      sourceEntityId = Case.Column and Case.Column > 0 and ProducedEntities[Case.Column].id or nil
    }
  }
  return Fixture
end

return Match3Failure.Expose(Match3ProducedEntityNativeCase)
