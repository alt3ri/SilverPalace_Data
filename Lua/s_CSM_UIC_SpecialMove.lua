local s_CSM_UIC_SpecialMove = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DelayRemoveTime = 3

function s_CSM_UIC_SpecialMove:OnConstruct(waitingList)
  self.OnHookPointSearched = _SP.DeclarationUtil.LuaDelegate()
  self.OnHookPointUnsearched = _SP.DeclarationUtil.LuaDelegate()
  self.OnHookPointValid = _SP.DeclarationUtil.LuaDelegate()
  self.OnHookPointInvalid = _SP.DeclarationUtil.LuaDelegate()
  self.OnHookPointExecuted = _SP.DeclarationUtil.LuaDelegate()
  self.TickHookPointWidget = _SP.DeclarationUtil.LuaDelegate()
  self.OnSystemActive = _SP.DeclarationUtil.LuaDelegate()
  self.CurValidHookList = {}
  self.bHasValidHook = false
  self.OnHasValidHookChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HookStateTable = {}
  self.OnHookStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelayRemoveNavPointTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.DelayRemoveNavPointTimer:Bind(self, self.CheckRemove)
  self.bOnSpecialMove = false
  self.bCoreTick = true
  _SP.Logger.LogFormat("[HookUIDebug] SystemConstruct System=%s", tostring(self))
end

function s_CSM_UIC_SpecialMove:OnInitialize(waitingList)
  local SpecialMove = self:GetOtherSubModule("SpecialMove")
  if SpecialMove then
    local SpecialMoveSystem = SpecialMove.SubSystems.SpecialMove_Manager
    if SpecialMoveSystem then
      self.SpecialMoveManager = SpecialMoveSystem:GetSPSpecialMoveManager()
    end
  end
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
  self.OperationTipController = self.ParentSubModule:GetOperationTipController("SpecialMove")
  if self.OperationTipController then
    self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.Empty)
  end
  self.SystemObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemObserverModule then
    self.OnSystemStateChangedHandle = self.SystemObserverModule:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SpecialMoveAccurate, self, self.OnSystemStateChanged)
  end
end

function s_CSM_UIC_SpecialMove:OnActive()
  self.OnSystemActive:ExecuteIfBind()
  self:InitMobileOperationController()
end

function s_CSM_UIC_SpecialMove:OnFastTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  if not self.SpecialMoveManager then
    return
  end
  while true do
    local bSuccess, InstanceID, HookPointState, UIType, WorldLocation
    bSuccess, InstanceID, HookPointState, UIType, WorldLocation = self.SpecialMoveManager:PopPendingSpecialMoveUIData_CPP()
    if bSuccess then
      local DebugOldState = self.HookStateTable[InstanceID]
      local DebugWasValid = self.CurValidHookList[InstanceID] ~= nil
      local PointData = {
        SMHook_HookableLocation = _SP.TypeConversion.toUEVector(WorldLocation),
        UIType = UIType
      }
      if 1 ~= HookPointState and self.HookStateTable[InstanceID] == nil then
        self:SetNavPoint(InstanceID, PointData)
      end
      self.HookStateTable[InstanceID] = HookPointState
      if 0 == HookPointState then
        self.OnHookPointSearched:ExecuteIfBind(InstanceID, PointData)
      elseif 1 == HookPointState then
        self.OnHookPointUnsearched:ExecuteIfBind(InstanceID, PointData)
        if self.DelayRemoveNavPointTimer:IsStart() then
          self.DelayRemoveNavPointTimer:Reset()
        end
        self.DelayRemoveNavPointTimer:Start(false, DelayRemoveTime)
      elseif 2 == HookPointState then
        self.OnHookPointValid:ExecuteIfBind(InstanceID, PointData)
        self.CurValidHookList[InstanceID] = 1
        self:CheckValidHook()
      elseif 3 == HookPointState then
        self.OnHookPointInvalid:ExecuteIfBind(InstanceID, PointData)
        self.CurValidHookList[InstanceID] = nil
        self:CheckValidHook()
      elseif 4 == HookPointState then
        self.OnHookPointExecuted:ExecuteIfBind(InstanceID, PointData)
        self.CurValidHookList[InstanceID] = nil
        self:CheckValidHook()
        if self.DelayRemoveNavPointTimer:IsStart() then
          self.DelayRemoveNavPointTimer:Reset()
        end
        self.DelayRemoveNavPointTimer:Start(false, DelayRemoveTime)
      end
      if DebugOldState ~= HookPointState or DebugWasValid ~= (self.CurValidHookList[InstanceID] ~= nil) then
        local Location = PointData.SMHook_HookableLocation
        _SP.Logger.LogFormat("[HookUIDebug] Event System=%s PointID=%s State=%s->%s UIType=%s ValidMember=%s->%s HasValid=%s CoreTick=%s Pos=(%s,%s,%s)", tostring(self), tostring(InstanceID), tostring(DebugOldState), tostring(HookPointState), tostring(UIType), tostring(DebugWasValid), tostring(self.CurValidHookList[InstanceID] ~= nil), tostring(self.bHasValidHook), tostring(self.bCoreTick), tostring(Location.X), tostring(Location.Y), tostring(Location.Z))
      end
      self.OnHookStateChanged:Broadcast(InstanceID, HookPointState, UIType)
    else
      break
    end
  end
  self.DelayRemoveNavPointTimer:TickEvent(DeltaTime)
  self.TickHookPointWidget:ExecuteIfBind(DeltaTime)
end

function s_CSM_UIC_SpecialMove:OnClear(waitingList)
  self:UnInitMobileOperationController()
