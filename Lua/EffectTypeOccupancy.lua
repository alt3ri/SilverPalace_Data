local EffectTypeOccupancy = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeBase")

function EffectTypeOccupancy:IsEffective(effectRow, context)
  local conditionArr = effectRow.Condition
  if not conditionArr or 0 == #conditionArr then
    return false
  end
  for _, v in ipairs(conditionArr) do
    if tonumber(v) == context.dispatchCount then
      return true
    end
  end
  return false
end

return EffectTypeOccupancy
