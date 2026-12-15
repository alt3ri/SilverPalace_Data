local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelIndex = require(Match3ModulePath .. "Data/Match3LevelIndex")
local Match3CampaignIndex = require(Match3ModulePath .. "Data/Match3CampaignIndex")
local Match3LevelRepository = {}
local Entries = {
  {
    Id = "Technical",
    Module = "Data/Match3TechnicalLevel"
  },
  {
    Id = "GemFeedbackDemo",
    Module = "Data/Match3GemFeedbackDemoLevel"
  },
  {
    Id = "SpecialCreationDemo",
    Module = "Data/Match3SpecialCreationDemoLevel"
  },
  {
    Id = "ColumnClearDemo",
    Module = "Data/Match3ColumnClearDemoLevel"
  },
  {
    Id = "BombExplosionDemo",
    Module = "Data/Match3BombExplosionDemoLevel"
  },
  {
    Id = "HUDDemo",
    Module = "Data/Match3HUDDemoLevel"
  },
  {
    Id = "ResultWinDemo",
    Module = "Data/Match3ResultWinDemoLevel"
  },
  {
    Id = "ResultLoseDemo",
    Module = "Data/Match3ResultLoseDemoLevel"
  },
  {
    Id = "SpecialsShowcaseDemo",
    Module = "Data/Match3SpecialsShowcaseDemoLevel"
  },
  {
    Id = "BirdCombosDemo",
    Module = "Data/Match3BirdCombosDemoLevel"
  },
  {
    Id = "ActionItemsDemo",
    Module = "Data/Match3ActionItemsDemoLevel"
  },
  {
    Id = "GravityPortalDemo",
    Module = "Data/Match3GravityPortalDemoLevel"
  },
  {
    Id = "VisualStateDemo",
    Module = "Data/Match3VisualStateDemoLevel"
  },
  {
    Id = "TargetAttackDemo",
    Module = "Data/Match3TargetAttackDemoLevel"
  },
  {
    Id = "EntityFeedbackDemo",
    Module = "Data/Match3EntityFeedbackDemoLevel"
  },
  {
    Id = "BasicObstaclesDemo",
    Module = "Data/Match3BasicObstaclesDemoLevel"
  },
  {
    Id = "RoostDemo",
    Module = "Data/Match3RoostDemoLevel"
  },
  {
    Id = "ThrowPriorityRoostDemo",
    Module = "Data/Match3ThrowPriorityRoostDemoLevel"
  },
  {
    Id = "ThrowPriorityVenomDemo",
    Module = "Data/Match3ThrowPriorityVenomDemoLevel"
  },
  {
    Id = "VenomSourcesDemo",
    Module = "Data/Match3VenomSourcesDemoLevel"
  },
  {
    Id = "OctopusFreezeDemo",
    Module = "Data/Match3OctopusFreezeDemoLevel"
  },
  {
    Id = "DigWindowDemo",
    Module = "Data/Match3DigWindowDemoLevel"
  },
  {
    Id = "DigChainedAdvanceDemo",
    Module = "Data/Match3DigChainedAdvanceDemoLevel"
  },
  {
    Id = "DigFootprintDemo",
    Module = "Data/Match3DigFootprintDemoLevel"
  },
  {
    Id = "DigRouteDemo",
    Module = "Data/Match3DigRouteDemoLevel"
  },
  {
    Id = "DigEdgeDemo",
    Module = "Data/Match3DigEdgeDemoLevel"
  },
  {
    Id = "DigSeaFlagDemo",
    Module = "Data/Match3DigSeaFlagDemoLevel"
  },
  {
    Id = "DigMimosaDemo",
    Module = "Data/Match3DigMimosaDemoLevel"
  },
  {
    Id = "DigInitialSpecialDemo",
    Module = "Data/Match3DigInitialSpecialDemoLevel"
  },
  {
    Id = "InitialHostDemo",
    Module = "Data/Match3InitialHostDemoLevel"
  },
  {
    Id = "FiniteSequenceDemo",
    Module = "Data/Match3FiniteSequenceDemoLevel"
  },
  {
    Id = "ProductionPaletteDemo",
    Module = "Data/Match3ProductionPaletteDemoLevel"
  },
  {
    Id = "SharedProductionDemo",
    Module = "Data/Match3SharedProductionDemoLevel"
  },
  {
    Id = "AttackRestrictionDemo",
    Module = "Data/Match3AttackRestrictionDemoLevel"
  },
  {
    Id = "HoneyInteractionDemo",
    Module = "Data/Match3HoneyInteractionDemoLevel"
  },
  {
    Id = "HoneyProductionDemo",
    Module = "Data/Match3HoneyProductionDemoLevel"
  },
  {
    Id = "ProductionTopologyDemo",
    Module = "Data/Match3ProductionTopologyDemoLevel"
  },
  {
    Id = "TurnLifecycleDemo",
    Module = "Data/Match3TurnLifecycleDemoLevel"
  },
  {
    Id = "ColorPaletteDemo",
    Module = "Data/Match3ColorPaletteDemoLevel"
  },
  {
    Id = "DirectionalPaletteDemo",
    Module = "Data/Match3DirectionalPaletteDemoLevel"
  },
  {
    Id = "RewardProductionDemo",
    Module = "Data/Match3RewardProductionDemoLevel"
  },
  {
    Id = "MobileCoverDemo",
    Module = "Data/Match3MobileCoverDemoLevel"
  },
  {
    Id = "SeaRescueDemo",
    Module = "Data/Match3SeaRescueDemoLevel"
  },
  {
    Id = "SeaSource256",
    Module = "Data/Match3SeaSource256Level"
  },
  {
    Id = "SunFlaskDemo",
    Module = "Data/Match3SunFlaskDemoLevel"
  },
  {
    Id = "CupboardDemo",
    Module = "Data/Match3CupboardDemoLevel"
  },
  {
    Id = "CupboardDogDemo",
    Module = "Data/Match3CupboardDogDemoLevel"
  },
  {
    Id = "MagicStoneDemo",
    Module = "Data/Match3MagicStoneDemoLevel"
  },
  {
    Id = "BigEyeMonsterDemo",
    Module = "Data/Match3BigEyeMonsterDemoLevel"
  },
  {
    Id = "MimosaDemo",
    Module = "Data/Match3MimosaDemoLevel"
  },
  {
    Id = "SnowMonsterDemo",
    Module = "Data/Match3SnowMonsterDemoLevel"
  },
  {
    Id = "SnowMonsterJointDemo",
    Module = "Data/Match3SnowMonsterJointDemoLevel"
  },
  {
    Id = "IcicleDemo",
    Module = "Data/Match3IcicleDemoLevel"
  },
  {
    Id = "MusicBoxDemo",
    Module = "Data/Match3MusicBoxDemoLevel"
  },
  {
    Id = "SnailDemo",
    Module = "Data/Match3SnailDemoLevel"
  },
  {
    Id = "SnailSharedQueueDemo",
    Module = "Data/Match3SnailSharedQueueDemoLevel"
  },
  {
    Id = "SnailProductionDemo",
    Module = "Data/Match3SnailProductionDemoLevel"
  },
  {
    Id = "TransmissionDemo",
    Module = "Data/Match3TransmissionDemoLevel"
  },
  {
    Id = "SeaFlagDemo",
    Module = "Data/Match3SeaFlagDemoLevel"
  },
  {
    Id = "SeaFlagSource272",
    Module = "Data/Match3SeaFlagSource272Level"
  }
}
for _, SourceId in ipairs(Match3LevelIndex) do
  Entries[#Entries + 1] = {
    Id = SourceId,
    JsonPath = "Script/" .. Match3ModulePath .. "Data/Imported/Match3SourceLevel" .. SourceId:sub(7) .. ".json"
  }
