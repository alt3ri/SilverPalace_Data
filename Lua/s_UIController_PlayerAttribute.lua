local s_UIController_PlayerAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UIController_PlayerAttribute:OnConstruct()
  self.OnHpChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnCurRoleHpChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWhiteHPChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGreenHPChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRedHPChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRoleShieldChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRoleShieldBrokenInDamageDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TimerEvent_HitBlood = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_HitBlood:Bind(self, self.OnHitBloodChange)
  self.TimerEvent_AddBlood = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_AddBlood:Bind(self, self.OnAddBloodChange)
  self.curRoleIndex = 1
  self.curHealth = 0
  self.lastHealth = {}
  self.maxHp = 0
  self.curWorldState = false
  self.roleBloodTypeTable = {}
  self.curShield = 0
  self.bIsShieldBrokenInDamage = false
  self._hp_percent_diff_map = {}
  self.OnHPPercentChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_UIController_PlayerAttribute:OnInitialize(waitingList)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("s_UIController_PlayerAttribute : RoleManagerModule is nil")
    return
  end
  self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if self.CharacterOperatorSystem then
    self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
  end
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
    if CharacterDataSystem then
      self.HPChangeEventID = CharacterDataSystem:RegisterOnHPChange(self, self.OnCharacterHPChanged)
      local Attr_Enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
      for _, character_data in pairs(CharacterDataSystem:GetCharacterList()) do
        local attribute_data_map = CharacterDataSystem:GetCharacterAttributes(character_data.inst_id)
        if nil ~= attribute_data_map then
          local cur_hp = attribute_data_map[Attr_Enum.HP]
          local max_hp = attribute_data_map[Attr_Enum.MAXHP]
          self:OnCharacterHPChanged(character_data.inst_id, nil ~= cur_hp and cur_hp:GetValue() or 0, nil ~= max_hp and max_hp:GetValue() or 1)
        end
      end
    end
  end
  if self.CharacterOperatorSystem then
    self.curRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  end
end

function s_UIController_PlayerAttribute:OnUnInitialize()
  self.curHealth = 0
  self.curShield = 0
  self.bIsShieldBrokenInDamage = false
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
    self.OnRoleChangedHandle = nil
  end
  if nil ~= self.TimerEvent_HitBlood then
    self.TimerEvent_HitBlood:UnBind()
    self.TimerEvent_HitBlood:Reset()
    self.TimerEvent_HitBlood = nil
  end
  if nil ~= self.TimerEvent_AddBlood then
    self.TimerEvent_AddBlood:UnBind()
    self.TimerEvent_AddBlood:Reset()
    self.TimerEvent_AddBlood = nil
  end
  if self.HPChangeEventID then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
      if CharacterDataSystem then
        CharacterDataSystem:UnRegisterOnHPChange(self.HPChangeEventID)
      end
    end
  end
end

function s_UIController_PlayerAttribute:RegisterOnCurRoleHpChange(luaobject, callback, ...)
  return self.OnCurRoleHpChange:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnCurRoleHpChange(bindId)
  self.OnCurRoleHpChange:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:RegisterOnWhiteHPChanged(luaobject, callback, ...)
  return self.OnWhiteHPChanged:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnWhiteHPChanged(bindId)
  self.OnWhiteHPChanged:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:RegisterOnGreenHPChanged(luaobject, callback, ...)
  return self.OnGreenHPChanged:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnGreenHPChanged(bindId)
  self.OnGreenHPChanged:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:RegisterOnRedHPChanged(luaobject, callback, ...)
  return self.OnRedHPChanged:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnRedHPChanged(bindId)
  self.OnRedHPChanged:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:RegisterOnRoleShieldChanged(luaobject, callback, ...)
  return self.OnRoleShieldChanged:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnRoleShieldChanged(bindId)
  self.OnRoleShieldChanged:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:RegisterOnRoleShieldBroken(luaobject, callback, ...)
  return self.OnRoleShieldBrokenInDamageDelegate:Register(luaobject, callback, ...)
end

function s_UIController_PlayerAttribute:UnRegisterOnRoleShieldBroken(bindId)
  self.OnRoleShieldBrokenInDamageDelegate:UnRegister(bindId)
end

function s_UIController_PlayerAttribute:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_UIController_PlayerAttribute:OnLeaveWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_UIController_PlayerAttribute:OnActive()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  self:OnGetRoleBloodTypeTable()
end

