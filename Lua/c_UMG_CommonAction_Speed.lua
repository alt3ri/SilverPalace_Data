local c_UMG_CommonAction_Speed = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CommonAction_Speed:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Speed = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Speed = ""
  self.bCoreTick = false
  self.RideSystem = self:GetSubModuleSystem("HorseRiding")
  if self.RideSystem then
    self.OnRidingChangedHandle = self.RideSystem.OnRidingChanged:Register(self, self.OnRideStateChanged)
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_CommonAction_Speed:OnUnInitialize()
  if self.RideSystem then
    self.RideSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
end

function c_UMG_CommonAction_Speed:OnRideStateChanged(IsRiding)
  if IsRiding then
    self.ViewModel:OpenWidget(self.WidgetName)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_CommonAction_Speed:OnShow()
  self:RegisterCoreTick()
end

function c_UMG_CommonAction_Speed:OnHidden()
  self:UnRegisterCoreTick()
end

function c_UMG_CommonAction_Speed:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnRideCoreTick)
end

function c_UMG_CommonAction_Speed:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

local TempSpeedFormat = "%.1f m/s"

function c_UMG_CommonAction_Speed:OnRideCoreTick(DeltaTime)
  self.WidgetBinding.Speed = string.format(TempSpeedFormat, self.RideSystem.CurSpeed / 100)
end

function c_UMG_CommonAction_Speed:OnEnterWorldState(fromStateObject, toStateObject)
  if self.RideSystem and toStateObject.EWS == UE.EWorldState.EWS_Normal and self.RideSystem.bIsRiding then
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

return c_UMG_CommonAction_Speed
