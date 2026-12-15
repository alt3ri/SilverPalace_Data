local entity_BattleField_AshleyBossWar = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField")

function entity_BattleField_AshleyBossWar:InitializeBattleFieldData()
  self.BattleHealthChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BattleFieldConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable, self.BattleFieldID)
  self.OnHealthChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnStunPercentChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnStunTimePercentChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnUINameIDChange = _SP.DeclarationUtil.LuaDelegate()
  self.MaxHealth = 0
  self.LastHealth = 0
  self.HasShowHealthWidget = false
  self.UINameID = -1
end

function entity_BattleField_AshleyBossWar:UnInitializeBattleFieldData()
  if self.BattleHealthChangeDelegate ~= nil then
    if self.MaxHealth > 0 then
      self.BattleHealthChangeDelegate:Broadcast(self.LastHealth, self.LastHealth, self.MaxHealth)
    else
      self.BattleHealthChangeDelegate:Broadcast(0, 0, 0)
    end
    self.BattleHealthChangeDelegate:RemoveAll()
  end
  self.BattleHealthChangeDelegate = nil
  self.OnHealthChange:UnBind()
  self.OnStunPercentChange:UnBind()
  self.OnStunTimePercentChange:UnBind()
end

function entity_BattleField_AshleyBossWar:RegisterBattleHealthChangeDelegate(luaobj, callback)
  if self.BattleHealthChangeDelegate ~= nil then
    return self.BattleHealthChangeDelegate:Register(luaobj, callback)
  end
  return nil
end

function entity_BattleField_AshleyBossWar:UnRegisterBattleHealthChangeDelegate(InEventID)
  if self.BattleHealthChangeDelegate ~= nil then
    return self.BattleHealthChangeDelegate:UnRegister(InEventID)
  end
end

function entity_BattleField_AshleyBossWar:OnTick(DeltaTime)
  if self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField() == nil then
    return
  end
  if nil ~= self.battlefield_ashley then
    if nil == self.MaxHealth or self.MaxHealth <= 0 then
      self.MaxHealth = self.battlefield_ashley:GetMaxBossHealth_Lua()
    end
    local NowHealth = self.battlefield_ashley:GetCurrentBossHealth_Lua()
    if self.LastHealth <= 0 then
      self.LastHealth = self.MaxHealth
    end
    if self.LastHealth ~= NowHealth then
      self.BattleHealthChangeDelegate:Broadcast(self.LastHealth, NowHealth, self.MaxHealth)
      self.LastHealth = NowHealth
      self.OnHealthChange:ExecuteIfBind()
    end
    local NowState = self.battlefield_ashley:GetWarState()
    if self.BossWarState ~= NowState then
      if NowState == _SP.DataManager.DataEnumTypeConfig.AshleyBossWarStateEnum.StartWar then
        self:OperateAshleyBossWarHealthBarWidget(true)
        self:InitAshleyElementStateShowList()
      end
      self.OnBossWarStateChange:ExecuteIfBind(NowState)
      self.BossWarState = NowState
    end
  end
  local StunBarData = self.battlefield_ashley and self.battlefield_ashley:ConsumeStunBarData()
  if StunBarData and StunBarData.bChanged then
    self.OnStunPercentChange:ExecuteIfBind()
    self.OnStunTimePercentChange:ExecuteIfBind()
  end
end

function entity_BattleField_AshleyBossWar:StartBattleField()
  self.OnBossWarStateChange = _SP.DeclarationUtil.LuaDelegate()
  if self.BattleFieldSystem ~= nil and nil ~= self.BattleFieldSystem.UEBattleFieldSystem then
    self.battlefield_ashley = self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField()
    if nil ~= self.battlefield_ashley then
      self.LastHealth = self.MaxHealth
      self.BossWarState = self.battlefield_ashley:GetWarState()
    end
  end
end

function entity_BattleField_AshleyBossWar:InitAshleyElementStateShowList()
  if self.battlefield_ashley ~= nil then
    self.ElementStateShowList = self.battlefield_ashley.AshleyElementStateShowList
  end
end

function entity_BattleField_AshleyBossWar:GetAllEnterFinalStateEvent()
  if self.battlefield_ashley ~= nil and self.battlefield_ashley.GetAllEnterFinalStateEvent then
    return self.battlefield_ashley:GetAllEnterFinalStateEvent()
  end
  return nil
end

function entity_BattleField_AshleyBossWar:GetAshleyElementStateShowList()
  return self.ElementStateShowList
end

function entity_BattleField_AshleyBossWar:OnBattleFieldFinish()
  if self.battlefield_ashley ~= nil then
    self.LastHealth = self.battlefield_ashley:GetCurrentBossHealth_Lua()
    self.OnHealthChange:ExecuteIfBind()
  end
  self.OnBossWarStateChange:UnBind()
  self.ElementStateShowList = nil
  self:OperateAshleyBossWarHealthBarWidget(false)
  self.battlefield_ashley = nil
