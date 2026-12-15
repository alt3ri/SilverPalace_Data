local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
if not _SP then
  require(Match3ModulePath .. "Tests/Match3OfflineLogger").Install()
end
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3CoreTests = require(Match3ModulePath .. "Tests/Match3CoreTests")
local Match3Runner = {}

function Match3Runner.Run(Filter)
  local Report = {
    passed = 0,
    failed = 0,
    cases = {}
  }
  
  local function Run(Id, Callback)
    local bSuccess, Reason = Match3Failure.TryWithReason(function()
      Callback(Match3Catalog)
    end, debug.traceback)
    Report.cases[#Report.cases + 1] = {
      id = Id,
      ok = bSuccess,
      reason = not bSuccess and Reason or nil
    }
    if bSuccess then
      Report.passed = Report.passed + 1
    else
      Report.failed = Report.failed + 1
    end
  end
  
  if not Filter or "FailureHandling" == Filter then
    Run("FailureHandling", require(Match3ModulePath .. "Tests/Match3FailureTests").Run)
  end
  if not Filter or "Core" == Filter then
    Run("Core", Match3CoreTests.Run)
  end
  if not Filter or "Integration" == Filter then
    Run("Integration", require(Match3ModulePath .. "Tests/Match3IntegrationTests"))
  end
  if not Filter or "Configuration" == Filter then
    Run("Configuration", require(Match3ModulePath .. "Tests/Match3ConfigurationTests").Run)
  end
  if not Filter or "PlannerConfiguration" == Filter then
    Run("PlannerConfiguration", require(Match3ModulePath .. "Tests/Match3PlannerConfigTests").Run)
  end
  if not Filter or "AudioPlayback" == Filter then
    Run("AudioPlayback", require(Match3ModulePath .. "Tests/Match3AudioPlaybackTests").Run)
  end
  if not Filter or "HUDGraphics" == Filter then
    Run("HUDGraphics", require(Match3ModulePath .. "Tests/Match3HUDGraphicPresentationTests").Run)
  end
  if not Filter or "AssetHandoff" == Filter then
    Run("AssetHandoff", require(Match3ModulePath .. "Tests/Match3AssetHandoffTests").Run)
  end
  if not Filter or "BirdFlightPresentation" == Filter then
    Run("BirdFlightPresentation", require(Match3ModulePath .. "Tests/Match3BirdFlightPresentationTests").Run)
  end
  if not Filter or "BigEyeMonsterFlightPresentation" == Filter then
    Run("BigEyeMonsterFlightPresentation", require(Match3ModulePath .. "Tests/Match3BigEyeMonsterFlightPresentationTests").Run)
  end
  if not Filter or "ProducedEntity" == Filter then
    Run("ProducedEntity", require(Match3ModulePath .. "Tests/Match3ProducedEntityTests").Run)
  end
  if not Filter or "SharedProductionLifecycle" == Filter then
    Run("SharedProductionLifecycle", require(Match3ModulePath .. "Tests/Match3SharedProductionLifecycleTests").Run)
  end
  if not Filter or "InitialHost" == Filter then
    Run("InitialHost", require(Match3ModulePath .. "Tests/Match3InitialHostTests").Run)
  end
  if not Filter or "DigMode" == Filter then
    Run("DigMode", require(Match3ModulePath .. "Tests/Match3DigModeTests").Run)
  end
  if not Filter or "DigFootprint" == Filter then
    Run("DigFootprint", require(Match3ModulePath .. "Tests/Match3DigFootprintTests").Run)
  end
  if not Filter or "DigRoute" == Filter then
    Run("DigRoute", require(Match3ModulePath .. "Tests/Match3DigRouteTests").Run)
  end
  if not Filter or "DigEdge" == Filter then
    Run("DigEdge", require(Match3ModulePath .. "Tests/Match3DigEdgeTests").Run)
  end
  if not Filter or "DigInitialization" == Filter then
    Run("DigInitialization", require(Match3ModulePath .. "Tests/Match3DigInitializationTests").Run)
  end
  if not Filter or "DigDirectionalCover" == Filter then
    Run("DigDirectionalCover", require(Match3ModulePath .. "Tests/Match3DigDirectionalCoverTests").Run)
  end
  if not Filter or "DigInitialSpecial" == Filter then
    Run("DigInitialSpecial", require(Match3ModulePath .. "Tests/Match3DigInitialSpecialTests").Run)
  end
  if not Filter or "ResolveTrace" == Filter then
    Run("ResolveTrace", require(Match3ModulePath .. "Tests/Match3ResolveTraceTests").Run)
  end
  if not Filter or "PresentationTimeline" == Filter then
    Run("PresentationTimeline", require(Match3ModulePath .. "Tests/Match3PresentationTimelineTests").Run)
  end
  if not Filter or "ActionEffectPresentation" == Filter then
    Run("ActionEffectPresentation", require(Match3ModulePath .. "Tests/Match3ActionEffectPresentationTests").Run)
  end
  if not Filter or "HUDPresentation" == Filter then
    Run("HUDPresentation", require(Match3ModulePath .. "Tests/Match3HUDPresentationTests").Run)
  end
  if not Filter or "InventoryPresentation" == Filter then
    Run("InventoryPresentation", require(Match3ModulePath .. "Tests/Match3InventoryPresentationTests").Run)
  end
  if not Filter or "GoalCollectionPresentation" == Filter then
    Run("GoalCollectionPresentation", require(Match3ModulePath .. "Tests/Match3GoalCollectionPresentationTests").Run)
  end
  if not Filter or "ObstacleGuide" == Filter then
    Run("ObstacleGuide", require(Match3ModulePath .. "Tests/Match3ObstacleGuideTests").Run)
  end
  if not Filter or "ResultPresentation" == Filter then
    Run("ResultPresentation", require(Match3ModulePath .. "Tests/Match3ResultPresentationTests").Run)
  end
  if not Filter or "GravityPresentation" == Filter then
    Run("GravityPresentation", require(Match3ModulePath .. "Tests/Match3GravityPresentationTests").Run)
  end
  if not Filter or "DocumentedDemo" == Filter then
    Run("DocumentedDemo", require(Match3ModulePath .. "Tests/Match3DocumentedDemoTests").Run)
  end
  if not Filter or "PlayableLevels" == Filter then
    Run("PlayableLevels", require(Match3ModulePath .. "Tests/Match3PlayableLevelTests").Run)
  end
  if not Filter or "BasicObstacleDelivery" == Filter then
    Run("BasicObstacleDelivery", require(Match3ModulePath .. "Tests/Match3BasicObstacleDeliveryTests").Run)
  end
  if not Filter or "RoostPresentation" == Filter then
    Run("RoostPresentation", require(Match3ModulePath .. "Tests/Match3RoostPresentationTests").Run)
  end
  if not Filter or "RoostFlightPresentation" == Filter then
    Run("RoostFlightPresentation", require(Match3ModulePath .. "Tests/Match3RoostFlightPresentationTests").Run)
  end
  if not Filter or "VenomSpreadPresentation" == Filter then
    Run("VenomSpreadPresentation", require(Match3ModulePath .. "Tests/Match3VenomSpreadPresentationTests").Run)
  end
  if not Filter or "OctopusLifecycle" == Filter then
    Run("OctopusLifecycle", require(Match3ModulePath .. "Tests/Match3OctopusLifecycleTests").Run)
  end
  if not Filter or "ThrowPriorityLifecycle" == Filter then
    Run("ThrowPriorityLifecycle", require(Match3ModulePath .. "Tests/Match3ThrowPriorityLifecycleTests").Run)
  end
  if not Filter or "AttackRestrictionLifecycle" == Filter then
    Run("AttackRestrictionLifecycle", require(Match3ModulePath .. "Tests/Match3AttackRestrictionLifecycleTests").Run)
  end
  if not Filter or "HoneyScatterFlight" == Filter then
    Run("HoneyScatterFlight", require(Match3ModulePath .. "Tests/Match3HoneyScatterFlightTests").Run)
  end
  if not Filter or "HoneyLifecycle" == Filter then
    Run("HoneyLifecycle", require(Match3ModulePath .. "Tests/Match3HoneyLifecycleTests").Run)
  end
  if not Filter or "GemFeedbackPresentation" == Filter then
    Run("GemFeedbackPresentation", require(Match3ModulePath .. "Tests/Match3GemFeedbackPresentationTests").Run)
  end
  if not Filter or "MechanismPresentation" == Filter then
    Run("MechanismPresentation", require(Match3ModulePath .. "Tests/Match3MechanismPresentationTests").Run)
  end
  if not Filter or "ShowcaseCoverage" == Filter then
    Run("ShowcaseCoverage", require(Match3ModulePath .. "Tests/Match3ShowcaseCoverageTests").Run)
  end
  if not Filter or "StyleRendering" == Filter then
    Run("StyleRendering", require(Match3ModulePath .. "Tests/Match3StyleRenderingTests").Run)
  end
  if not Filter or "NodeLabelPresentation" == Filter then
    Run("NodeLabelPresentation", require(Match3ModulePath .. "Tests/Match3NodeLabelPresentationTests").Run)
  end
  if not Filter or "PlaybackControl" == Filter then
    Run("PlaybackControl", require(Match3ModulePath .. "Tests/Match3PlaybackControlTests").Run)
  end
  if not Filter or "VisualState" == Filter then
    Run("VisualState", require(Match3ModulePath .. "Tests/Match3VisualStateTests").Run)
  end
  if not Filter or "TargetAttackPresentation" == Filter then
    Run("TargetAttackPresentation", require(Match3ModulePath .. "Tests/Match3TargetAttackPresentationTests").Run)
  end
  if not Filter or "AttackFlightPresentation" == Filter then
    Run("AttackFlightPresentation", require(Match3ModulePath .. "Tests/Match3AttackFlightPresentationTests").Run)
  end
  if not Filter or "EntityFeedbackPresentation" == Filter then
    Run("EntityFeedbackPresentation", require(Match3ModulePath .. "Tests/Match3EntityFeedbackPresentationTests").Run)
  end
  if not Filter or "TurnLifecycle" == Filter then
    Run("TurnLifecycle", require(Match3ModulePath .. "Tests/Match3TurnLifecycleTests").Run)
  end
  if not Filter or "RewardProduction" == Filter then
    Run("RewardProduction", require(Match3ModulePath .. "Tests/Match3RewardProductionTests").Run)
  end
  if not Filter or "MobileCoverLifecycle" == Filter then
    Run("MobileCoverLifecycle", require(Match3ModulePath .. "Tests/Match3MobileCoverLifecycleTests").Run)
  end
  if not Filter or "FootprintLifecycle" == Filter then
    Run("FootprintLifecycle", require(Match3ModulePath .. "Tests/Match3FootprintLifecycleTests").Run)
  end
  if not Filter or "CupboardLifecycle" == Filter then
    Run("CupboardLifecycle", require(Match3ModulePath .. "Tests/Match3CupboardLifecycleTests").Run)
  end
  if not Filter or "CupboardDogQuota" == Filter then
    Run("CupboardDogQuota", require(Match3ModulePath .. "Tests/Match3CupboardDogQuotaTests").Run)
  end
  if not Filter or "MagicStoneLifecycle" == Filter then
    Run("MagicStoneLifecycle", require(Match3ModulePath .. "Tests/Match3MagicStoneLifecycleTests").Run)
  end
  if not Filter or "MagicStoneFlightPresentation" == Filter then
    Run("MagicStoneFlightPresentation", require(Match3ModulePath .. "Tests/Match3MagicStoneFlightPresentationTests").Run)
  end
  if not Filter or "BigEyeMonsterLifecycle" == Filter then
    Run("BigEyeMonsterLifecycle", require(Match3ModulePath .. "Tests/Match3BigEyeMonsterLifecycleTests").Run)
  end
  if not Filter or "MimosaLifecycle" == Filter then
    Run("MimosaLifecycle", require(Match3ModulePath .. "Tests/Match3MimosaLifecycleTests").Run)
  end
  if not Filter or "SnowMonsterLifecycle" == Filter then
    Run("SnowMonsterLifecycle", require(Match3ModulePath .. "Tests/Match3SnowMonsterLifecycleTests").Run)
  end
  if not Filter or "RouteTopology" == Filter then
    Run("RouteTopology", require(Match3ModulePath .. "Tests/Match3RouteTopologyTests").Run)
  end
  if not Filter or "EdgeObstacleLifecycle" == Filter then
    Run("EdgeObstacleLifecycle", require(Match3ModulePath .. "Tests/Match3EdgeObstacleLifecycleTests").Run)
  end
  if not Filter or "MusicBoxLifecycle" == Filter then
    Run("MusicBoxLifecycle", require(Match3ModulePath .. "Tests/Match3MusicBoxLifecycleTests").Run)
  end
  if not Filter or "RouteQueueLifecycle" == Filter then
    Run("RouteQueueLifecycle", require(Match3ModulePath .. "Tests/Match3RouteQueueLifecycleTests").Run)
  end
  if not Filter or "SunFlaskLifecycle" == Filter then
    Run("SunFlaskLifecycle", require(Match3ModulePath .. "Tests/Match3SunFlaskLifecycleTests").Run)
  end
  if not Filter or "RouteMotionLifecycle" == Filter then
    Run("RouteMotionLifecycle", require(Match3ModulePath .. "Tests/Match3RouteMotionLifecycleTests").Run)
  end
  if not Filter or "InitializationLifecycle" == Filter then
    Run("InitializationLifecycle", require(Match3ModulePath .. "Tests/Match3InitializationLifecycleTests").Run)
  end
  if not Filter or "FiniteSequenceProduction" == Filter then
    Run("FiniteSequenceProduction", require(Match3ModulePath .. "Tests/Match3FiniteSequenceProductionTests").Run)
  end
  for _, Entry in ipairs(Match3Catalog.List()) do
    local Key = Entry.category .. "/" .. Entry.id
    if not Filter or Filter == Key then
      Run(Key, require(Entry.test))
    end
  end
  return Report
end

function Match3Runner.Stress(Count, Progress)
  return Match3CoreTests.Stress(Match3Catalog, Count, Progress)
end

return Match3Failure.Expose(Match3Runner)