end

function s_CSM_UIC_SpecialMove:OnUnInitialize()
  _SP.Logger.LogFormat("[HookUIDebug] SystemDestroy System=%s HasValid=%s", tostring(self), tostring(self.bHasValidHook))
  if self.DelayRemoveNavPointTimer ~= nil then
    self.DelayRemoveNavPointTimer:UnBind()
    self.DelayRemoveNavPointTimer:Reset()
    self.DelayRemoveNavPointTimer = nil
  end
  if self.OnSystemStateChangedHandle then
    self.SystemObserverModule:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.SpecialMoveAccurate, self.OnSystemStateChangedHandle)
    self.OnSystemStateChangedHandle = nil
  end
  if self.OperationTipController then
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
end

function s_CSM_UIC_SpecialMove:CheckValidHookNotBroadcast()
  local bHasValidHook = false
  for _, value in pairs(self.CurValidHookList) do
    bHasValidHook = true
    break
  end
  return bHasValidHook
end

function s_CSM_UIC_SpecialMove:CheckValidHook()
  local bHasValidHook = false
  for _, value in pairs(self.CurValidHookList) do
    bHasValidHook = true
    break
  end
  if self.bHasValidHook ~= bHasValidHook then
    _SP.Logger.LogFormat("[HookUIDebug] HasValidChanged System=%s Value=%s->%s", tostring(self), tostring(self.bHasValidHook), tostring(bHasValidHook))
    self.bHasValidHook = bHasValidHook
    self.OnHasValidHookChanged:Broadcast(self.bHasValidHook)
  end
end

function s_CSM_UIC_SpecialMove:SetNavPoint(InstanceID, HookPointData)
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  local NavParam = NavModule:GetNavParam()
  NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
  NavParam.WorldLocation = HookPointData.SMHook_HookableLocation
  NavParam.bAutoExitNav = false
  NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.HookPoint, InstanceID, NavParam)
  local NavPointInfo = NavModule:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.HookPoint, InstanceID)
  if NavPointInfo then
    NavPointInfo.CustomData = {
      UIType = HookPointData.UIType
    }
  end
  local Location = HookPointData.SMHook_HookableLocation
  _SP.Logger.LogFormat("[HookUIDebug] SetNav System=%s PointID=%s UIType=%s NavExists=%s Pos=(%s,%s,%s)", tostring(self), tostring(InstanceID), tostring(HookPointData.UIType), tostring(nil ~= NavPointInfo), tostring(Location.X), tostring(Location.Y), tostring(Location.Z))
end

function s_CSM_UIC_SpecialMove:CheckRemove()
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  for ID, State in pairs(self.HookStateTable) do
    if 1 == State or 4 == State then
      _SP.Logger.LogFormat("[HookUIDebug] RemoveNav System=%s PointID=%s State=%s ValidMember=%s", tostring(self), tostring(ID), tostring(State), tostring(self.CurValidHookList[ID] ~= nil))
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.HookPoint, ID)
      self.HookStateTable[ID] = nil
    end
  end
end

function s_CSM_UIC_SpecialMove:GetHookState(InstanceID)
  local HookState = self.HookStateTable[InstanceID]
  if 4 == HookState then
    return nil
  end
  return HookState
end

local SpecialMoveMap_MobileOperation = {
  [UE.ECharacterSpecialMoveState.CS_SM_HookMove] = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.SpecialMove,
  [UE.ECharacterSpecialMoveState.CS_SM_TrackFlying] = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.ExitHook,
  [UE.ECharacterSpecialMoveState.CS_SM_RapidAscent] = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.SpecialMove,
  [UE.ECharacterSpecialMoveState.CS_SM_RapidDescent] = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.SpecialMove
}
local SpecialMoveMap_OperationTipType = {
  [UE.ECharacterSpecialMoveState.CS_SM_HookMove] = _SP.DataManager.DataEnumTypeConfig.OperationType.Empty,
  [UE.ECharacterSpecialMoveState.CS_SM_TrackFlying] = _SP.DataManager.DataEnumTypeConfig.OperationType.ExitSpecialMove,
  [UE.ECharacterSpecialMoveState.CS_SM_RapidAscent] = _SP.DataManager.DataEnumTypeConfig.OperationType.SpecialMoveCanRoulette,
  [UE.ECharacterSpecialMoveState.CS_SM_RapidDescent] = _SP.DataManager.DataEnumTypeConfig.OperationType.SpecialMoveCanRoulette,
  [UE.ECharacterSpecialMoveState.CS_SM_Crouching] = _SP.DataManager.DataEnumTypeConfig.OperationType.SpecialMoveCanRoulette,
  [UE.ECharacterSpecialMoveState.CS_SM_NarrowWalking] = _SP.DataManager.DataEnumTypeConfig.OperationType.SpecialMoveCanRoulette
}

function s_CSM_UIC_SpecialMove:OnSystemStateChanged(NewState)
  if SpecialMoveMap_OperationTipType[NewState] then
    self.bOnSpecialMove = true
    if self.OperationTipController then
      self.OperationTipController:SetOperationType(SpecialMoveMap_OperationTipType[NewState])
      self.OperationTipController:Activate()
    end
  elseif self.bOnSpecialMove then
    self.bOnSpecialMove = false
    if self.OperationTipController then
      self.OperationTipController:DeActivate()
    end
  end
end

function s_CSM_UIC_SpecialMove:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("ExitHook", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.None,
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.ExitHook
  })
end

function s_CSM_UIC_SpecialMove:UnInitMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

return s_CSM_UIC_SpecialMove
