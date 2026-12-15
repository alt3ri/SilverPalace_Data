local c_UMG_MobileOperation_HorseGroundFly = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_HorseGroundFly:OnInitialize()
  self.bGroundFlyCharging = false
  self.GroundFlyCDLeft = 0
  self.GroundFlyTotalCD = 0
  self.GroundFlyChargSec = 0
  self.GroundFlyAimChargSec = 0
  self.Last_bGroundFlyCharging = false
  self.Last_GroundFlyCDLeft = 0
  self.Last_GroundFlyTotalCD = 0
  self.Last_GroundFlyChargSec = 0
  self.Last_GroundFlyAimChargSec = 0
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  if not self.MobileOperationDefaultDispatcher then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseGroundFly:OnInitialize MobileOperationDefaultDispatcher is nil pls check")
    return
  end
  self.OnCanEnterFlyingHorseChangeHandle = self.MobileOperationDefaultDispatcher:RegisterOnCanEnterFlyingHorseChange(self, self.OnCanEnterFlyingHorseChange)
  self:OnCanEnterFlyingHorseChange(self.MobileOperationDefaultDispatcher.CanEnterFlyingHorse)
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if not CommonUISubModule then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseGroundFly:OnInitialize CommonUISubModule is nil pls check")
    return
  end
  self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
  if not self.HorseRidingSystem then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseGroundFly:OnInitialize HorseRidingSystem is nil pls check")
    return
  end
  self.s_CSM_RM_VehicleManager = self.HorseRidingSystem:GetHorseVehicleManager()
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("c_UMG_MobileOperation_HorseGroundFly:OnInitialize s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  if self.HorseRidingSystem.OnRidingChanged then
    self.OnRidingChangedHandle = self.HorseRidingSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  end
  if self.WidgetBP.OnTouchedStart then
    self.OnTouchedStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchedStart, self, self.OnTouchedStart)
  end
end

function c_UMG_MobileOperation_HorseGroundFly:OnUnInitialize()
  if self.OnCanEnterFlyingHorseChangeHandle then
    self.MobileOperationDefaultDispatcher:UnRegisterOnCanEnterFlyingHorseChange(self.OnCanEnterFlyingHorseChangeHandle)
    self.OnCanEnterFlyingHorseChangeHandle = nil
  end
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

function c_UMG_MobileOperation_HorseGroundFly:OnShow()
  self.bEnable = nil
  self:OnRideFastCoreTick()
end

function c_UMG_MobileOperation_HorseGroundFly:OnHidden()
end

function c_UMG_MobileOperation_HorseGroundFly:OnRidingChanged(bRiding)
  if bRiding then
    self:RegisterFastCoreTick()
  else
    self:UnRegisterFastCoreTick()
  end
end

function c_UMG_MobileOperation_HorseGroundFly:RegisterFastCoreTick()
  if not self.OnFastCoreTickHandle then
    self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnRideFastCoreTick)
  end
end

function c_UMG_MobileOperation_HorseGroundFly:UnRegisterFastCoreTick()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function c_UMG_MobileOperation_HorseGroundFly:OnRideFastCoreTick(DeltaTime)
  if not self.HorseRidingSystem or not self.s_CSM_RM_VehicleManager then
    return
  end
  if not self.HorseRidingSystem.ground then
    self:OnGroundFlyDetailUpdate(self.s_CSM_RM_VehicleManager:GetGroundWingJumpDetail())
  end
end

function c_UMG_MobileOperation_HorseGroundFly:OnTouchedStart()
  self:OnRideFastCoreTick()
  self:GroundJumpFlyCheck()
end

function c_UMG_MobileOperation_HorseGroundFly:GroundJumpFlyCheck()
  if self.bEnable ~= nil and not self.bEnable then
    local SM_Common_Popup = self:GetOtherSubModule("Popup")
    SM_Common_Popup:ShowToastWidgetByID(1671000153)
  end
end

function c_UMG_MobileOperation_HorseGroundFly:OnGroundFlyDetailUpdate(bGroundFlyValid, bGroundFlyCharging, GroundFlyCDLeft, GroundFlyTotalCD, GroundFlyChargSec, GroundFlyAimChargSec)
  if not bGroundFlyValid then
    return
  end
  self.bGroundFlyCharging = bGroundFlyCharging
  self.GroundFlyCDLeft = GroundFlyCDLeft
  self.GroundFlyTotalCD = GroundFlyTotalCD
  self.GroundFlyChargSec = GroundFlyChargSec
  self.GroundFlyAimChargSec = GroundFlyAimChargSec
  self:SetIsEnable(GroundFlyCDLeft <= 0)
  if self.Last_bGroundFlyCharging ~= self.bGroundFlyCharging then
    self:OnChargingChanged(bGroundFlyCharging)
  end
  if self.Last_GroundFlyCDLeft ~= self.GroundFlyCDLeft then
    self:UpdateCD(self.GroundFlyCDLeft, self.Last_GroundFlyCDLeft)
  end
  self.Last_bGroundFlyCharging = bGroundFlyCharging
  self.Last_GroundFlyCDLeft = GroundFlyCDLeft
  self.Last_GroundFlyTotalCD = GroundFlyTotalCD
  self.Last_GroundFlyChargSec = GroundFlyChargSec
  self.Last_GroundFlyAimChargSec = GroundFlyAimChargSec
end

function c_UMG_MobileOperation_HorseGroundFly:SetIsEnable(bEnable)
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

function c_UMG_MobileOperation_HorseGroundFly:OnChargingChanged(bGroundFlyCharging)
  if bGroundFlyCharging then
    self:GroundJumpFlyCheck()
  end
  self.bGroundFlyCharging = bGroundFlyCharging
  self:SetIsCombo(bGroundFlyCharging)
end

function c_UMG_MobileOperation_HorseGroundFly:UpdateCD(GroundFlyCDLeft, Last_GroundFlyCDLeft)
  if Last_GroundFlyCDLeft ~= GroundFlyCDLeft and GroundFlyCDLeft >= 0 then
    local UltimateCDMat = self.WidgetBP.Skills_Button.Image_CD:GetDynamicMaterial()
    if UltimateCDMat then
      local UltimateCDTime = string.format("%.1fs", self.GroundFlyCDLeft)
      UltimateCDMat:SetScalarParameterValue("Percent", (1 - self.GroundFlyCDLeft) / self.GroundFlyTotalCD)
      self.WidgetBP.Skills_Button.CD_Time:SetText(UltimateCDTime)
    end
  end
  if Last_GroundFlyCDLeft ~= GroundFlyCDLeft then
    self.WidgetBP.Skills_Button.CD:SetVisibility(GroundFlyCDLeft > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Skills_Button.CD_Time:SetRenderOpacity(GroundFlyCDLeft > 0 and 1 or 0)
  end
end

function c_UMG_MobileOperation_HorseGroundFly:OnCanEnterFlyingHorseChange(CanEnterFlyingHorse)
  if CanEnterFlyingHorse then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:TryOpenWidget()
  end
end

function c_UMG_MobileOperation_HorseGroundFly:ShouldOpenWidget()
  return not self.MobileOperationDefaultDispatcher.CanEnterFlyingHorse
end

return c_UMG_MobileOperation_HorseGroundFly
