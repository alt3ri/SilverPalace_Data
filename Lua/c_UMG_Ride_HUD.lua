local FVector2D = UE.FVector2D
local ScreenToWidgetLocal = UE.USPUIFunctionLibrary.ScreenToWidgetLocal
local SetCanvasSlotPosition = UE.USPUIFunctionLibrary.SetCanvasSlotPosition
local c_UMG_Ride_HUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ride_HUD:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RideStaminaProgress_Ground = _SP.CommonDefine.WidgetLuaBindingType.float,
    RideDriftProgress = _SP.CommonDefine.WidgetLuaBindingType.float,
    WidgetSwitcher_DriftLevel = _SP.CommonDefine.WidgetLuaBindingType.int32,
    DriftVis = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.RideStaminaProgress_Ground = 0
  self.WidgetBinding.DriftVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.WidgetSwitcher_DriftLevel = 0
  self.WidgetBinding.RideDriftProgress = 0
  self.minOffsetLenth = self.WidgetBP.MinOffset * self.WidgetBP.MinOffset
  self.LerpDuration = self.WidgetBP.LerpDuration or 0.2
  self.bShowWings = false
  self.bShowGroundStaminaBar = false
  local CurMainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if CurMainModuleType == _SP.CommonDefine.ModuleType.HorseRace then
    return
  end
  self.FlyingHorse_SubController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Ride_FlyingHorse)
  if not self.FlyingHorse_SubController then
    _SP.Logger.LogError("c_UMG_Ride_HUD:OnInitialize self.FlyingHorse_SubController is nil pls check")
    return
  end
  self.Controller_DriftingBar = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Ride/lt_Controller_RideDriftingBar").New(self.WidgetBP.DriftingBar, self)
  self.FlyingHorse_SubController:SetParentController(self)
  self.Controller_StaminaBar_Ground = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Ride/lt_Controller_RideStaminaBar").New(self.WidgetBP.StaminaBar_Ground, self)
  self.Controller_InfiniteStaminaBar = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Ride/lt_Controller_InfiniteStaminaBar").New(self.WidgetBP.HorseMnt_StaminaBar, self)
  self.bInfiniteStaminaShow = self.Controller_InfiniteStaminaBar:GetIsShow()
  self.RideBarOffset = self.WidgetBP.RideBarOffset or UE.FVector(0, 0, 0)
  self.RideBarOffset2D = self.WidgetBP.RideBarOffset2D or UE.FVector2D(0, 0)
  self.RideSystem = self:GetSubModuleSystem("HorseRiding")
  self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRidingStateChanged)
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.bCoreTick = true
end

function c_UMG_Ride_HUD:OnUnInitialize()
  if self.OnRidingChangedHandle then
    self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
    self.OnRidingChangedHandle = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.Controller_DriftingBar then
    self.Controller_DriftingBar:OnDestruct()
  end
  if self.Controller_StaminaBar_Ground then
    self.Controller_StaminaBar_Ground:OnDestruct()
  end
  if self.Controller_InfiniteStaminaBar then
    self.Controller_InfiniteStaminaBar:OnDestruct()
  end
end

function c_UMG_Ride_HUD:OnShow()
  self.OnRideCoreTickFastHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_Ride_HUD:OnHidden()
  if self.OnRideCoreTickFastHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnRideCoreTickFastHandle)
    self.OnRideCoreTickFastHandle = nil
  end
end

function c_UMG_Ride_HUD:SetWidgetBindingDataUseName(KeyName, Value)
  if (self.WidgetBinding[KeyName] == nil or type(self.WidgetBinding[KeyName]) == "string") and type(Value) == "number" then
    self:SetWidgetLuaBindingLocalizedText(KeyName, Value)
  else
    self.WidgetBinding[KeyName] = Value
  end
end

function c_UMG_Ride_HUD:OnEnterWorldState(fromStateObject, toStateObject)
  if toStateObject.EWS == UE.EWorldState.EWS_Normal then
    if self.RideSystem.bIsRiding then
      self.ViewModel:OpenWidget(self.WidgetName)
    end
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Ride_HUD:OnFastCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  self:UpdateRideDataView()
  self:CheckStaminaBarActive()
  self:UpdateRideBarPos(DeltaTime)
