local s_CSM_C_Compendium_WantedTypeHandler = _SP.MakeClass("Module/CommonSubModule/SubModule_Compendium/ModuleSystem/Handler/s_CSM_C_Compendium_TypeHandler")
local ValidationState = {
  Valid = "Valid",
  ConfigNotReady = "ConfigNotReady",
  InvalidConfig = "InvalidConfig",
  Blocked = "Blocked"
}
local ERROR_CONFIG_NOT_READY = -1001
local ERROR_INVALID_CONTENT_PARAM = -1002
local ERROR_CONTENT_NOT_FOUND = -1003
local ERROR_DUPLICATE_CONTENT = -1004
local ERROR_TYPE_MISMATCH = -1005
local ERROR_UNSUPPORTED_CONTENT_TYPE = -1006
local ERROR_INVALID_COMPENDIUM_ID = -1007
local ERROR_DUPLICATE_COMPENDIUM_ID = -1008

local function NormalizePositiveInteger(Value)
  local NumberValue = tonumber(Value)
  if not NumberValue then
    return nil
  end
  local IntegerValue = math.tointeger(NumberValue)
  if not IntegerValue or IntegerValue <= 0 then
    return nil
  end
  return IntegerValue
end

local function CopyArray(SourceArray)
  local Result = {}
  for Index, Value in ipairs(SourceArray or {}) do
    Result[Index] = Value
  end
  return Result
end

local function CopyTable(SourceTable)
  if type(SourceTable) ~= "table" then
    return SourceTable
  end
  return _SP.DeepCopyTable(SourceTable, {})
end

