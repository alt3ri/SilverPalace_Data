local lt_CSM_CompendiumEntryData = {}

local function CopyArray(SourceArray)
  local Result = {}
  if type(SourceArray) ~= "table" then
    return Result
  end
  for Index, Value in ipairs(SourceArray) do
    Result[Index] = Value
  end
  return Result
end

function lt_CSM_CompendiumEntryData:OnConstruct(InCompendiumID, InCompendiumRow)
  self.CompendiumID = tonumber(InCompendiumID) or 0
  self:SetState(_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED)
  local CompendiumRow = InCompendiumRow or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable, self.CompendiumID)
  if not CompendiumRow or self.CompendiumID <= 0 then
    _SP.Logger.LogCfgError("P_CompendiumContentTable", self.CompendiumID, nil, "lt_CSM_CompendiumEntryData:UpdateConfigData Invalid CompendiumID:%d", self.CompendiumID)
    return
  end
  self.CompendiumTypeId = tonumber(CompendiumRow.CompendiumTypeId)
  self.ContentType = tonumber(CompendiumRow.ContentType)
  local CompendiumTypeRow = self.CompendiumTypeId and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable, self.CompendiumTypeId) or nil
  self.CompendiumType = tonumber(CompendiumTypeRow and CompendiumTypeRow.CompendiumType)
  if not self.CompendiumType then
    _SP.Logger.LogCfgError("P_CompendiumContentTable", self.CompendiumID, "CompendiumTypeId", "lt_CSM_CompendiumEntryData:OnConstruct missing P_CompendiumTypeTable row, CompendiumTypeId=%s", tostring(self.CompendiumTypeId))
  end
  self.Order = tonumber(CompendiumRow.Order)
  self.ContentIds = CopyArray(CompendiumRow.ContentParam)
  self.RelatedCompendiumIDs = CopyArray(CompendiumRow.RelatedEntries)
end

function lt_CSM_CompendiumEntryData:SetState(InState)
  local NewState = InState
  if nil == NewState then
    NewState = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED
  end
  if self.State == NewState then
    return false
  end
  self.State = NewState
  return true
end

function lt_CSM_CompendiumEntryData:IsValid()
  return self.CompendiumID > 0 and self.CompendiumType ~= nil and self.CompendiumType > 0 and nil ~= self.CompendiumTypeId and self.CompendiumTypeId > 0 and nil ~= self.ContentType and self.ContentType > 0 and nil ~= self.Order and self.Order >= 0
end

return lt_CSM_CompendiumEntryData
