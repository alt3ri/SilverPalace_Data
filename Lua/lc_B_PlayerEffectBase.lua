local lc_B_PlayerEffectBase = {}

function lc_B_PlayerEffectBase:OnConstruct(config, LCGRandom)
  self.PlayerID = config.ID
  self.Config = config
  self.LCGRandom = LCGRandom
  local _cardNameToNum = {
    A = 1,
    J = 11,
    Q = 12,
    K = 13
  }
  
  local function _parseParamValue(v)
    local s = tostring(v):match("^%s*(.-)%s*$")
    return tonumber(s) or _cardNameToNum[s:upper()] or 0
  end
  
  self.Params = {}
  if config.EffectParam then
    for i, v in ipairs(config.EffectParam) do
      self.Params[i] = _parseParamValue(v)
    end
  end
  self:InitializePlayerEffect()
end

function lc_B_PlayerEffectBase:InitializePlayerEffect()
end

function lc_B_PlayerEffectBase:OnRoundStart(gameManager)
end

function lc_B_PlayerEffectBase:OnRoundEnd(gameManager)
end

function lc_B_PlayerEffectBase:InitializeDeckModifier(gameManager)
  return false, nil
end

function lc_B_PlayerEffectBase:GetJokerSlotLimitModifier()
  return 0
end

function lc_B_PlayerEffectBase:GetHandLimitModifier()
  return 0
end

function lc_B_PlayerEffectBase:GetDiscardsPerRoundModifier()
  return 0
end

function lc_B_PlayerEffectBase:GetHandsPerRoundModifier()
  return 0
end

function lc_B_PlayerEffectBase:OnBlindSettle(gameManager)
  return 0
end

function lc_B_PlayerEffectBase:EmitOnRoundStartEvents(emitter, gameManager)
  self:OnRoundStart(gameManager)
end

function lc_B_PlayerEffectBase:EmitOnRoundEndEvents(emitter, gameManager, jokerIndex)
  self:OnRoundEnd(gameManager)
end

function lc_B_PlayerEffectBase:OnBlindAwardCalcMoneyProfit()
  return true
end

return lc_B_PlayerEffectBase
