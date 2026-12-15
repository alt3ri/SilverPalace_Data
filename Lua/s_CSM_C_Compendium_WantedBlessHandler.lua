local s_CSM_C_Compendium_WantedBlessHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Handler/s_CSM_C_Compendium_WantedTypeHandler")

function s_CSM_C_Compendium_WantedBlessHandler:GetWantedCompendiumType()
  return _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedBless
end

function s_CSM_C_Compendium_WantedBlessHandler:GetSupportedContentTypes()
  return {
    _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedBless
  }
end

function s_CSM_C_Compendium_WantedBlessHandler:GetContentConfigRow(ContentType, ContentID)
  if not self:IsContentTypeSupported(ContentType) then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, ContentID)
end

function s_CSM_C_Compendium_WantedBlessHandler:IsContentConfigReady()
  return type(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable)) == "table"
end

function s_CSM_C_Compendium_WantedBlessHandler:GetBlockedFields()
  return {}
end

function s_CSM_C_Compendium_WantedBlessHandler:IsQualityValid(Quality)
  local QualityValue = tonumber(Quality)
  local QualityType = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType
  return QualityValue == QualityType.Negative or QualityValue == QualityType.Blue or QualityValue == QualityType.Purple or QualityValue == QualityType.Gold
end

function s_CSM_C_Compendium_WantedBlessHandler:BuildTypeViewData(CompendiumID)
  local BlessConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  if not BlessConfig then
    return {
      ValidationState = "ConfigNotReady",
      ValidationErrorCode = -1001,
      MissingFields = {
        "P_WantedPosterBlessTable"
      }
    }
  end
  if not self:IsQualityValid(BlessConfig.BlessType) then
    return {
      ValidationState = "InvalidConfig",
      ValidationErrorCode = -1101,
      MissingFields = {"BlessType"}
    }
  end
  return {
    ValidationState = "Valid",
    MissingFields = {},
    DetailPayload = nil
  }
end

function s_CSM_C_Compendium_WantedBlessHandler:IsFilterSupported(Filter)
  if s_CSM_C_Compendium_WantedBlessHandler.Super.IsFilterSupported(self, Filter) then
    return true
  end
  return type(Filter) == "table" and Filter.Type == "Quality" and self:IsQualityValid(Filter.Quality)
end

function s_CSM_C_Compendium_WantedBlessHandler:DoesEntryMatchFilter(CompendiumID, Filter)
  if s_CSM_C_Compendium_WantedBlessHandler.Super.DoesEntryMatchFilter(self, CompendiumID, Filter) then
    return true
  end
  if type(Filter) ~= "table" or Filter.Type ~= "Quality" then
    return false
  end
  local Quality = tonumber(Filter.Quality)
  if not self:IsQualityValid(Quality) then
    return false
  end
  local BlessConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  return nil ~= BlessConfig and tonumber(BlessConfig.BlessType) == Quality
end

function s_CSM_C_Compendium_WantedBlessHandler:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
  local LeftData = self.ParentSubModule:FindCompendiumEntryData(LeftCompendiumID)
  local RightData = self.ParentSubModule:FindCompendiumEntryData(RightCompendiumID)
  if not LeftData or not RightData then
    return LeftCompendiumID < RightCompendiumID
  end
  if LeftData.State ~= RightData.State then
    return LeftData.State > RightData.State
  end
  local LeftBlessID = self:GetContentIDByCompendiumID(LeftCompendiumID)
  local RightBlessID = self:GetContentIDByCompendiumID(RightCompendiumID)
  local LeftConfig = self:GetContentConfigRowByCompendiumID(LeftCompendiumID)
  local RightConfig = self:GetContentConfigRowByCompendiumID(RightCompendiumID)
  local LeftQuality = LeftConfig and tonumber(LeftConfig.BlessType) or -1
  local RightQuality = RightConfig and tonumber(RightConfig.BlessType) or -1
  if LeftQuality ~= RightQuality then
    return LeftQuality > RightQuality
  end
  return (LeftBlessID or LeftCompendiumID) < (RightBlessID or RightCompendiumID)
end

return s_CSM_C_Compendium_WantedBlessHandler