function s_UIController_PlayerAttribute:OnGetRoleBloodTypeTable()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.Log("s_UIController_PlayerAttribute : PlayerDetailDataModule is nil")
    return
  end
  local CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not CharacterDataSystem then
    _SP.Logger.LogWarn("s_UIController_PlayerAttribute : CharacterDataSystem is nil")
    return
  end
  local currentTeamList = CharacterDataSystem:GetCurrentTeamList()
  if not currentTeamList or 0 == #currentTeamList then
    _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:GetCurrentTeamList roleList is nil"))
    return
  end
  local roleList = {}
  for k, v in pairs(currentTeamList) do
    if v and 0 ~= v then
      roleList[#roleList + 1] = v
    end
  end
  local Len = #roleList
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil ~= CharacterInfo then
    for i = 1, Len do
      local roleID = roleList[i]
      local bHasBloodType, roleBloodType = CharacterInfo:GetCharacterBloodType(roleID)
      if bHasBloodType then
        self.roleBloodTypeTable[roleID] = roleBloodType
      else
        _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:GetCharacterBloodType bHasBloodType false roleID %d is nil", roleID))
      end
    end
  end
end

function s_UIController_PlayerAttribute:GetRoleBloodType()
  return self.roleBloodTypeTable
end

function s_UIController_PlayerAttribute:ShowByWorldState(WorldState)
  local showtbl = {
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Fight] = 2
  }
  if 1 == showtbl[WorldState] then
    self.curWorldState = false
    self:OnGetCharacterHealth()
    self:OnGetRoleShield()
  elseif 2 == showtbl[WorldState] then
    self.curWorldState = true
  else
    self.curWorldState = false
  end
end

function s_UIController_PlayerAttribute:OnRoleChanged(curRoleIndex)
  self.curRoleIndex = curRoleIndex
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:OnRoleChanged CharacterInfo is nil"))
    return
  end
  local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(curRoleIndex - 1)
  self.curHealth = curHealth
  self.maxHp = maxHealth
  local bHas, curShield = CharacterInfo:GetCharacterShieldInfo(curRoleIndex - 1)
  self.curShield = bHas and curShield or 0
  self.OnWhiteHPChanged:Broadcast(curHealth, maxHealth)
  self.OnGreenHPChanged:Broadcast(0, maxHealth)
  self.OnRedHPChanged:Broadcast(0, maxHealth)
  self.OnRoleShieldChanged:Broadcast(curShield)
end

function s_UIController_PlayerAttribute:GetCurMaxHp()
  return self.curHealth, self.maxHp
end

function s_UIController_PlayerAttribute:GetCurShield()
  return self.curShield
end

function s_UIController_PlayerAttribute:OnHitBloodChange()
  self.OnRedHPChanged:Broadcast(self.curHealth, self.maxHp)
end

function s_UIController_PlayerAttribute:OnAddBloodChange()
  self.OnWhiteHPChanged:Broadcast(self.curHealth, self.maxHp)
end

function s_UIController_PlayerAttribute:GetHPPercentDiff(inst_id)
  local hp_percent_diff = self._hp_percent_diff_map[inst_id]
  return nil ~= hp_percent_diff and math.abs(hp_percent_diff.now - hp_percent_diff.before) >= 0.01 and hp_percent_diff or nil
end

function s_UIController_PlayerAttribute:ClearHPPercentDiff()
  for _, hp_percent_diff in pairs(self._hp_percent_diff_map) do
    hp_percent_diff.before = hp_percent_diff.now
  end
end

function s_UIController_PlayerAttribute:OnCharacterHPChanged(inst_id, cur_hp, max_hp)
  local hp_percent = cur_hp / max_hp
  local hp_percent_diff = self._hp_percent_diff_map[inst_id]
  if nil ~= hp_percent_diff then
    local diff = hp_percent - hp_percent_diff.before
    hp_percent_diff.before = hp_percent_diff.now
    hp_percent_diff.now = hp_percent
    if math.abs(diff) >= 0.01 then
      self.OnHPPercentChanged:Broadcast(hp_percent_diff)
    end
  else
    self._hp_percent_diff_map[inst_id] = {
      inst_id = inst_id,
      before = hp_percent,
      now = hp_percent
    }
  end
  self:OnGetCharacterHealth()
end

function s_UIController_PlayerAttribute:OnGetCharacterHealth()
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:OnCoreTick CharacterInfo is nil"))
    return
  end
  local _, roleNum = CharacterInfo:GetCharacterRoleNumber()
  if roleNum > 0 then
    for i = 1, roleNum do
      local index = i - 1
      local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(index)
      if bHas then
        if self.lastHealth[i] ~= curHealth then
          self.OnHpChange:ExecuteIfBind(i, curHealth, maxHealth, self.lastHealth[i])
          self.lastHealth[i] = curHealth
        end
        if index == self.curRoleIndex - 1 then
          if self.maxHp ~= maxHealth then
            self.maxHp = maxHealth
          end
          if self.curHealth ~= curHealth then
            self.OnCurRoleHpChange:Broadcast(curHealth, maxHealth)
            self.OnWhiteHPChanged:Broadcast(curHealth, maxHealth)
            self.OnGreenHPChanged:Broadcast(0, maxHealth)
            self.OnRedHPChanged:Broadcast(0, maxHealth)
            self.curHealth = curHealth
          end
        end
      end
    end
  end
end

