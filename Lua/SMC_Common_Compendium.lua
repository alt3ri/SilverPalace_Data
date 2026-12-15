local SMC_Common_Compendium = {}
SMC_Common_Compendium.CompendiumDataClassPath = "Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Data/lt_CSM_CompendiumEntryData"
SMC_Common_Compendium.TypeToHandleSystemMap = {
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book] = "Compendium_BookHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment] = "Compendium_EquipHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation] = "Compendium_ObservationHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedBless] = "Compendium_WantedBlessHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem] = "Compendium_WantedGemHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedRelic] = "Compendium_WantedRelicHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedStory] = "Compendium_WantedStoryHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedAdventure] = "Compendium_WantedAdventureHandler",
  [_SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip] = "Compendium_GossipHandler"
}
return SMC_Common_Compendium
