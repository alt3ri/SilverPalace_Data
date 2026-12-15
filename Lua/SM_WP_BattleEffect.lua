local SM_WP_BattleEffect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_BattleEffect.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_BattleEffect/SMC_WP_BattleEffect"):New()
SM_WP_BattleEffect.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_BattleEffect/SL_WP_BattleEffect"):New()

function SM_WP_BattleEffect:OnConstruct(MainModuleConfig)
end

function SM_WP_BattleEffect:OnInitialize(MainModuleConfig)
  self.BattleEffectAffixSys = self:GetSubModuleSystem("BattleEffectAffix")
end

function SM_WP_BattleEffect:OnUnInitialize()
  self.BattleEffectAffixSys = nil
end

function SM_WP_BattleEffect:GetBattleEffectAffix(targetList, effectList)
  return self.BattleEffectAffixSys:GetBattleEffectAffix(targetList, effectList)
end

function SM_WP_BattleEffect:GetWPBattleEffectAffix(targetList)
  return self.BattleEffectAffixSys:GetWPBattleEffectAffix(targetList)
end

return SM_WP_BattleEffect
