local GameplayEntryData = {}
GameplayEntryData.__metatable = false
GameplayEntryData.__index = GameplayEntryData

function GameplayEntryData:__newindex(key, value)
  _SP.Logger.LogWarn("[GameplayEntryData] Can't add new member, key = %s", tostring(key))
end

function GameplayEntryData:__tostring()
  return self:ToString()
end

function GameplayEntryData.New(config_row)
  local stamina_cost_min = config_row.StaminaCostMin or 0
  return setmetatable({
    _config = config_row,
    _is_favorite = false,
    _stamina_cost_min = stamina_cost_min,
    _stamina_cost_max = config_row.StaminaCostMax or stamina_cost_min,
    _const_self = nil
  }, GameplayEntryData)
end

function GameplayEntryData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function GameplayEntryData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function GameplayEntryData:GetID()
  return self._config.ID
end

function GameplayEntryData:GetSystemFunctionType()
  return self._config.SystemFunctionType
end

function GameplayEntryData:GetTitle()
  return self._config.Title
end

function GameplayEntryData:GetSlotTagName()
  return self._config.TagName
end

function GameplayEntryData:GetBannerPath()
  return self._config.BannerPath
end

function GameplayEntryData:GetDescription()
  return self._config.Description
end

function GameplayEntryData:GetRecommendedCharacterID()
  return self._config.RecommendedCharacterID
end

function GameplayEntryData:GetIntelSkillID()
  return self._config.IntelSkillID
end

function GameplayEntryData:GetPreviewAwardItemID()
  return self._config.PreviewAwardItemID
end

function GameplayEntryData:GetJumpID()
  return self._config.JumpID
end

function GameplayEntryData:GetOrder()
  return self._config.Order
end

function GameplayEntryData:GetConfig(try)
  if self._config == nil and not try then
    _SP.Logger.LogWarn("[GameplayEntryData] GetConfig: config is nil, ID unknown")
  end
  return self._config
end

function GameplayEntryData:GetNPCList()
  return self._npc_list
end

function GameplayEntryData:SetNPCList(npc_list)
  rawset(self, "_npc_list", npc_list)
end

function GameplayEntryData:IsUnlock()
  local system_function_type = self:GetSystemFunctionType()
  return nil == system_function_type or _SP.SystemFunctionController:IsSystemFunctionUnlock(system_function_type)
end

function GameplayEntryData:IsFavorite()
  return self._is_favorite
end

function GameplayEntryData:SetFavorite(is_favorite)
  rawset(self, "_is_favorite", is_favorite)
end

function GameplayEntryData:GetStaminaCostMin()
  return self._stamina_cost_min
end

function GameplayEntryData:GetStaminaCostMax()
  return self._stamina_cost_max
end

function GameplayEntryData:SetStaminaCost(min, max)
  rawset(self, "_stamina_cost_min", min)
  rawset(self, "_stamina_cost_max", max or min)
end

function GameplayEntryData:ToString()
  return string.format("[GameplayEntryData] ID=%s, SFT=%s, Favorite=%s, StaminaCost=%s~%s", tostring(self._config and self._config.ID), tostring(self._config and self._config.SystemFunctionType), tostring(self._is_favorite), tostring(self._stamina_cost_min), tostring(self._stamina_cost_max))
end

return GameplayEntryData
