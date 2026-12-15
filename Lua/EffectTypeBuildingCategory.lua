local EffectTypeBuildingCategory = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeBase")

function EffectTypeBuildingCategory:IsEffective(effectRow, context)
  local conditionArr = effectRow.Condition
  if not conditionArr or 0 == #conditionArr then
    return false
  end
  if not context.intelBuildType then
    return false
  end
  for _, v in ipairs(conditionArr) do
    if tonumber(v) == context.intelBuildType then
      return true
    end
  end
  return false
end

function EffectTypeBuildingCategory:_buildDescriptionType(effectRow, effectValue)
  local conditionArr = effectRow.Condition
  if not conditionArr or 0 == #conditionArr then
    return ""
  end
  local nameTransTable = self.SubModuleConfig.HouseIntelTypeNameTrans
  local parts = {}
  for _, typeVal in ipairs(conditionArr) do
    local typeIndex = tonumber(typeVal)
    local textID = nameTransTable[typeIndex]
    if textID then
      local name = _SP.MultiLanguageManager:GetLanguageTransData(textID)
      if name and "" ~= name then
        table.insert(parts, name)
      end
    end
  end
  return table.concat(parts, " ")
end

return EffectTypeBuildingCategory