function s_UIController_PlayerAttribute:OnGetRoleHealth(CharacterInfo, roleNum)
  CharacterInfo = CharacterInfo or UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:OnCoreTick CharacterInfo is nil"))
    return
  end
  if nil == roleNum then
    local _, currentRoleNum = CharacterInfo:GetCharacterRoleNumber()
    roleNum = currentRoleNum
  end
  if roleNum > 0 then
    for i = 1, roleNum do
      local index = i - 1
      local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(index)
      if bHas then
        if self.lastHealth[i] ~= curHealth then
          self.OnHpChange:ExecuteIfBind(i, curHealth, maxHealth, self.lastHealth[i])
          self.lastHealth[i] = curHealth
        end
        if index == self.curRoleIndex - 1 then
          self:CheckHealthState(curHealth, maxHealth)
        end
      end
    end
  end
end

function s_UIController_PlayerAttribute:OnGetRoleShield(CharacterInfo, roleNum)
  CharacterInfo = CharacterInfo or UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("s_UIController_PlayerAttribute:OnCoreTick CharacterInfo is nil"))
    return
  end
  if nil == roleNum then
    local _, currentRoleNum = CharacterInfo:GetCharacterRoleNumber()
    roleNum = currentRoleNum
  end
  local index = self.curRoleIndex - 1
  if index >= 0 and roleNum > index then
    local _, curShield = CharacterInfo:GetCharacterShieldInfo(index)
    self:CheckShieldState(curShield)
  end
  local bIsBrokenByDamage = CharacterInfo:IsTotalShieldBrokenByDamage(self.curRoleIndex - 1)
  if self.bIsShieldBrokenInDamage ~= bIsBrokenByDamage and true == bIsBrokenByDamage then
    self.OnRoleShieldBrokenInDamageDelegate:Broadcast()
  end
  self.bIsShieldBrokenInDamage = bIsBrokenByDamage
end

function s_UIController_PlayerAttribute:CheckHealthState(curHealth, maxHealth)
  if self.maxHp ~= maxHealth then
    self.maxHp = maxHealth
  end
  if self.curHealth ~= curHealth then
    if 0 == self.curHealth and self.curHealth ~= curHealth then
      self.curHealth = curHealth
      self.OnCurRoleHpChange:Broadcast(curHealth, maxHealth)
      self.OnWhiteHPChanged:Broadcast(curHealth, maxHealth)
      return
    end
    if curHealth < self.curHealth then
      self.OnCurRoleHpChange:Broadcast(curHealth, maxHealth)
      self.OnWhiteHPChanged:Broadcast(curHealth, maxHealth)
      self.OnRedHPChanged:Broadcast(self.curHealth, maxHealth)
      self.OnGreenHPChanged:Broadcast(0, maxHealth)
      self.curHealth = curHealth
      if not self.TimerEvent_HitBlood then
        return
      end
      if self.TimerEvent_AddBlood then
        local isStart = self.TimerEvent_AddBlood:IsStart()
        if isStart then
          self.TimerEvent_AddBlood:Reset()
        end
      end
      local isStart = self.TimerEvent_HitBlood:IsStart()
      if isStart then
        self.TimerEvent_HitBlood:Reset()
        self.TimerEvent_HitBlood:Start(false, 1)
      else
        self.TimerEvent_HitBlood:Start(false, 1)
      end
    elseif curHealth > self.curHealth then
      self.OnCurRoleHpChange:Broadcast(curHealth, maxHealth)
      self.OnGreenHPChanged:Broadcast(curHealth, maxHealth)
      self.OnWhiteHPChanged:Broadcast(self.curHealth, maxHealth)
      self.OnRedHPChanged:Broadcast(0, maxHealth)
      self.curHealth = curHealth
      if self.TimerEvent_HitBlood then
        local isStart = self.TimerEvent_HitBlood:IsStart()
        if isStart then
          self.TimerEvent_HitBlood:Reset()
        end
      end
      if not self.TimerEvent_AddBlood then
        return
      end
      local isStart = self.TimerEvent_AddBlood:IsStart()
      if isStart then
        self.TimerEvent_AddBlood:Reset()
        self.TimerEvent_AddBlood:Start(false, 0.2)
      else
        self.TimerEvent_AddBlood:Start(false, 0.2)
      end
    end
  end
end

function s_UIController_PlayerAttribute:CheckShieldState(curShield)
  if self.curShield ~= curShield then
    self.curShield = curShield
    self.OnRoleShieldChanged:Broadcast(curShield)
  end
end

function s_UIController_PlayerAttribute:OnCoreTick(DeltaTime)
  if not self.curWorldState then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local roleNum
  if nil ~= CharacterInfo then
    local _, currentRoleNum = CharacterInfo:GetCharacterRoleNumber()
    roleNum = currentRoleNum
  end
  self:OnGetRoleHealth(CharacterInfo, roleNum)
  self:OnGetRoleShield(CharacterInfo, roleNum)
  if self.TimerEvent_HitBlood then
    self.TimerEvent_HitBlood:TickEvent(DeltaTime)
  end
  if self.TimerEvent_AddBlood then
    self.TimerEvent_AddBlood:TickEvent(DeltaTime)
  end
end

function s_UIController_PlayerAttribute:SetCharacterShieldShowRate(rate)
  self.ShieldShowRate = rate
end

function s_UIController_PlayerAttribute:GetCharacterShieldShowRate()
  return self.ShieldShowRate or 1
end

return s_UIController_PlayerAttribute
