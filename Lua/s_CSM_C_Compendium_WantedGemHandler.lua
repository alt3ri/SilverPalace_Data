local s_CSM_C_Compendium_WantedGemHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Handler/s_CSM_C_Compendium_WantedTypeHandler")
local DEFAULT_SORT_ID = 2147483647

function s_CSM_C_Compendium_WantedGemHandler:GetWantedCompendiumType()
  return _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
end

function s_CSM_C_Compendium_WantedGemHandler:GetSupportedContentTypes()
  return {
    _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
  }
end

function s_CSM_C_Compendium_WantedGemHandler:GetContentConfigRow(ContentType, ContentID)
  if not self:IsContentTypeSupported(ContentType) then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, ContentID)
end

function s_CSM_C_Compendium_WantedGemHandler:IsContentConfigReady()
  return type(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)) == "table"
end

function s_CSM_C_Compendium_WantedGemHandler:GetBlockedFields()
  return {}
end

function s_CSM_C_Compendium_WantedGemHandler:BuildTypeViewData(CompendiumID)
  local GemConfig = self:GetContentConfigRowByCompendiumID(CompendiumID)
  if not GemConfig then
    return {
      ValidationState = "ConfigNotReady",
      ValidationErrorCode = -1001,
      MissingFields = {"P_WPGem"}
    }
  end
  return {
    ValidationState = "Valid",
    MissingFields = {},
    DetailPayload = nil
  }
end

function s_CSM_C_Compendium_WantedGemHandler:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
  local LeftData = self.ParentSubModule:FindCompendiumEntryData(LeftCompendiumID)
  local RightData = self.ParentSubModule:FindCompendiumEntryData(RightCompendiumID)
  if not LeftData or not RightData then
    return LeftCompendiumID < RightCompendiumID
  end
  if LeftData.State ~= RightData.State then
    return LeftData.State > RightData.State
  end
  local LeftGemID = self:GetContentIDByCompendiumID(LeftCompendiumID) or DEFAULT_SORT_ID
  local RightGemID = self:GetContentIDByCompendiumID(RightCompendiumID) or DEFAULT_SORT_ID
  local LeftConfig = self:GetContentConfigRowByCompendiumID(LeftCompendiumID)
  local RightConfig = self:GetContentConfigRowByCompendiumID(RightCompendiumID)
  local LeftSortID = LeftConfig and tonumber(LeftConfig.SortID) or DEFAULT_SORT_ID
  local RightSortID = RightConfig and tonumber(RightConfig.SortID) or DEFAULT_SORT_ID
  if LeftSortID ~= RightSortID then
    return LeftSortID < RightSortID
  end
  return LeftGemID < RightGemID
end

return s_CSM_C_Compendium_WantedGemHandler
