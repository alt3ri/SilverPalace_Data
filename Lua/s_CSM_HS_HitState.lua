local s_CSM_HS_HitState = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HS_HitState:OnConstruct(waitingList)
  self:LoadHitStateConfig()
  self.OnBeAboutToDieBegin = _SP.DeclarationUtil.LuaDelegate()
  self.OnBeAboutToDieEnd = _SP.DeclarationUtil.LuaDelegate()
  self.OnMinorInjury = _SP.DeclarationUtil.LuaDelegate()
  self.OnModerateInjury = _SP.DeclarationUtil.LuaDelegate()
  self.OnFewRecover = _SP.DeclarationUtil.LuaDelegate()
  self.OnManyRecover = _SP.DeclarationUtil.LuaDelegate()
  self.OnBurningBegin = _SP.DeclarationUtil.LuaDelegate()
  self.OnBurningBreak = _SP.DeclarationUtil.LuaDelegate()
  self.OnBurningEnd = _SP.DeclarationUtil.LuaDelegate()
  self.HitHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCharacterBeHitHealthChanged, self, self.UnderInjury)
  self.LuaHitHandle = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._InjuryCD = 0
  self._InjuryLock = true
  self._RecoverCD = 0
  self._RecoverLock = true
  self._IsDying = false
  self._HitIsOpen = false
  self._CacheHealth = 0
  self._IsBurning = false
  self._BurningTime = 0
end

function s_CSM_HS_HitState:LoadHitStateConfig()
  self.injuryCD = 1
  self.dyingLine = 0.3
  self.dyingTime = 6
  self.damageLine = 0.1
  self.moderateLine = 0.05
  self.recoverCD = 0.4
  self.fewRecoverLine = 0.1
  self.manyRecoverLine = 0.3
  self.burningTime = 1.5
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HitStateConfig)
  if nil ~= ConfigTable then
    self.injuryCD = tonumber(ConfigTable.InjuryCD)
    self.dyingLine = tonumber(ConfigTable.DyingLine)
    self.dyingTime = tonumber(ConfigTable.DyingTime)
    self.damageLine = tonumber(ConfigTable.DamageLine)
    self.moderateLine = tonumber(ConfigTable.ModerateLine)
    self.recoverCD = tonumber(ConfigTable.RecoverCD)
    self.fewRecoverLine = tonumber(ConfigTable.FewRecoverLine)
    self.manyRecoverLine = tonumber(ConfigTable.ManyRecoverLine)
  end
end

function s_CSM_HS_HitState:OnInitialize(waitingList)
  self.attributeSystem = self:GetOtherSubModule("CommonUISubModule"):GetSubModuleSystem("AttributeSystem")
  self.characterOperatorSystem = self:GetOtherSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem")
  if self.attributeSystem then
    self.BindIdHpChange = self.attributeSystem.OnCurRoleHpChange:Register(self, self.OnHealthChange)
  end
  if self.characterOperatorSystem then
    self.BindIdRoleChange = self.characterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChange)
  end
  self.enterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  local BeHitPerformanceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UBeHitPerformanceManager.StaticClass())
end

function s_CSM_HS_HitState:OnEnterWorldState(fromState, toState)
  if UE.EWorldState.EWS_Fight == toState.EWS and self._HitIsOpen == false then
    local viewModel = self.ParentSubModule:GetViewModel()
    viewModel:OpenWidget("UMG_HitState")
    self._HitIsOpen = true
  elseif UE.EWorldState.EWS_Fight ~= toState.EWS and self._HitIsOpen then
    local viewModel = self.ParentSubModule:GetViewModel()
    viewModel:CloseWidget("UMG_HitState")
    self._HitIsOpen = false
  end
end

function s_CSM_HS_HitState:OnActive()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if UE.EWorldState.EWS_Fight == WorldState and self._HitIsOpen == false then
    local viewModel = self.ParentSubModule:GetViewModel()
    viewModel:OpenWidget("UMG_HitState")
    self._HitIsOpen = true
  end
end

function s_CSM_HS_HitState:OnCoreTick(DeltaTime)
  self._InjuryCD = self._InjuryCD + DeltaTime
  if self._InjuryCD >= self.injuryCD then
    self._InjuryLock = true
  end
  self._RecoverCD = self._RecoverCD + DeltaTime
  if self._RecoverCD >= self.recoverCD then
    self._RecoverLock = true
  end
  if self._IsBurning then
    self._BurningTime = self._BurningTime + DeltaTime
    if self._BurningTime >= self.burningTime then
      self:BurningEnd()
    end
  end