end
for _, Entry in ipairs(Entries) do
  Entry.EvidenceClass = "diagnostic"
end
for _, CampaignId in ipairs(Match3CampaignIndex) do
  Entries[#Entries + 1] = {
    Id = CampaignId,
    EvidenceClass = "normal_candidate",
    JsonPath = "Script/" .. Match3ModulePath .. "Data/Campaign/Match3" .. CampaignId .. ".json"
  }
end

function Match3LevelRepository.List()
  return Match3Util.Copy(Entries)
end

function Match3LevelRepository.Load(LevelId, ReadJson)
  for _, Entry in ipairs(Entries) do
    if Entry.Id == LevelId then
      if Entry.Module then
        return Match3Util.Copy(require(Match3ModulePath .. Entry.Module))
      end
      if not ReadJson then
        return Match3Failure.Reject("\230\157\165\230\186\144\229\133\179\229\141\161\231\188\186\229\176\145JSON\229\138\160\232\189\189\229\153\168\239\188\154" .. LevelId)
      end
      local ImportedLevel = ReadJson(Entry.JsonPath)
      if not ImportedLevel then
        return Match3Failure.Reject("\229\133\179\229\141\161\232\181\132\230\186\144\231\188\186\229\164\177\239\188\154" .. LevelId .. " / " .. Entry.JsonPath)
      end
      if Entry.EvidenceClass == "normal_candidate" and (not (ImportedLevel.id == LevelId and ImportedLevel.source) or ImportedLevel.source.kind ~= "normal_campaign_candidate" or type(ImportedLevel.items) ~= "table" or next(ImportedLevel.items) ~= nil) then
        return Match3Failure.Reject("\230\173\163\229\184\184\230\157\165\230\186\144\229\128\153\233\128\137\232\186\171\228\187\189/\229\136\157\229\167\139\233\155\182\229\186\147\229\173\152\228\184\141\231\172\166\239\188\154" .. LevelId)
      end
      return Match3Util.Copy(ImportedLevel)
    end
  end
  return Match3Failure.Reject("\230\156\170\230\179\168\229\134\140\233\187\152\232\174\164\229\133\179\229\141\161\239\188\154" .. tostring(LevelId))
end

return Match3Failure.Expose(Match3LevelRepository)
