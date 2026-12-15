local lc_B_PlayerFactory = {}

function lc_B_PlayerFactory:OnConstruct(LCGRandom, SMC_Config)
  self.LCGRandom = LCGRandom
  self.SubModuleConfig = SMC_Config
end

function lc_B_PlayerFactory:CreatePlayerEffect(playerID)
  local playerEffectConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPlayerTable, playerID)
  if not playerEffectConfig then
    return nil
  end
  local playerEffectClass = self:GetPlayerEffectClass(playerEffectConfig.Effect)
  if not playerEffectClass then
    _SP.Logger.LogError("lc_B_PlayerFactory:CreatePlayerEffect playerEffectClass is Invalid Effect: %s", tostring(playerEffectConfig.Effect))
    return nil
  end
  local playerEffect = playerEffectClass.New(playerEffectConfig, self.LCGRandom)
  return playerEffect
end

function lc_B_PlayerFactory:GetPlayerEffectClass(playerID)
  if not self.SubModuleConfig.PlayerEffectToClassMap[playerID] then
    _SP.Logger.LogError("lc_B_PlayerFactory:GetPlayerEffectClass PlayerEffectToClassMap not find playerID! playerID: %s", tostring(playerID))
    return nil
  end
  return require(self.SubModuleConfig.PlayerEffectToClassMap[playerID])
end

return lc_B_PlayerFactory
