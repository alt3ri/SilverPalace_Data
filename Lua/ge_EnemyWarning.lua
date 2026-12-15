local ge_EnemyWarning = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local eEEnemyWarningGuideType = _SP.DataManager.DataEnumTypeConfig.EEnemyWarningGuideType

function ge_EnemyWarning:OnInitialize()
  self._warning_type_to_subscriptions = {}
  self._battle_monster_module = nil
end

function ge_EnemyWarning:Subscribe(subscription_id, table_cfg)
  local _task_step_id = tonumber(table_cfg) or 0
  if not self._warning_type_to_subscriptions[_task_step_id] then
    self._warning_type_to_subscriptions[_task_step_id] = {}
  end
  t_insert(self._warning_type_to_subscriptions[_task_step_id], subscription_id)
end

function ge_EnemyWarning:UnSubscribe(subscription_id)
  for warning_type, subscription_ids in pairs(self._warning_type_to_subscriptions) do
    for i, id in ipairs(subscription_ids) do
      if id == subscription_id then
        table.remove(subscription_ids, i)
        if 0 == #subscription_ids then
          self._warning_type_to_subscriptions[warning_type] = nil
        end
        return
      end
    end
  end
end

function ge_EnemyWarning:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._warning_type_to_subscriptions) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\230\149\140\228\186\186\233\162\132\232\173\166\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterModule then
    self:Warning("\230\151\160\230\179\149\232\142\183\229\143\150BattleMonsterSubModule,\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\230\179\149\230\173\163\229\184\184\229\183\165\228\189\156")
    return
  end
  self._battle_monster_module = BattleMonsterModule
  self._fast_core_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self._warning_type_to_function = {
    [eEEnemyWarningGuideType.Red] = function()
      return self._battle_monster_module:GetIsWarningRed(1)
    end,
    [eEEnemyWarningGuideType.Blue] = function()
      return self._battle_monster_module:GetIsWarningBlue(1)
    end,
    [eEEnemyWarningGuideType.Yellow] = function()
      return self._battle_monster_module:GetIsWarningYellow(1)
    end
  }
  self._battle_monster_module:SetIsNewTutorial(true, 1)
end

function ge_EnemyWarning:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if self._battle_monster_module then
    self._battle_monster_module:SetIsNewTutorial(false, 1)
    self._battle_monster_module = nil
  end
  if self._fast_core_tick_handle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._fast_core_tick_handle)
    self._fast_core_tick_handle = nil
  end
end

function ge_EnemyWarning:OnFastCoreTick()
  if not self.isActive or not self._battle_monster_module then
    return
  end
  local to_remove_warning_type = {}
  for warning_type, subscription_ids in pairs(self._warning_type_to_subscriptions) do
    local warning_func = self._warning_type_to_function[warning_type]
    local is_warning = warning_func and warning_func() or false
    if is_warning then
      for _, subscription_id in ipairs(subscription_ids) do
        self:NotifyListeners(subscription_id)
        self:Log(string.format("\230\149\140\228\186\186\233\162\132\232\173\166\232\167\166\229\143\145 warning_type[%d] %s", warning_type, self:GetSubscriptionLogContext(subscription_id)))
      end
      t_insert(to_remove_warning_type, warning_type)
    end
  end
  for _, warning_type in ipairs(to_remove_warning_type) do
    self._warning_type_to_subscriptions[warning_type] = nil
  end
end

function ge_EnemyWarning:Cleanup()
  self.Super.Super.Cleanup(self)
  self._warning_type_to_subscriptions = {}
end

return ge_EnemyWarning