end

function c_UMG_Ride_HUD:UpdateRideBarPos(DeltaTime)
  if not self.Controller_StaminaBar_Ground then
    return
  end
  if self.WidgetBP.Overlay_RideBar and self.CharacterInfoFacade then
    local bIsRiding, OutScreenX, OutScreenY = self.CharacterInfoFacade:GetRiderScreenPosWithOffset(self.RideBarOffset.X, self.RideBarOffset.Y, self.RideBarOffset.Z, nil, nil, nil)
    if bIsRiding then
      local LocalX, LocalY = ScreenToWidgetLocal(self.WidgetBP.CanvasPanel_Main, OutScreenX, OutScreenY, nil, nil)
      LocalX = LocalX + self.RideBarOffset2D.X
      LocalY = LocalY + self.RideBarOffset2D.Y
      if self.TargetPos == nil then
        self.TargetPos = FVector2D(LocalX, LocalY)
        self.CurrentPos = FVector2D(LocalX, LocalY)
        self.StartPos = FVector2D(LocalX, LocalY)
        self.LerpTime = self.LerpDuration
        SetCanvasSlotPosition(self.WidgetBP.Overlay_RideBar, LocalX, LocalY)
      end
      local diffX = LocalX - self.CurrentPos.X
      local diffY = LocalY - self.CurrentPos.Y
      if diffX * diffX + diffY * diffY > self.minOffsetLenth then
        self.TargetPos.X = LocalX
        self.TargetPos.Y = LocalY
        self.StartPos.X = self.CurrentPos.X
        self.StartPos.Y = self.CurrentPos.Y
        self.LerpTime = 0
        self.bLerpFinished = false
      end
      if self.bLerpFinished then
        return
      end
      if self.TargetPos ~= nil then
        self.LerpTime = self.LerpTime + DeltaTime
        local alpha = self.LerpTime / self.LerpDuration
        if alpha > 1.0 then
          alpha = 1.0
          self.bLerpFinished = true
        end
        self.CurrentPos.X = self.StartPos.X + (self.TargetPos.X - self.StartPos.X) * alpha
        self.CurrentPos.Y = self.StartPos.Y + (self.TargetPos.Y - self.StartPos.Y) * alpha
        SetCanvasSlotPosition(self.WidgetBP.Overlay_RideBar, self.CurrentPos.X, self.CurrentPos.Y)
      end
    end
  end
end

function c_UMG_Ride_HUD:OnRidingStateChanged(bIsRiding)
  if bIsRiding then
    self:UpdateRideDataView()
    self.ViewModel:OpenWidget(self.WidgetName)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_Ride_HUD:CheckStaminaBarActive()
  if self.FlyingHorse_SubController then
    if self.RideSystem.bWithWings then
      self.FlyingHorse_SubController:SetIsActive(true)
    else
      self.FlyingHorse_SubController:SetIsActive(false)
    end
  end
  if not self.Controller_StaminaBar_Ground:IsStaminaMax() and not self:IsInfiniteStaminaBuffEffetive() then
    self.Controller_StaminaBar_Ground:SetIsActive(true)
    self.bShowGroundStaminaBar = true
  elseif self.RideSystem.bWithWings and not self.RideSystem.bWithWingsOnGrounded then
    self.Controller_StaminaBar_Ground:SetIsActive(false)
    self.bShowGroundStaminaBar = false
  end
end

function c_UMG_Ride_HUD:IsInfiniteStaminaBuffEffetive()
  return self.Controller_InfiniteStaminaBar:IsInfiniteStaminaBuffEffetive()
end

function c_UMG_Ride_HUD:UpdateRideDataView()
  if self.RideSystem then
    self.WidgetBinding.RideStaminaProgress_Ground = self.RideSystem:GetRideStaminaPercent_Ground()
    self.WidgetBinding.RideDriftProgress = self.RideSystem:GetRideBoostBarPercent()
    if self.FlyingHorse_SubController then
      self.FlyingHorse_SubController:SetFlyProgressPercent(self.RideSystem:GetRideStaminaPercent_Fly())
    end
  end
end

return c_UMG_Ride_HUD