end

function s_CSM_HS_HitState:UnderMinorInjury()
  if self._InjuryLock and self._HitIsOpen then
    self.OnMinorInjury:ExecuteIfBind()
    self._InjuryLock = false
    self._InjuryCD = 0
  end
end

function s_CSM_HS_HitState:UnderModerateInjury()
  if self._InjuryLock and self._HitIsOpen then
    self.OnModerateInjury:ExecuteIfBind()
    self._InjuryLock = false
    self._InjuryCD = 0
  end
end

function s_CSM_HS_HitState:UnderFewRecover()
  if self._RecoverLock and self._HitIsOpen then
    self.OnFewRecover:ExecuteIfBind()
    self._RecoverLock = false
    self._RecoverCD = 0
    if self._IsBurning then
      self:BurningBreak()
    end
  end
end

function s_CSM_HS_HitState:UnderManyRecover()
  if self._RecoverLock and self._HitIsOpen then
    self.OnManyRecover:ExecuteIfBind()
    self._RecoverLock = false
    self._RecoverCD = 0
    if self._IsBurning then
      self:BurningBreak()
    end
  end
end

function s_CSM_HS_HitState:UnderInjury(damage)
  if self.characterOperatorSystem == nil then
    return
  end
  self.LuaHitHandle:Broadcast(damage)
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local index = self.characterOperatorSystem:GetCurRoleIndex()
  local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(index - 1)
  local BeHitPerformanceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UBeHitPerformanceManager.StaticClass())
  local beHitType_CPP = BeHitPerformanceManager:GetBeHitType_CPP()
  if beHitType_CPP == UE.ESPBeHitPerformanceType.SceneBurn or 2 == beHitType_CPP then
    if not self._IsBurning then
      self:BurningBegin()
    else
      self._BurningTime = 0
    end
  else
    local damageProportion = damage / maxHealth
    if damageProportion >= self.damageLine then
      self:UnderModerateInjury()
    elseif damageProportion < self.moderateLine then
    else
      self:UnderMinorInjury()
    end
  end
end

function s_CSM_HS_HitState:OnHealthChange(curHealth, maxHealth)
  self:HealthChange(curHealth, maxHealth)
end

function s_CSM_HS_HitState:OnRoleChange(index)
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(index - 1)
  if bHas then
    self._CacheHealth = curHealth
    self:HealthChange(curHealth, maxHealth)
  end
end

function s_CSM_HS_HitState:HealthChange(curHealth, maxHealth)
  if 0 == curHealth then
    self:BeAboutToDieEnd()
    return
  end
  local health = curHealth / maxHealth
  if health > self.dyingLine and self._IsDying == true then
    self:BeAboutToDieEnd()
  elseif health < self.dyingLine and self._IsDying == false then
    self:BeAboutToDieBegin()
  end
  if 0 ~= self._CacheHealth then
    local healthVariation = (curHealth - self._CacheHealth) / maxHealth
    if healthVariation > self.manyRecoverLine then
      self:UnderManyRecover()
    elseif healthVariation > self.fewRecoverLine then
      self:UnderFewRecover()
    end
  end
  self._CacheHealth = curHealth
end

function s_CSM_HS_HitState:BeAboutToDieEnd()
  self.OnBeAboutToDieEnd:ExecuteIfBind()
  self._IsDying = false
end

function s_CSM_HS_HitState:BeAboutToDieBegin()
  self.OnBeAboutToDieBegin:ExecuteIfBind()
  self._IsDying = true
  if self._IsBurning then
    self:BurningBreak()
  end
end

function s_CSM_HS_HitState:BurningBegin()
  if self._IsDying then
    return
  end
  self._IsBurning = true
  self._BurningTime = 0
  self.OnBurningBegin:ExecuteIfBind()
end

function s_CSM_HS_HitState:BurningBreak()
  self._IsBurning = false
  self._BurningTime = 0
  self.OnBurningBreak:ExecuteIfBind()
end

function s_CSM_HS_HitState:BurningEnd()
  self._IsBurning = false
  self._BurningTime = 0
  self.OnBurningEnd:ExecuteIfBind()
end

function s_CSM_HS_HitState:OnClear(waitingList)
  if self.characterOperatorSystem then
    self.characterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.BindIdRoleChange)
  end
end

function s_CSM_HS_HitState:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.HitHandle)
  if self.attributeSystem then
    self.attributeSystem.OnCurRoleHpChange:UnRegister(self.BindIdHpChange)
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.enterWorldStateHandle)
end

return s_CSM_HS_HitState
