local EffectTypeSpecificBuilding = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeBase")

function EffectTypeSpecificBuilding:IsEffective(effectRow, context)
  local conditionArr = effectRow.Condition
  if not conditionArr or 0 == #conditionArr then
    return false
  end
  for _, v in ipairs(conditionArr) do
    if tonumber(v) == context.houseID then
      return true
    end
  end
  return false
end

function EffectTypeSpecificBuilding:_buildDescriptionType(effectRow, effectValue)
  if not effectValue then
    return ""
  end
  local parts = {}
  for _, id in ipairs(effectValue) do
    local houseID = tonumber(id)
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, houseID)
    if row and row.BusinessName then
      local name = _SP.MultiLanguageManager:GetLanguageTransData(row.BusinessName)
      if name and "" ~= name then
        table.insert(parts, name)
      end
    end
  end
  return table.concat(parts, " ")
end

return EffectTypeSpecificBuilding