end

function entity_BattleField_AshleyBossWar:GetStunPercent()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetStunPercent()
  else
    return 1
  end
end

function entity_BattleField_AshleyBossWar:GetStunRemainingTimePercent()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetStunRemainingTimePercent()
  else
    return 0
  end
end

function entity_BattleField_AshleyBossWar:GetHealthPercent()
  local tmp_percent = self.LastHealth / self.MaxHealth
  if tmp_percent < 0.0 then
    tmp_percent = 0
  elseif tmp_percent > 1.0 then
    tmp_percent = 1.0
  end
  return tmp_percent
end

function entity_BattleField_AshleyBossWar:GetAslsyHP()
  return self.LastHealth
end

function entity_BattleField_AshleyBossWar:GetAslsyMaxHP()
  return self.MaxHealth
end

function entity_BattleField_AshleyBossWar:IsCarriageReisdent()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsCarriageReisdent()
  end
  return false
end

function entity_BattleField_AshleyBossWar:GetIsExecutedBtnVisible()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetIsExecutedBtnVisible()
  end
  return false
end

function entity_BattleField_AshleyBossWar:GetExecuteBeParriedPercentage()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetExecuteBeParriedPercentage()
  end
  return 0
end

function entity_BattleField_AshleyBossWar:GetElementStateShowList()
  return self.ElementStateShowList
end

function entity_BattleField_AshleyBossWar:CanBeExecuted()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:CanBeExecuted()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsRecoveringWeak()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsRecoveringWeak()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsStun()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsStun()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsNormalWeak()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsNormalWeak()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsPursueDamageActive()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsPursueDamageActive()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsHardLockTarget()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:bIsHardLockTarget()
  end
  return false
end

function entity_BattleField_AshleyBossWar:GetBuffDisplayList()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley.BuffDisplayList
  end
  return nil
end

function entity_BattleField_AshleyBossWar:OperateAshleyBossWarHealthBarWidget(bOpen)
  local BattleFieldSystem = self.BattleFieldSystem
  if not BattleFieldSystem then
    return
  end
  local ParentSubModule = BattleFieldSystem.ParentSubModule
  if not ParentSubModule then
    return
  end
  local sm = ParentSubModule:GetOtherSubModule("BossHealthBarUI")
  if not sm then
    return
  end
  if bOpen then
    sm:OpenAshleyBossWarBossHealthWidget()
  else
    sm:CloseAshleyBossWarBossHealthWidget()
  end
end

function entity_BattleField_AshleyBossWar:GetWeakMaxAttackedCount()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetWeakMaxAttackedCount()
  end
  return 0
end

function entity_BattleField_AshleyBossWar:GetStaggerTriggerCount()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetStaggerTriggerCount()
  end
  return 0
end

function entity_BattleField_AshleyBossWar:GetUIName()
  local MonsterInfoID = -1
  if not self.battlefield_ashley then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName self.battlefield_ashley is nil !")
    return "NAME_None"
  end
  if self.battlefield_ashley ~= nil then
    MonsterInfoID = self.battlefield_ashley:GetAshleyMonsterInfoID()
  end
  if not MonsterInfoID then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName GetAshleyMonsterInfoID error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  local BattleFieldSystem = self.BattleFieldSystem
  if not BattleFieldSystem then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName BattleFieldSystem error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  local ParentSubModule = BattleFieldSystem.ParentSubModule
  if not ParentSubModule then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName ParentSubModule error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  local BattleMonster = ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonster then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName GetOtherSubModule BattleMonsterSubModule error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  if MonsterInfoID <= 0 then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName MonsterInfoID is invalid ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  local MonsterInfo = BattleMonster:GetMonsterInfoByMonsterInfoID(MonsterInfoID)
  if not MonsterInfo then
    _SP.Logger.LogError("entity_BattleField_AshleyBossWar:GetUIName  GetMonsterInfoByMonsterInfoID error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  else
    return MonsterInfo.Name
  end
end

function entity_BattleField_AshleyBossWar:GetAshleyHealthBarStyleID()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:GetAshleyHealthBarStyleID()
  end
  return -1
end

function entity_BattleField_AshleyBossWar:GetHealthBarWidget()
  return "UMG_Boss_HealthWidget"
end

function entity_BattleField_AshleyBossWar:IsHPLocked()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsHPLocked()
  end
  return false
end

function entity_BattleField_AshleyBossWar:IsStunValueLocked()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:IsStunValueLocked()
  end
  return false
end

function entity_BattleField_AshleyBossWar:CanNotStun()
  if self.battlefield_ashley ~= nil then
    return self.battlefield_ashley:CanNotStun()
  end
  return false
end

return entity_BattleField_AshleyBossWar
