local s_UIController_ReactorSystem_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UIController_ReactorSystem_New:OnConstruct()
  self.OnReactorValueChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnReactorActiveChange = _SP.DeclarationUtil.LuaDelegate()
  self.MaxReactorValue = 0
  self.CurReactorValue = -1
  self.CurTeamReactorValueMap = {}
end

function s_UIController_ReactorSystem_New:OnInitialize(WaitingList)
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  end
end

function s_UIController_ReactorSystem_New:OnActive()
  self:UpdateTeamReactorValue()
  self:ShowByWorldState(_SP.WorldStateSystem:GetCurrentWorldState())
end

function s_UIController_ReactorSystem_New:OnUnInitialize()
  self.CharacterInfo = nil
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
end

function s_UIController_ReactorSystem_New:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_UIController_ReactorSystem_New:OnLeaveWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_UIController_ReactorSystem_New:ShowByWorldState(WorldState)
  if not self.CharacterInfo then
    self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  end
  local showtbl = {
    [UE.EWorldState.EWS_Normal] = 2,
    [UE.EWorldState.EWS_Fight] = 2
  }
  if 1 == showtbl[WorldState] then
    self.CurWorldState = false
  elseif 2 == showtbl[WorldState] then
    self.CurWorldState = true
  else
    self.CurWorldState = false
  end
  self:UpdateReactor()
end

function s_UIController_ReactorSystem_New:OnCoreTick()
  if not self.CurWorldState then
    return
  end
  self:UpdateReactor()
end

function s_UIController_ReactorSystem_New:UpdateReactor()
  if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    return
  end
  if not self.CharacterInfo then
    _SP.Logger.LogWarn("s_UIController_ReactorSystem_New:OnCoreTick CharacterInfo is nil")
    return
  end
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.CharacterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return
  end
  local MaxValue = reactorTemp.CONST_MAX
  if MaxValue <= 0 then
    return
  end
  if MaxValue ~= self.MaxReactorValue then
    self.MaxReactorValue = MaxValue
  end
  local CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  if not CurRoleIndex then
    return
  end
  local LastRoleIndex = self.CurRoleIndex
  local IsRoleChanged = CurRoleIndex ~= LastRoleIndex
  local CurValue = IsRoleChanged and reactorResult.RRP_TeamElementEnergy:Find(CurRoleIndex) or reactorResult.RRP_TotalAmount
  if nil == CurValue then
    return
  end
  local IsActiveReactor
  local ChangeType = self.SubModuleConfig.EReactorChangeType.ValueChanged
  if IsRoleChanged then
    local LastOldRoleValue = self.CurTeamReactorValueMap[LastRoleIndex] or 0
    if self:IsValueMax(LastOldRoleValue, MaxValue) and not self:IsValueMax(CurValue, MaxValue) and self:IsFightStatus() then
      ChangeType = self.SubModuleConfig.EReactorChangeType.RoleChangedDepleted
      IsActiveReactor = false
      self:PrintTiggerLog(CurValue, nil, CurRoleIndex, ChangeType, reactorResult)
    else
      ChangeType = self.SubModuleConfig.EReactorChangeType.RoleChanged
      if not self:IsValueMax(LastOldRoleValue, MaxValue) and self:IsValueMax(CurValue, MaxValue) then
        IsActiveReactor = true
      end
    end
  elseif CurValue ~= self.CurReactorValue then
    local LastValue = self.CurTeamReactorValueMap[CurRoleIndex] or 0
    if not self:IsValueMax(LastValue, MaxValue) and self:IsValueMax(CurValue, MaxValue) then
      ChangeType = self.SubModuleConfig.EReactorChangeType.Activated
      IsActiveReactor = true
      self:PrintTiggerLog(CurValue, LastValue, CurRoleIndex, ChangeType, reactorResult)
    elseif self:IsValueMax(LastValue, MaxValue) and not self:IsValueMax(CurValue, MaxValue) then
      ChangeType = self.SubModuleConfig.EReactorChangeType.Depleted
      IsActiveReactor = false
      self:PrintTiggerLog(CurValue, LastValue, CurRoleIndex, ChangeType, reactorResult)
    end
  end
  if IsRoleChanged or CurValue ~= self.CurReactorValue then
    self.CurReactorValue = CurValue
    self.CurRoleIndex = CurRoleIndex
    self.CurTeamReactorValueMap[CurRoleIndex] = CurValue
    self.OnReactorValueChange:ExecuteIfBind(CurValue, MaxValue, CurRoleIndex, ChangeType)
  end
  if nil ~= IsActiveReactor and self:IsFightStatus() then
    self.OnReactorActiveChange:ExecuteIfBind(IsActiveReactor)
  end
