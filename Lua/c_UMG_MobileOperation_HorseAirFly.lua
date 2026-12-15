local c_UMG_MobileOperation_HorseAirFly = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_HorseAirFly:OnInitialize()
  self.bAirFlyCharging = false
  self.AirFlyCDLeft = 0
  self.AirFlyTotalCD = 0
  self.AirFlyChargSec = 0
  self.AirFlyAimChargSec = 0
  self.Last_bAirFlyCharging = false
  self.Last_AirFlyCDLeft = 0
  self.Last_AirFlyTotalCD = 0
  self.Last_AirFlyChargSec = 0
  self.Last_AirFlyAimChargSec = 0
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if not CommonUISubModule then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseAirFly:OnInitialize CommonUISubModule is nil pls check")
    return
  end
  self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
  if not self.HorseRidingSystem then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseAirFly:OnInitialize HorseRidingSystem is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = self.HorseRidingSystem:GetHorseVehicleManager()
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseAirFly:OnInitialize s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  if self.HorseRidingSystem.OnRidingChanged then
    self.OnRidingChangedHandle = self.HorseRidingSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  end
  if self.WidgetBP.OnTouchedStart then
    self.OnTouchedStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchedStart, self, self.OnTouchedStart)
  end
end

function c_UMG_MobileOperation_HorseAirFly:OnUnInitialize()
  if self.OnTouchedStartHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle)
    self.OnTouchedStartHandle = nil
  end
  if self.HorseRidingSystem and self.OnRidingChangedHandle then
    self.HorseRidingSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
    self.OnRidingChangedHandle = nil
  end
  self:UnRegisterFastCoreTick()
end

function c_UMG_MobileOperation_HorseAirFly:OnShow()
  self.bEnable = nil
  self:OnRideFastCoreTick()
end

function c_UMG_MobileOperation_HorseAirFly:OnHidden()
end

function c_UMG_MobileOperation_HorseAirFly:OnRidingChanged(bRiding)
  if bRiding then
    self:RegisterFastCoreTick()
  else
    self:UnRegisterFastCoreTick()
  end
end

function c_UMG_MobileOperation_HorseAirFly:RegisterFastCoreTick()
  if not self.OnFastCoreTickHandle then
    self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnRideFastCoreTick)
  end
end

function c_UMG_MobileOperation_HorseAirFly:UnRegisterFastCoreTick()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function c_UMG_MobileOperation_HorseAirFly:OnRideFastCoreTick(DeltaTime)
  if not self.HorseRidingSystem or not self.s_CSM_RM_VehicleManager then
    return
  end
  if self.HorseRidingSystem.bWithWings and not self.HorseRidingSystem.bWithWingsOnGrounded then
    self:OnAirFlyDetailUpdate(self.s_CSM_RM_VehicleManager:GetFlyWingJumpDetail())
  end
end

function c_UMG_MobileOperation_HorseAirFly:OnTouchedStart()
  self:OnRideFastCoreTick()
  self:AirJumpCheck()
end

function c_UMG_MobileOperation_HorseAirFly:OnAirFlyDetailUpdate(bAirFlyValid, bAirFlyCharging, AirFlyCDLeft, AirFlyTotalCD, AirFlyChargSec, AirFlyAimChargSec)
  if not bAirFlyValid then
    return
  end
  self.bAirFlyCharging = bAirFlyCharging
  self.AirFlyCDLeft = AirFlyCDLeft
  self.AirFlyTotalCD = AirFlyTotalCD
  self.AirFlyChargSec = AirFlyChargSec
  self.AirFlyAimChargSec = AirFlyAimChargSec
  self:SetIsEnable(self.Last_AirFlyCDLeft <= 0)
  if self.Last_bAirFlyCharging ~= self.bAirFlyCharging then
    self:OnChargingChanged(bAirFlyCharging)
  end
  self.Last_bAirFlyCharging = bAirFlyCharging
  self.Last_AirFlyCDLeft = AirFlyCDLeft
  self.Last_AirFlyTotalCD = AirFlyTotalCD
  self.Last_AirFlyChargSec = AirFlyChargSec
  self.Last_AirFlyAimChargSec = AirFlyAimChargSec
end

function c_UMG_MobileOperation_HorseAirFly:SetIsEnable(bEnable)
  if self.bEnable ~= bEnable then
    if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Image_Icon_Disable then
      self.WidgetBP.Skills_Button.Image_Icon_Disable:SetVisibility(bEnable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Image_Icon then
      self.WidgetBP.Skills_Button.Image_Icon:SetVisibility(bEnable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
  self.bEnable = bEnable
end

function c_UMG_MobileOperation_HorseAirFly:AirJumpCheck()
  if self.bEnable ~= nil and not self.bEnable then
    local SM_Common_Popup = self:GetOtherSubModule("Popup")
    SM_Common_Popup:ShowToastWidgetByID(1671000154)
  end
end

function c_UMG_MobileOperation_HorseAirFly:OnChargingChanged(bAirFlyCharging)
  if bAirFlyCharging then
    self:AirJumpCheck()
  end
  self.bAirFlyCharging = bAirFlyCharging
  self:SetIsCombo(bAirFlyCharging)
end

function c_UMG_MobileOperation_HorseAirFly:UpdateCD(AirFlyCDLeft, Last_AirFlyCDLeft)
  if Last_AirFlyCDLeft ~= AirFlyCDLeft and AirFlyCDLeft >= 0 then
    local UltimateCDMat = self.WidgetBP.Skills_Button.Image_CD:GetDynamicMaterial()
    if UltimateCDMat then
      local UltimateCDTime = string.format("%.1fs", self.AirFlyCDLeft)
      UltimateCDMat:SetScalarParameterValue("Percent", (1 - self.AirFlyCDLeft) / self.AirFlyTotalCD)
      self.WidgetBP.Skills_Button.CD_Time:SetText(UltimateCDTime)
    end
  end
  if Last_AirFlyCDLeft ~= AirFlyCDLeft then
    self.WidgetBP.Skills_Button.CD:SetVisibility(AirFlyCDLeft > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Skills_Button.CD_Time:SetRenderOpacity(AirFlyCDLeft > 0 and 1 or 0)
  end
end

return c_UMG_MobileOperation_HorseAirFly
