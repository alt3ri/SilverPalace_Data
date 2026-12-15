local ge_AnyEnemyElementAtPercent = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local ELEMENT_TYPE_MIN = 0
local ELEMENT_TYPE_MAX = 6

function ge_AnyEnemyElementAtPercent:OnInitialize()
  self._subscriptions = {}
  self._battle_field_module = nil
  self._start_battle_field_handle = nil
  self._finish_battle_field_handle = nil
  self._fast_core_tick_handle = nil
  self._character_info_facade = nil
end

function ge_AnyEnemyElementAtPercent:_SplitHashSegments(text)
  local segments = {}
  local start_index = 1
  while true do
    local hash_index = string.find(text, "#", start_index, true)
    if not hash_index then
      segments[#segments + 1] = string.sub(text, start_index)
      break
    end
    segments[#segments + 1] = string.sub(text, start_index, hash_index - 1)
    start_index = hash_index + 1
  end
  return segments
end

function ge_AnyEnemyElementAtPercent:_ParseParam(table_cfg)
  if type(table_cfg) ~= "string" then
    self:Error(string.format("\229\143\130\230\149\176\233\157\158\230\179\149\239\188\136\230\156\159\230\156\155\229\173\151\231\172\166\228\184\178\239\188\137\239\188\154%s", tostring(table_cfg)))
    return nil, nil
  end
  local param_text = table_cfg:match("^%s*(.-)%s*$")
  if "" == param_text or not string.find(param_text, "#", 1, true) then
    self:Error(string.format("\229\143\130\230\149\176\231\188\186\229\176\145 \"\231\153\190\229\136\134\230\175\148#\229\133\131\231\180\160\231\177\187\229\158\139\" \231\187\147\230\158\132\239\188\154%s", param_text))
    return nil, nil
  end
  local segments = self:_SplitHashSegments(param_text)
  local percent_text = segments[1]:match("^%s*(.-)%s*$")
  local percent = tonumber(percent_text)
  if nil == percent or percent < 0 or percent > 1 then
    self:Error(string.format("\231\153\190\229\136\134\230\175\148\233\157\158\230\179\149\239\188\140\230\156\159\230\156\155 [0, 1] \231\154\132\229\176\143\230\149\176\239\188\154%s", param_text))
    return nil, nil
  end
  local element_types = {}
  local seen_types = {}
  for index = 2, #segments do
    local type_text = segments[index]:match("^%s*(.-)%s*$")
    if "" == type_text or not string.match(type_text, "^%d+$") then
      self:Error(string.format("\229\133\131\231\180\160\231\177\187\229\158\139\233\157\158\230\179\149\239\188\140\230\156\159\230\156\155\230\149\180\230\149\176 0-6\239\188\154%s", param_text))
      return nil, nil
    end
    local element_type = tonumber(type_text)
    if element_type < ELEMENT_TYPE_MIN or element_type > ELEMENT_TYPE_MAX then
      self:Error(string.format("\229\133\131\231\180\160\231\177\187\229\158\139\232\182\133\229\135\186 ESPElementStateType \232\140\131\229\155\180 0-6\239\188\154%s", param_text))
      return nil, nil
    end
    if not seen_types[element_type] then
      seen_types[element_type] = true
      element_types[#element_types + 1] = element_type
    end
  end
  if 0 == #element_types then
    self:Error(string.format("\229\143\130\230\149\176\231\188\186\229\176\145\229\133\131\231\180\160\231\177\187\229\158\139\239\188\154%s", param_text))
    return nil, nil
  end
  return percent, element_types
end

function ge_AnyEnemyElementAtPercent:Subscribe(subscription_id, table_cfg)
  local percent, element_types = self:_ParseParam(table_cfg)
  if nil == percent or nil == element_types then
    return
  end
  self._subscriptions[#self._subscriptions + 1] = {
    subscription_id = subscription_id,
    percent = percent,
    element_types = element_types
  }
end

function ge_AnyEnemyElementAtPercent:UnSubscribe(subscription_id)
  local subscriptions = self._subscriptions
  for index = #subscriptions, 1, -1 do
    if subscriptions[index].subscription_id == subscription_id then
      table.remove(subscriptions, index)
      return
    end
  end
end

function ge_AnyEnemyElementAtPercent:OnActivate()
  self.Super.Super.OnActivate(self)
  if 0 == #self._subscriptions then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\230\149\140\228\186\186\229\133\131\231\180\160\232\147\132\231\167\175\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  self._battle_field_module = self:GetOtherSubModule("BattleFieldModule")
  if not self._battle_field_module then
    self:Warning("\230\149\140\228\186\186\229\133\131\231\180\160\232\147\132\231\167\175\228\186\139\228\187\182\229\144\175\229\138\168\229\164\177\232\180\165\239\188\154BattleFieldModule \228\184\141\229\173\152\229\156\168")
    return
  end
  self._start_battle_field_handle = self._battle_field_module:RegisterOnStartBattleField(self, self.OnEnterBattleField)
  self._finish_battle_field_handle = self._battle_field_module:RegisterOnFinishBattleField(self, self.OnFinishBattleField)
end

function ge_AnyEnemyElementAtPercent:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self._battle_field_module then
    if self._start_battle_field_handle then
      self._battle_field_module:UnregisterOnStartBattleField(self._start_battle_field_handle)
    end
    if self._finish_battle_field_handle then
      self._battle_field_module:UnregisterOnFinishBattleField(self._finish_battle_field_handle)
    end
  end
  self._start_battle_field_handle = nil
  self._finish_battle_field_handle = nil
  self._battle_field_module = nil
  self:_StopTick()
end

function ge_AnyEnemyElementAtPercent:OnEnterBattleField(_battle_field_key)
  if not self.isActive then
    return
  end
  self:_StartTick()
end

function ge_AnyEnemyElementAtPercent:OnFinishBattleField(_battle_field_key)
  if not self.isActive then
    return
  end
  self:_StopTick()
end

function ge_AnyEnemyElementAtPercent:_StartTick()
  if self._fast_core_tick_handle then
    return
  end
  self._fast_core_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function ge_AnyEnemyElementAtPercent:_StopTick()
  if self._fast_core_tick_handle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._fast_core_tick_handle)
    self._fast_core_tick_handle = nil
  end
  self._character_info_facade = nil
end

function ge_AnyEnemyElementAtPercent:_GetCharacterInfoFacade()
  if self._character_info_facade then
    return self._character_info_facade
  end
  if not (UE and UE.USPGameSystemManager and UE.USPCharacterInfoFacade) or not _SP.OwningGameInstance then
    return nil
  end
  local manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if not manager then
    return nil
  end
  self._character_info_facade = manager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  return self._character_info_facade
end

function ge_AnyEnemyElementAtPercent:_IsAnyListedElementAtPercent(facade, percent, element_types)
  for index = 1, #element_types do
    if facade:IsAnyEnemyElementAtPercent_CPP(element_types[index], percent) then
      return true
    end
  end
  return false
end

function ge_AnyEnemyElementAtPercent:OnFastCoreTick()
  if not self.isActive or 0 == #self._subscriptions then
    return
  end
  local facade = self:_GetCharacterInfoFacade()
  if not facade then
    return
  end
  local hit_subscription_ids = {}
  for index = 1, #self._subscriptions do
    local subscription = self._subscriptions[index]
    if self:_IsAnyListedElementAtPercent(facade, subscription.percent, subscription.element_types) then
      hit_subscription_ids[#hit_subscription_ids + 1] = subscription.subscription_id
    end
  end
  for index = 1, #hit_subscription_ids do
    local subscription_id = hit_subscription_ids[index]
    self:NotifyListeners(subscription_id)
    self:Log(string.format("\230\149\140\228\186\186\229\133\131\231\180\160\232\147\132\231\167\175\232\190\190\230\160\135 %s", self:GetSubscriptionLogContext(subscription_id)))
    self:UnSubscribe(subscription_id)
  end
end

function ge_AnyEnemyElementAtPercent:Cleanup()
  self.Super.Super.Cleanup(self)
  self._subscriptions = {}
  self._character_info_facade = nil
end

return ge_AnyEnemyElementAtPercent
