local c_UMG_Operation_HorseFly = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Operation_HorseFly:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorseAirFly_Skills_Button_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseAirFly_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseAirFly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Skills_Button_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseGroundFly_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Skills_Button_Skills_Combo_Image_press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseAirFly_Skills_Button_Skills_Combo_Image_press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bGroundEnable = nil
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
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingValue("HorseAirFly_Skills_Button_Skills_Combo_Image_press_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("HorseGroundFly_Skills_Button_Skills_Combo_Image_press_Visibility", UE.ESlateVisibility.Collapsed)
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if not CommonUISubModule then
    _SP.Logger.LogError("c_UMG_Operation_HorseFly:OnInitialize CommonUISubModule is nil pls check")
    return
  end
  self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
  if not self.HorseRidingSystem then
    _SP.Logger.LogError("c_UMG_Operation_HorseFly:OnInitialize HorseRidingSystem is nil pls check")
    return
  end
  if self.HorseRidingSystem.OnRidingChanged then
    self.OnRidingChangedHandle = self.HorseRidingSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
  end
  self.s_CSM_RM_VehicleManager = self.HorseRidingSystem:GetHorseVehicleManager()
  if not self.s_CSM_RM_VehicleManager then
    _SP.Logger.LogError("c_UMG_Operation_HorseFly:OnInitialize s_CSM_RM_VehicleManager is nil pls check")
    return
  end
  self.GroundFlyUnlockHandleID = self.HorseRidingSystem:RegisterGroundFlyUnlock(self, self.OnGroundFlyUnlock)
  self.AirFlyUnlockHandleID = self.HorseRidingSystem:RegisterAirFlyUnlock(self, self.OnAirFlyUnlock)
  self:UpdateJumpFlyShow()
end

function c_UMG_Operation_HorseFly:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.HorseRidingSystem then
    if self.OnRidingChangedHandle then
      self.HorseRidingSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
      self.OnRidingChangedHandle = nil
    end
    if self.GroundFlyUnlockHandleID then
      self.HorseRidingSystem:UnRegisterGroundFlyUnlock(self.GroundFlyUnlockHandleID)
      self.GroundFlyUnlockHandleID = nil
    end
    if self.AirFlyUnlockHandleID then
      self.HorseRidingSystem:UnRegisterAirFlyUnlock(self.AirFlyUnlockHandleID)
      self.AirFlyUnlockHandleID = nil
    end
  end
end

function c_UMG_Operation_HorseFly:OnShow()
end

function c_UMG_Operation_HorseFly:OnHidden()
end

function c_UMG_Operation_HorseFly:RegisterCoreTick()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnRideCoreTick)
  end
end

function c_UMG_Operation_HorseFly:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Operation_HorseFly:OnRideCoreTick(DeltaTime)
  if self.bWithWings ~= self.HorseRidingSystem.bWithWings or self.bWithWingsOnGrounded ~= self.HorseRidingSystem.bWithWingsOnGrounded then
    self.bWithWings = self.HorseRidingSystem.bWithWings
    self.bWithWingsOnGrounded = self.HorseRidingSystem.bWithWingsOnGrounded
    self:UpdateJumpFlyShow()
  end
  if self.bGroundFlyShow then
    self:OnGroundFlyUpdate(self.s_CSM_RM_VehicleManager:GetGroundWingJumpDetail())
  elseif self.bAirFlyShow then
    self:OnAirFlyUpdate(self.s_CSM_RM_VehicleManager:GetFlyWingJumpDetail())
  end
end

function c_UMG_Operation_HorseFly:OnRidingChanged(bRiding)
  self.bWithWings = nil
  self.bWithWingsOnGrounded = nil
  self.bRiding = bRiding
  self:UpdateJumpFlyShow()
  if bRiding then
    self:RegisterCoreTick()
  else
    self:UnRegisterCoreTick()
  end
end

