local s_CSM_C_Compendium_WantedAdventureHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Handler/s_CSM_C_Compendium_WantedTypeHandler")

function s_CSM_C_Compendium_WantedAdventureHandler:GetWantedCompendiumType()
  return _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedAdventure
end

function s_CSM_C_Compendium_WantedAdventureHandler:GetSupportedContentTypes()
  return {
    _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedAdventure
  }
end

function s_CSM_C_Compendium_WantedAdventureHandler:GetContentConfigRow(ContentType, ContentID)
  if not self:IsContentTypeSupported(ContentType) then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPAdventureTable, ContentID)
end

function s_CSM_C_Compendium_WantedAdventureHandler:IsContentConfigReady()
  return type(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdventureTable)) == "table"
end

function s_CSM_C_Compendium_WantedAdventureHandler:GetBlockedFields()
  return {}
end

function s_CSM_C_Compendium_WantedAdventureHandler:BuildTypeViewData(CompendiumID)
  local AdventureConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  if not AdventureConfig then
    return {
      ValidationState = "ConfigNotReady",
      ValidationErrorCode = -1001,
      MissingFields = {
        "P_WPAdventureTable"
      }
    }
  end
  if tonumber(AdventureConfig.CompendiumType) ~= self:GetWantedCompendiumType() then
    return {
      ValidationState = "InvalidConfig",
      ValidationErrorCode = -1401,
      MissingFields = {
        "P_WPAdventureTable.CompendiumType"
      }
    }
  end
  return {
    ValidationState = "Valid",
    MissingFields = {},
    DetailPayload = nil
  }
end

function s_CSM_C_Compendium_WantedAdventureHandler:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
  local LeftAdventureID = self:GetContentIDByCompendiumID(LeftCompendiumID)
  local RightAdventureID = self:GetContentIDByCompendiumID(RightCompendiumID)
  return (LeftAdventureID or LeftCompendiumID) < (RightAdventureID or RightCompendiumID)
end

return s_CSM_C_Compendium_WantedAdventureHandler
