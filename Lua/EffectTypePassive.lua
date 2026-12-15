local EffectTypePassive = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeBase")

function EffectTypePassive:IsEffective(effectRow, context)
  return true
end

return EffectTypePassive
