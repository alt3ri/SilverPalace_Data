local lc_B_T_TarotFactory = {}

function lc_B_T_TarotFactory:OnConstruct(SMC_Config)
  self.SubModuleConfig = SMC_Config
end

function lc_B_T_TarotFactory:CreateTarot(tarotData)
  local tarotClass = self:GetTarotClass(tarotData.TarotType)
  if not tarotClass then
    _SP.Logger.LogError(string.format("\230\156\170\230\137\190\229\136\176\229\161\148\231\189\151\231\177\187\229\158\139 %s \231\154\132\229\174\158\231\142\176", tostring(tarotData.TarotType)))
    return nil
  end
  return tarotClass.New(tarotData)
end

function lc_B_T_TarotFactory:GetTarotClass(tarotType)
  if not self.SubModuleConfig.TarotTypeToClassMap[tarotType] then
    _SP.Logger.LogError(string.format("\229\161\148\231\189\151\231\177\187\229\158\139 %s \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\231\177\187", tostring(tarotType)))
    return nil
  end
  return require(self.SubModuleConfig.TarotTypeToClassMap[tarotType])
end

return lc_B_T_TarotFactory