local function MergeMissingFields(TargetFields, SourceFields)
  local FieldSet = {}
  for _, FieldName in ipairs(TargetFields) do
    FieldSet[FieldName] = true
  end
  for _, FieldName in ipairs(SourceFields or {}) do
    if not FieldSet[FieldName] then
      FieldSet[FieldName] = true
      TargetFields[#TargetFields + 1] = FieldName
    end
  end
end

function s_CSM_C_Compendium_WantedTypeHandler:OnConstruct()
  self:_ResetIndexes()
  self:_ResetWantedIndexes()
end

function s_CSM_C_Compendium_WantedTypeHandler:OnUnInitialize()
  self:_ResetIndexes()
  self:_ResetWantedIndexes()
end

function s_CSM_C_Compendium_WantedTypeHandler:_ResetWantedIndexes()
  self.ContentTypeToContentIDToCompendiumID = {}
  self.CompendiumIDToContentMapping = {}
  self.CompendiumIDToDiagnostic = {}
  self.ConfigDiagnostics = {}
  self.ConfigValidationState = ValidationState.ConfigNotReady
  self.ConfigErrorCode = ERROR_CONFIG_NOT_READY
  self.ConfigMissingFields = {}
  self.bHasBuiltContentIndexSnapshot = false
end

function s_CSM_C_Compendium_WantedTypeHandler:GetWantedCompendiumType()
  return nil
end

function s_CSM_C_Compendium_WantedTypeHandler:GetSupportedContentTypes()
  return {}
end

function s_CSM_C_Compendium_WantedTypeHandler:IsContentTypeSupported(ContentType)
  for _, SupportedContentType in ipairs(self:GetSupportedContentTypes()) do
    if ContentType == SupportedContentType then
      return true
    end
  end
  return false
end

function s_CSM_C_Compendium_WantedTypeHandler:GetContentConfigRow(ContentType, ContentID)
  return nil
end

function s_CSM_C_Compendium_WantedTypeHandler:IsContentConfigReady()
  return true
end

function s_CSM_C_Compendium_WantedTypeHandler:GetBlockedFields()
  return {}
end

function s_CSM_C_Compendium_WantedTypeHandler:InitCompendiumDataList(CompendiumDataList)
  s_CSM_C_Compendium_WantedTypeHandler.Super.InitCompendiumDataList(self, CompendiumDataList)
  self:RebuildContentIndexes(CompendiumDataList)
end

function s_CSM_C_Compendium_WantedTypeHandler:_AddConfigDiagnostic(Diagnostic)
  self.ConfigDiagnostics[#self.ConfigDiagnostics + 1] = Diagnostic
  if Diagnostic.CompendiumID then
    self.CompendiumIDToDiagnostic[Diagnostic.CompendiumID] = Diagnostic
  end
  MergeMissingFields(self.ConfigMissingFields, Diagnostic.MissingFields)
end

function s_CSM_C_Compendium_WantedTypeHandler:RebuildContentIndexes(CompendiumDataList)
  local NewContentTypeToContentIDToCompendiumID = {}
  local NewCompendiumIDToContentMapping = {}
  local PreviousContentTypeToContentIDToCompendiumID = self.ContentTypeToContentIDToCompendiumID
  local PreviousCompendiumIDToContentMapping = self.CompendiumIDToContentMapping
  local bHadValidIndex = self.bHasBuiltContentIndexSnapshot == true
  self.CompendiumIDToDiagnostic = {}
  self.ConfigDiagnostics = {}
  self.ConfigMissingFields = {}
  local ExpectedType = self:GetWantedCompendiumType()
  if not ExpectedType then
    self.ConfigValidationState = ValidationState.ConfigNotReady
    self.ConfigErrorCode = ERROR_CONFIG_NOT_READY
    _SP.Logger.Log("s_CSM_C_Compendium_WantedTypeHandler:RebuildContentIndexes skipped because compendium type is not configured")
    return false
  end
  if not self:IsContentConfigReady() then
    self.ConfigValidationState = ValidationState.ConfigNotReady
    self.ConfigErrorCode = ERROR_CONFIG_NOT_READY
    self.ConfigMissingFields = {
      "ContentConfigTable"
    }
    if not bHadValidIndex then
      self.ContentTypeToContentIDToCompendiumID = {}
      self.CompendiumIDToContentMapping = {}
    end
    _SP.Logger.Log("s_CSM_C_Compendium_WantedTypeHandler:RebuildContentIndexes config is not ready, compendium_type=%s, retained_snapshot=%s", tostring(ExpectedType), tostring(bHadValidIndex))
    return false
  end
  for _, CompendiumData in ipairs(CompendiumDataList or {}) do
    local CompendiumID = NormalizePositiveInteger(CompendiumData and CompendiumData.CompendiumID)
    local CompendiumType = NormalizePositiveInteger(CompendiumData and CompendiumData.CompendiumType)
    local ContentType = NormalizePositiveInteger(CompendiumData and CompendiumData.ContentType)
    local ContentIDs = CompendiumData and CompendiumData.ContentIds
    local ContentID = type(ContentIDs) == "table" and 1 == #ContentIDs and NormalizePositiveInteger(ContentIDs[1]) or nil
    local ContentIDToCompendiumID = ContentType and NewContentTypeToContentIDToCompendiumID[ContentType] or nil
    local ErrorCode
    local MissingFields = {}
    if not CompendiumID then
      ErrorCode = ERROR_INVALID_COMPENDIUM_ID
      MissingFields[#MissingFields + 1] = "CompendiumID"
    elseif CompendiumType ~= ExpectedType then
      ErrorCode = ERROR_TYPE_MISMATCH
      MissingFields[#MissingFields + 1] = "CompendiumType"
    elseif not ContentType or not self:IsContentTypeSupported(ContentType) then
      ErrorCode = ERROR_UNSUPPORTED_CONTENT_TYPE
      MissingFields[#MissingFields + 1] = "ContentType"
    elseif not ContentID then
      ErrorCode = ERROR_INVALID_CONTENT_PARAM
      MissingFields[#MissingFields + 1] = "ContentParam[1]"
    elseif not self:GetContentConfigRow(ContentType, ContentID) then
      ErrorCode = ERROR_CONTENT_NOT_FOUND
      MissingFields[#MissingFields + 1] = "ContentConfig"
    elseif NewCompendiumIDToContentMapping[CompendiumID] then
      ErrorCode = ERROR_DUPLICATE_COMPENDIUM_ID
      MissingFields[#MissingFields + 1] = "UniqueCompendiumID"
    elseif ContentIDToCompendiumID and ContentIDToCompendiumID[ContentID] then
      ErrorCode = ERROR_DUPLICATE_CONTENT
      MissingFields[#MissingFields + 1] = "UniqueContentTypeAndContentParam"
    end
    if ErrorCode then
      self:_AddConfigDiagnostic({
        CompendiumID = CompendiumID,
        CompendiumType = CompendiumType,
        ContentType = ContentType,
        ContentID = ContentID,
        ErrorCode = ErrorCode,
        MissingFields = MissingFields
      })
    else
      if not ContentIDToCompendiumID then
        ContentIDToCompendiumID = {}
        NewContentTypeToContentIDToCompendiumID[ContentType] = ContentIDToCompendiumID
      end
      ContentIDToCompendiumID[ContentID] = CompendiumID
      NewCompendiumIDToContentMapping[CompendiumID] = {ContentType = ContentType, ContentID = ContentID}
    end
  end
  if #self.ConfigDiagnostics > 0 then
    if bHadValidIndex then
      self.ContentTypeToContentIDToCompendiumID = PreviousContentTypeToContentIDToCompendiumID
      self.CompendiumIDToContentMapping = PreviousCompendiumIDToContentMapping
    else
      self.ContentTypeToContentIDToCompendiumID = {}
      self.CompendiumIDToContentMapping = {}
    end
    self.ConfigValidationState = ValidationState.InvalidConfig
    self.ConfigErrorCode = self.ConfigDiagnostics[1].ErrorCode
    _SP.Logger.Log("s_CSM_C_Compendium_WantedTypeHandler:RebuildContentIndexes rejected invalid config, compendium_type=%s, diagnostics=%s, first_error=%s, retained_snapshot=%s", tostring(ExpectedType), tostring(#self.ConfigDiagnostics), tostring(self.ConfigErrorCode), tostring(bHadValidIndex))
    return false
  end
  self.ContentTypeToContentIDToCompendiumID = NewContentTypeToContentIDToCompendiumID
  self.CompendiumIDToContentMapping = NewCompendiumIDToContentMapping
  self.bHasBuiltContentIndexSnapshot = true
  local BlockedFields = self:GetBlockedFields()
  if #BlockedFields > 0 then
    self.ConfigValidationState = ValidationState.Blocked
    self.ConfigErrorCode = nil
    self.ConfigMissingFields = CopyArray(BlockedFields)
  else
    self.ConfigValidationState = ValidationState.Valid
    self.ConfigErrorCode = nil
  end
  _SP.Logger.Log("s_CSM_C_Compendium_WantedTypeHandler:RebuildContentIndexes committed snapshot, compendium_type=%s, entries=%s, validation_state=%s, missing_fields=%s", tostring(ExpectedType), tostring(#(CompendiumDataList or {})), tostring(self.ConfigValidationState), tostring(#self.ConfigMissingFields))
  return true
end

function s_CSM_C_Compendium_WantedTypeHandler:GetCompendiumIDByContentID(ContentType, ContentID)
  local ContentIDToCompendiumID = self.ContentTypeToContentIDToCompendiumID[NormalizePositiveInteger(ContentType)]
  return ContentIDToCompendiumID and ContentIDToCompendiumID[NormalizePositiveInteger(ContentID)] or nil
end

function s_CSM_C_Compendium_WantedTypeHandler:GetContentMappingByCompendiumID(CompendiumID)
  local Mapping = self.CompendiumIDToContentMapping[NormalizePositiveInteger(CompendiumID)]
  if not Mapping then
    return nil
  end
  return {
    ContentType = Mapping.ContentType,
    ContentID = Mapping.ContentID
  }
end

function s_CSM_C_Compendium_WantedTypeHandler:GetContentIDByCompendiumID(CompendiumID)
  local Mapping = self.CompendiumIDToContentMapping[NormalizePositiveInteger(CompendiumID)]
  return Mapping and Mapping.ContentID or nil
end

function s_CSM_C_Compendium_WantedTypeHandler:GetContentTypeByCompendiumID(CompendiumID)
  local Mapping = self.CompendiumIDToContentMapping[NormalizePositiveInteger(CompendiumID)]
  return Mapping and Mapping.ContentType or nil
end

function s_CSM_C_Compendium_WantedTypeHandler:GetContentConfigRowByCompendiumID(CompendiumID)
  local Mapping = self.CompendiumIDToContentMapping[NormalizePositiveInteger(CompendiumID)]
  if not Mapping then
    return nil
  end
  return self:GetContentConfigRow(Mapping.ContentType, Mapping.ContentID)
end

function s_CSM_C_Compendium_WantedTypeHandler:GetConfigSnapshot()
  return {
    ValidationState = self.ConfigValidationState,
    ErrorCode = self.ConfigErrorCode,
    MissingFields = CopyArray(self.ConfigMissingFields),
    Diagnostics = CopyTable(self.ConfigDiagnostics)
  }
end

function s_CSM_C_Compendium_WantedTypeHandler:BuildTypeViewData(CompendiumID)
  return {
    ValidationState = ValidationState.Valid,
    MissingFields = {},
    DetailPayload = nil
  }
end

function s_CSM_C_Compendium_WantedTypeHandler:GetWantedEntryViewData(CompendiumID)
  local NormalizedCompendiumID = NormalizePositiveInteger(CompendiumID)
  if not NormalizedCompendiumID then
    return nil
  end
  local BaseViewData = self.ParentSubModule:GetCompendiumEntryViewData(NormalizedCompendiumID)
  if not BaseViewData then
    return nil
  end
  if self.ConfigValidationState == ValidationState.ConfigNotReady then
    local DataVersion = self.ParentSubModule:GetCompendiumLoadSnapshot().DataVersion
    return {
      bDataValid = false,
      ValidationState = ValidationState.ConfigNotReady,
      ValidationErrorCode = self.ConfigErrorCode,
      MissingFields = CopyArray(self.ConfigMissingFields),
      CompendiumID = BaseViewData.CompendiumID,
      CompendiumType = BaseViewData.CompendiumType,
      CompendiumTypeId = BaseViewData.CompendiumTypeId,
      ContentType = BaseViewData.ContentType,
      ContentID = nil,
      State = BaseViewData.State,
      DisplayState = BaseViewData.DisplayState,
      bCollected = BaseViewData.bCollected,
      DataVersion = DataVersion,
      DetailPayload = nil
    }
  end
  local ContentMapping = self.CompendiumIDToContentMapping[NormalizedCompendiumID]
  local ContentType = ContentMapping and ContentMapping.ContentType or BaseViewData.ContentType
  local ContentID = ContentMapping and ContentMapping.ContentID or nil
  local Diagnostic = self.CompendiumIDToDiagnostic[NormalizedCompendiumID]
  local DataVersion = self.ParentSubModule:GetCompendiumLoadSnapshot().DataVersion
  if not ContentID or Diagnostic then
    local MissingFields = Diagnostic and Diagnostic.MissingFields or {
      "ContentParam[1]"
    }
    return {
      bDataValid = false,
      ValidationState = ValidationState.InvalidConfig,
      ValidationErrorCode = Diagnostic and Diagnostic.ErrorCode or ERROR_INVALID_CONTENT_PARAM,
      MissingFields = CopyArray(MissingFields),
      CompendiumID = BaseViewData.CompendiumID,
      CompendiumType = BaseViewData.CompendiumType,
      CompendiumTypeId = BaseViewData.CompendiumTypeId,
      ContentType = ContentType,
      ContentID = ContentID,
      State = BaseViewData.State,
      DisplayState = BaseViewData.DisplayState,
      bCollected = BaseViewData.bCollected,
      DataVersion = DataVersion,
      DetailPayload = nil
    }
  end
  local TypeViewData = self:BuildTypeViewData(NormalizedCompendiumID) or {}
  local EntryValidationState = TypeViewData.ValidationState or ValidationState.Valid
  local MissingFields = CopyArray(TypeViewData.MissingFields)
  return {
    bDataValid = EntryValidationState == ValidationState.Valid,
    ValidationState = EntryValidationState,
    ValidationErrorCode = TypeViewData.ValidationErrorCode,
    MissingFields = MissingFields,
    CompendiumID = BaseViewData.CompendiumID,
    CompendiumType = BaseViewData.CompendiumType,
    CompendiumTypeId = BaseViewData.CompendiumTypeId,
    ContentType = ContentType,
    ContentID = ContentID,
    State = BaseViewData.State,
    DisplayState = BaseViewData.DisplayState,
    bCollected = BaseViewData.bCollected,
    DataVersion = DataVersion,
    DetailPayload = CopyTable(TypeViewData.DetailPayload)
  }
end

function s_CSM_C_Compendium_WantedTypeHandler:DoesEntryMatchFilter(CompendiumID, Filter)
  local bSelectAllEntries = nil == Filter or "All" == Filter
  if bSelectAllEntries then
    return true
  end
  if type(Filter) ~= "table" then
    return false
  end
  return "All" == Filter.Type
end

function s_CSM_C_Compendium_WantedTypeHandler:GetWantedEntryViewDataList(Filter, GroupId)
  local CompendiumIDs = nil ~= GroupId and self:GetCompendiumIdsByGroupId(GroupId) or self:GetAllCompendiumIds()
  local Result = {}
  local bFilterSupported = self:IsFilterSupported(Filter)
  if not bFilterSupported then
    return Result, {
      ValidationState = ValidationState.InvalidConfig,
      ErrorCode = ERROR_UNSUPPORTED_CONTENT_TYPE,
      MissingFields = {"Filter"}
    }
  end
  for _, CompendiumID in ipairs(CompendiumIDs) do
    if self:DoesEntryMatchFilter(CompendiumID, Filter) then
      local ViewData = self:GetWantedEntryViewData(CompendiumID)
      if ViewData and ViewData.bDataValid then
        Result[#Result + 1] = ViewData
      end
    end
  end
  return Result, {
    ValidationState = ValidationState.Valid,
    ErrorCode = nil,
    MissingFields = {}
  }
end

function s_CSM_C_Compendium_WantedTypeHandler:IsFilterSupported(Filter)
  if nil == Filter or "All" == Filter then
    return true
  end
  return type(Filter) == "table" and "All" == Filter.Type
end

function s_CSM_C_Compendium_WantedTypeHandler:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
  local LeftData = self.ParentSubModule:FindCompendiumEntryData(LeftCompendiumID)
  local RightData = self.ParentSubModule:FindCompendiumEntryData(RightCompendiumID)
  if not LeftData or not RightData then
    return LeftCompendiumID < RightCompendiumID
  end
  if LeftData.State ~= RightData.State then
    return LeftData.State > RightData.State
  end
  local LeftContentID = self:GetContentIDByCompendiumID(LeftCompendiumID)
  local RightContentID = self:GetContentIDByCompendiumID(RightCompendiumID)
  if LeftContentID and RightContentID and LeftContentID ~= RightContentID then
    return LeftContentID < RightContentID
  end
  return LeftCompendiumID < RightCompendiumID
end

function s_CSM_C_Compendium_WantedTypeHandler:GetAllCompendiumIds()
  if self.bAllCompendiumIdsDirty then
    table.sort(self.CompendiumIds, function(LeftCompendiumID, RightCompendiumID)
      return self:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
    end)
    self.bAllCompendiumIdsDirty = false
  end
  return self.CompendiumIds
end

function s_CSM_C_Compendium_WantedTypeHandler:GetCompendiumIdsByGroupId(GroupId)
  local CompendiumIDs = self.GroupIdToCompendiumIds[GroupId]
  if not CompendiumIDs then
    return {}
  end
  if self.GroupIdToDirtyState[GroupId] then
    table.sort(CompendiumIDs, function(LeftCompendiumID, RightCompendiumID)
      return self:CompareCompendiumIDs(LeftCompendiumID, RightCompendiumID)
    end)
    self.GroupIdToDirtyState[GroupId] = nil
  end
  return CompendiumIDs
end

return s_CSM_C_Compendium_WantedTypeHandler