function c_UMG_Operation_HorseFly:UpdateJumpFlyShow()
  local bGroundFlyShow = false
  local bAirFlyShow = false
  if self.bRiding then
    if self.HorseRidingSystem.bWithWings and not self.HorseRidingSystem.bWithWingsOnGrounded then
      if self.bAirFlyUnlocked then
        bAirFlyShow = true
      end
    elseif self.bGroundFlyUnlocked then
      bGroundFlyShow = true
    end
  end
  self.bGroundFlyShow = bGroundFlyShow
  self.bAirFlyShow = bAirFlyShow
  self:SetWidgetLuaBindingValue("HorseGroundFly_Visibility", bGroundFlyShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("HorseAirFly_Visibility", bAirFlyShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Operation_HorseFly:OnGroundFlyUnlock(bGroundFlyUnlocked)
  self.bGroundFlyUnlocked = bGroundFlyUnlocked
  self:UpdateJumpFlyShow()
end

function c_UMG_Operation_HorseFly:OnAirFlyUnlock(bAirFlyUnlocked)
  self.bAirFlyUnlocked = bAirFlyUnlocked
  self:UpdateJumpFlyShow()
end

function c_UMG_Operation_HorseFly:OnGroundFlyUpdate(bGroundFlyValid, bGroundFlyCharging, GroundFlyCDLeft, GroundFlyTotalCD, GroundFlyChargSec, GroundFlyAimChargSec)
  if not bGroundFlyValid then
    return
  end
  self.bGroundFlyCharging = bGroundFlyCharging
  self.GroundFlyCDLeft = GroundFlyCDLeft
  self.GroundFlyTotalCD = GroundFlyTotalCD
  self.GroundFlyChargSec = GroundFlyChargSec
  self.GroundFlyAimChargSec = GroundFlyAimChargSec
  local bGroundFlyEnable = GroundFlyCDLeft <= 0
  self:SetIsEnable(self.WidgetBP.HorseGroundFly, self.bGroundFlyEnable, bGroundFlyEnable)
  self.bGroundFlyEnable = bGroundFlyEnable
  if self.Last_bGroundFlyCharging ~= self.bGroundFlyCharging then
    self:OnChargingChanged(self.WidgetBP.HorseGroundFly, self.bGroundFlyCharging, self.bGroundFlyEnable, true)
  end
  if self.Last_GroundFlyCDLeft ~= self.GroundFlyCDLeft then
    self:UpdateCD(self.WidgetBP.HorseGroundFly, self.GroundFlyCDLeft, self.Last_GroundFlyCDLeft, self.GroundFlyTotalCD)
  end
  self.Last_bGroundFlyCharging = bGroundFlyCharging
  self.Last_GroundFlyCDLeft = GroundFlyCDLeft
  self.Last_GroundFlyTotalCD = GroundFlyTotalCD
  self.Last_GroundFlyChargSec = GroundFlyChargSec
  self.Last_GroundFlyAimChargSec = GroundFlyAimChargSec
end

function c_UMG_Operation_HorseFly:OnAirFlyUpdate(bAirFlyValid, bAirFlyCharging, AirFlyCDLeft, AirFlyTotalCD, AirFlyChargSec, AirFlyAimChargSec)
  if not bAirFlyValid then
    return
  end
  self.bAirFlyCharging = bAirFlyCharging
  self.AirFlyCDLeft = AirFlyCDLeft
  self.AirFlyTotalCD = AirFlyTotalCD
  self.AirFlyChargSec = AirFlyChargSec
  self.AirFlyAimChargSec = AirFlyAimChargSec
  local bAirFlyEnable = AirFlyCDLeft <= 0
  self:SetIsEnable(self.WidgetBP.HorseAirFly, self.bAirFlyEnable, bAirFlyEnable)
  self.bAirFlyEnable = bAirFlyEnable
  if self.Last_bAirFlyCharging ~= self.bAirFlyCharging then
    self:OnChargingChanged(self.WidgetBP.HorseAirFly, self.bAirFlyCharging, self.bAirFlyEnable)
  end
  self.Last_bAirFlyCharging = bAirFlyCharging
  self.Last_AirFlyCDLeft = AirFlyCDLeft
  self.Last_AirFlyTotalCD = AirFlyTotalCD
  self.Last_AirFlyChargSec = AirFlyChargSec
  self.Last_AirFlyAimChargSec = AirFlyAimChargSec
end

function c_UMG_Operation_HorseFly:SetIsEnable(ButtonWidget, LastEnable, bEnable)
  if LastEnable ~= bEnable then
    if ButtonWidget.Skills_Button and ButtonWidget.Skills_Button.Image_Icon_Disable then
      ButtonWidget.Skills_Button.Image_Icon_Disable:SetVisibility(bEnable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if ButtonWidget.Skills_Button and ButtonWidget.Skills_Button.Image_Icon then
      ButtonWidget.Skills_Button.Image_Icon:SetVisibility(bEnable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Operation_HorseFly:OnPressEnterFly()
  local ShowToastStr
  if self.bAirFlyShow and not self.bAirFlyEnable then
    ShowToastStr = 1671000154
  elseif self.bGroundFlyShow and not self.bGroundFlyEnable then
    ShowToastStr = 1671000153
  end
  if nil ~= ShowToastStr then
    local SM_Common_Popup = self:GetOtherSubModule("Popup")
    SM_Common_Popup:ShowToastWidgetByID(ShowToastStr)
  end
end

function c_UMG_Operation_HorseFly:OnChargingChanged(ButtonWidget, bFlyCharging, bEnable, bGroundFly)
  if bFlyCharging and not bEnable then
    local SM_Common_Popup = self:GetOtherSubModule("Popup")
    SM_Common_Popup:ShowToastWidgetByID(bGroundFly and 1671000153 or 1671000154)
  end
  self:SetIsCombo(ButtonWidget, bFlyCharging)
end

function c_UMG_Operation_HorseFly:UpdateCD(ButtonWidget, CDLeft, LastCDLeft, TotalCD)
  if LastCDLeft ~= CDLeft and CDLeft >= 0 then
    local UltimateCDMat = ButtonWidget.Skills_Button.Image_CD:GetDynamicMaterial()
    if UltimateCDMat then
      local UltimateCDTime = string.format("%.1fs", CDLeft)
      UltimateCDMat:SetScalarParameterValue("Percent", (1 - CDLeft) / TotalCD)
      ButtonWidget.Skills_Button.CD_Time:SetText(UltimateCDTime)
    end
  end
  if LastCDLeft ~= CDLeft then
    ButtonWidget.Skills_Button.CD:SetVisibility(CDLeft > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    ButtonWidget.Skills_Button.CD_Time:SetRenderOpacity(CDLeft > 0 and 1 or 0)
  end
end

function c_UMG_Operation_HorseFly:SetIsActive(ButtonWidget, bIsActive)
  local Skills_Button = ButtonWidget.Skills_Button
  if not Skills_Button then
    return
  end
  local Image_Longpress = Skills_Button.Image_Longpress
  local Panel_LongPress = Skills_Button.Panel_LongPress
  if not Panel_LongPress or not Image_Longpress then
    return
  end
  Panel_LongPress:SetVisibility(bIsActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Image_Longpress:SetVisibility(bIsActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Operation_HorseFly:SetIsCombo(ButtonWidget, bIsCombo)
  local Skills_Button = ButtonWidget.Skills_Button
  if not Skills_Button then
    return
  end
  local SKills_Combo = Skills_Button.Skills_Combo
  if not SKills_Combo then
    return
  end
  self:StopUserWidgetAnimation(SKills_Combo, "Combo_In")
  self:StopUserWidgetAnimation(SKills_Combo, "Combo_Out")
  SKills_Combo:StopAllAnimations()
  if bIsCombo then
    local Args = {
      WidgetBP = SKills_Combo,
      AnimationName = "Combo_In",
      LuaObject = self,
      Callback = self._OnAnimationEnd_Combo_In,
      CallbackParams = {SKills_Combo}
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
    SKills_Combo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif SKills_Combo:GetVisibility() == UE.ESlateVisibility.SelfHitTestInvisible then
    local Args = {
      WidgetBP = SKills_Combo,
      AnimationName = "Combo_Out",
      LuaObject = self,
      Callback = self._OnAnimationEnd_Combo_Out,
      CallbackParams = {SKills_Combo}
    }
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  end
end

function c_UMG_Operation_HorseFly:_OnAnimationEnd_Combo_In(Widget)
  if not Widget then
    return
  end
  Widget:PlayAnimation(Widget.Combo_Loop, 0, 0)
end

function c_UMG_Operation_HorseFly:_OnAnimationEnd_Combo_Out(Widget)
  if not Widget then
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Operation_HorseFly:OnInputDeviceChanged(InputDeviceType)
  local bShowPrompt = false
  if 1 == InputDeviceType then
    self:SetWidgetLuaBindingLocalizedText("HorseAirFly_Skills_Button_UMG_InputPrompt_WBPText", 1000001216)
    self:SetWidgetLuaBindingLocalizedText("HorseGroundFly_Skills_Button_UMG_InputPrompt_WBPText", 1000001216)
    bShowPrompt = true
  elseif 2 == InputDeviceType then
    self:SetWidgetLuaBindingLocalizedText("HorseAirFly_Skills_Button_UMG_InputPrompt_WBPText", 1000001062)
    self:SetWidgetLuaBindingLocalizedText("HorseGroundFly_Skills_Button_UMG_InputPrompt_WBPText", 1000001062)
    bShowPrompt = true
  end
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:SetWidgetLuaBindingValue("HorseGroundFly_Skills_Button_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HorseAirFly_Skills_Button_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("HorseGroundFly_Skills_Button_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("HorseAirFly_Skills_Button_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Operation_HorseFly:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:OnPressEnterFly()
    return true
  end
  return false
end

return c_UMG_Operation_HorseFly