end

function s_UIController_ReactorSystem_New:PrintTiggerLog(CurValue, LastValue, CurRoleIndex, ChangeType, reactorResult)
  _SP.Logger.Log("s_UIController_ReactorSystem_New LuaValue \226\128\148\226\128\148 ChangeType =", ChangeType, "CurRoleIndex =", CurRoleIndex, "CurValue =", CurValue, "LastValue =", LastValue)
  _SP.Logger.Log("s_UIController_ReactorSystem_New C++Value \226\128\148\226\128\148 TeamElementEnergy =", reactorResult.RRP_TeamElementEnergy:Find(CurRoleIndex), "TotalAmount =", reactorResult.RRP_TotalAmount)
end

function s_UIController_ReactorSystem_New:UpdateTeamReactorValue()
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailModule then
    local CurrentTeamList = PlayerDetailModule:GetCurrentTeamList() or {}
    local RealIndex = 0
    for SlotIndex = 1, 4 do
      local RoleID = CurrentTeamList[SlotIndex]
      if RoleID and 0 ~= RoleID then
        RealIndex = RealIndex + 1
        self.CurTeamReactorValueMap[RealIndex] = self:GetTeamReactorValueBySlotIndex(RealIndex)
      end
    end
  else
    for SlotIndex = 1, 4 do
      self.CurTeamReactorValueMap[SlotIndex] = 0
    end
  end
end

function s_UIController_ReactorSystem_New:IsValueMax(Value, MaxValue)
  return math.abs(Value - MaxValue) <= 1.0E-4
end

function s_UIController_ReactorSystem_New:IsFightStatus()
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  return CurrentWorldState == UE.EWorldState.EWS_Fight
end

function s_UIController_ReactorSystem_New:RegisterOnReactorValueChange(LuaObject, CallBackFunc, ...)
  self.OnReactorValueChange:Bind(LuaObject, CallBackFunc, ...)
end

function s_UIController_ReactorSystem_New:UnRegisterOnReactorValueChange()
  self.OnReactorValueChange:UnBind()
end

function s_UIController_ReactorSystem_New:RegisterOnReactorActiveChange(LuaObject, CallBackFunc, ...)
  self.OnReactorActiveChange:Bind(LuaObject, CallBackFunc, ...)
end

function s_UIController_ReactorSystem_New:UnRegisterOnReactorActiveChange()
  self.OnReactorActiveChange:UnBind()
end

function s_UIController_ReactorSystem_New:GetTeamReactorValueBySlotIndex(Index)
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.CharacterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return 0
  end
  local CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  if CurRoleIndex == Index then
    return reactorResult.RRP_TotalAmount
  end
  return reactorResult.RRP_TeamElementEnergy:Find(Index)
end

function s_UIController_ReactorSystem_New:GetReactorPredictValueAndReactorThirdLevel()
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.CharacterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return 0, 0, false
  end
  return reactorStatic.ChargeThirdStepThreshold, 0, false
end

function s_UIController_ReactorSystem_New:OnGetReactorCurSumValue()
  if _SP.ModuleManager.CurrentModule.ModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return self.CurReactorValue, self.MaxReactorValue
  end
  local isAlive, reactorTemp, reactorResult, reactorStatic = self.CharacterInfo:GetElementTemporalParams_CPP()
  if not isAlive then
    return 0, 0
  end
  local MaxReactorValue = reactorTemp.CONST_MAX
  if MaxReactorValue <= 0 then
    return 0, 0
  end
  local value1, value2 = reactorTemp.Value_1, reactorTemp.Value_2
  local CurSumValue = 0
  for i = 1, 7 do
    local e1 = value1:Get(i) or 0
    local e2 = value2:Get(i) or 0
    CurSumValue = CurSumValue + e1 + e2
  end
  return CurSumValue, MaxReactorValue
end

return s_UIController_ReactorSystem_New
