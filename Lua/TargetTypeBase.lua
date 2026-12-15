local TargetTypeBase = {}

function TargetTypeBase:GetTargetValue(TargetData)
  _SP.Logger.Log("TargetTypeBase:GetTargetValue is not implemented, targetID is ", TargetData.ID)
  return 0
end

function TargetTypeBase:GetDescription(TargetData)
  local TargetTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTargetTypeTable)
  local TargetTypeData = TargetTypeTable[TargetData.ID]
  local TargetAimValue = TargetData.TargetParam
  return _SP.MultiLanguageManager:GetLanguageTransData(TargetTypeData.TargetDesc)
end

function TargetTypeBase:GetTargetAimValue(TargetData)
  return TargetData.TargetParam
end

function TargetTypeBase:GetTargetProgressInfo(TargetData)
  local TargetTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTargetTypeTable)
  local TargetTypeData = TargetTypeTable[TargetData.ID]
  if not TargetTypeData then
    return false, 0, 0
  end
  if 1 ~= TargetTypeData.NeedProgress then
    return false, 0, 0
  end
  return true, self:GetTargetValue(TargetData), self:GetTargetAimValue(TargetData)
end

function TargetTypeBase:ShouldShowArrow(TargetData)
  return false
end

function TargetTypeBase:OnClicked(TargetData)
end

return TargetTypeBase
