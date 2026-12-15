local lc_B_JokerFactory = {}

function lc_B_JokerFactory:OnConstruct(LCGRandom, SMC_Config)
  self.LCGRandom = LCGRandom
  self.SubModuleConfig = SMC_Config
end

function lc_B_JokerFactory:CreateJoker(jokerID, edition)
  local jokerConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable, jokerID)
  if not jokerConfig then
    return nil
  end
  local jokerClass = self:GetJokerClass(jokerConfig.Type)
  if not jokerClass then
    _SP.Logger.LogError(string.format("\230\156\170\230\137\190\229\136\176\229\176\143\228\184\145\231\177\187\229\158\139 %s \231\154\132\229\174\158\231\142\176", tostring(jokerConfig.Type)))
    return nil
  end
  local joker = jokerClass.New(jokerConfig, self.LCGRandom, edition)
  return joker
end

function lc_B_JokerFactory:GetJokerClass(jokerType)
  if not self.SubModuleConfig.JokerTypeToClassMap[jokerType] then
    _SP.Logger.LogError(string.format("\229\176\143\228\184\145\231\177\187\229\158\139 %s \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\231\177\187", tostring(jokerType)))
    return nil
  end
  return require(self.SubModuleConfig.JokerTypeToClassMap[jokerType])
end

return lc_B_JokerFactory
