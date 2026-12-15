local s_CSM_C_Compendium_WantedRelicHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Handler/s_CSM_C_Compendium_WantedTypeHandler")

function s_CSM_C_Compendium_WantedRelicHandler:GetWantedCompendiumType()
  return _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedRelic
end

function s_CSM_C_Compendium_WantedRelicHandler:GetSupportedContentTypes()
  return {
    _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedRelic
  }
end

function s_CSM_C_Compendium_WantedRelicHandler:GetContentConfigRow(ContentType, ContentID)
  if not self:IsContentTypeSupported(ContentType) then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, ContentID)
end

function s_CSM_C_Compendium_WantedRelicHandler:IsContentConfigReady()
  return type(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable)) == "table"
end

function s_CSM_C_Compendium_WantedRelicHandler:GetBlockedFields()
  return {}
end

function s_CSM_C_Compendium_WantedRelicHandler:IsQualityValid(Quality)
  local QualityValue = tonumber(Quality)
  local QualityType = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType
  return QualityValue == QualityType.Negative or QualityValue == QualityType.Blue or QualityValue == QualityType.Purple or QualityValue == QualityType.Gold
end

function s_CSM_C_Compendium_WantedRelicHandler:BuildTypeViewData(CompendiumID)
  local RelicConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  if not RelicConfig then
    return {
      ValidationState = "ConfigNotReady",
      ValidationErrorCode = -1001,
      MissingFields = {
        "P_WantedPosterRelicTable"
      }
    }
  end
  if not self:IsQualityValid(RelicConfig.Quality) then
    return {
      ValidationState = "InvalidConfig",
      ValidationErrorCode = -1201,
      MissingFields = {"Quality"}
    }
  end
  return {
    ValidationState = "Valid",
    MissingFields = {},
    DetailPayload = nil
  }
end

function s_CSM_C_Compendium_WantedRelicHandler:IsFilterSupported(Filter)
  if s_CSM_C_Compendium_WantedRelicHandler.Super.IsFilterSupported(self, Filter) then
    return true
  end
  return type(Filter) == "table" and Filter.Type == "Quality" and self:IsQualityValid(Filter.Quality)
end

function s_CSM_C_Compendium_WantedRelicHandler:DoesEntryMatchFilter(CompendiumID, Filter)
  if s_CSM_C_Compendium_WantedRelicHandler.Super.DoesEntryMatchFilter(self, CompendiumID, Filter) then
    return true
  end
  if type(Filter) ~= "table" or Filter.Type ~= "Quality" then
    return false
  end
  local Quality = tonumber(Filter.Quality)
  if not self:IsQualityValid(Quality) then
    return false
  end
  local RelicConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  return nil ~= RelicConfig and tonumber(RelicConfig.Quality) == Quality
end

function s_CSM_C_Compendium_WantedRelicHandler:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
  local LeftData = self.ParentSubModule:FindCompendiumEntryData(LeftCompendiumID)
  local RightData = self.ParentSubModule:FindCompendiumEntryData(RightCompendiumID)
  if not LeftData or not RightData then
    return LeftCompendiumID < RightCompendiumID
  end
  if LeftData.State ~= RightData.State then
    return LeftData.State > RightData.State
  end
  local LeftRelicID = self:GetContentIDByCompendiumID(LeftCompendiumID)
  local RightRelicID = self:GetContentIDByCompendiumID(RightCompendiumID)
  local LeftConfig = self:GetContentConfigRowByCompendiumID(LeftCompendiumID)
  local RightConfig = self:GetContentConfigRowByCompendiumID(RightCompendiumID)
  local LeftQuality = LeftConfig and tonumber(LeftConfig.Quality) or -1
  local RightQuality = RightConfig and tonumber(RightConfig.Quality) or -1
  if LeftQuality ~= RightQuality then
    return LeftQuality > RightQuality
  end
  return (LeftRelicID or LeftCompendiumID) < (RightRelicID or RightCompendiumID)
end

return s_CSM_C_Compendium_WantedRelicHandler
