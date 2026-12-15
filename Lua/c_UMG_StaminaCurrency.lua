local c_UMG_StaminaCurrency = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StaminaCurrency:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_AddStaminaVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NextStaminaTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FullStaminaTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaTipsVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StaminaTipsTypeIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaminaAllRecovered = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaNextRecover = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaAllRecover = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_CloseTipsVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OnSeleVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StaminaNum = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.popupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  self.isShowTips = false
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnShowCurStamina)
  self.OnStaminaRecovereTimeBindID = self.popupStaminaSystem.staminaRecovereTimeEvent:Register(self, self.OnShowCurStaminaTime)
  self.IsAniPlaying = false
end

function c_UMG_StaminaCurrency:OnUnInitialize()
  _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
  self.popupStaminaSystem.staminaRecovereTimeEvent:UnRegister(self.OnStaminaRecovereTimeBindID)
end

function c_UMG_StaminaCurrency:OnShowCurStamina(curStamina)
  local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
  fullStamina = fullStamina or 999
  if curStamina == fullStamina then
    self.popupStaminaSystem:OnSetIsTickShowTime(false)
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 1)
  end
  local staminaNum = curStamina .. "/" .. fullStamina
  self:SetWidgetLuaBindingValue("StaminaNum", staminaNum)
end

function c_UMG_StaminaCurrency:OnShow()
  local curStamina = self.popupStaminaSystem:OnGetCurStamina()
  self:OnShowCurStamina(curStamina)
  local staminaFullStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700001)
  local staminaNextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700002)
  local staminaAllStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700003)
  self:SetWidgetLuaBindingValue("StaminaAllRecovered", staminaFullStr)
  self:SetWidgetLuaBindingValue("StaminaNextRecover", staminaNextStr)
  self:SetWidgetLuaBindingValue("StaminaAllRecover", staminaAllStr)
  self:SetWidgetLuaBindingValue("StaminaTipsVisibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Button_CloseTipsVisibility", UE.ESlateVisibility.Collapsed)
  self.popupStaminaSystem:OnSetIsTickTime(true)
end

function c_UMG_StaminaCurrency:OnControlTips(isShow)
  self.isShowTips = isShow
  local staminaTipsVisibily = self.isShowTips and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local closeTipsVisibily = self.isShowTips and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("StaminaTipsVisibility", staminaTipsVisibily)
  self:SetWidgetLuaBindingValue("Button_CloseTipsVisibility", closeTipsVisibily)
  if self.isShowTips then
    self:PlayAnimation("Tips_In")
  else
    self:PlayAnimation("Tips_Out")
  end
  self.IsAniPlaying = true
end

function c_UMG_StaminaCurrency:OnHidden()
  self:OnControlTips(false)
  self.IsAniPlaying = false
end

function c_UMG_StaminaCurrency:Button_ShowStaminaTips_OnButtonClicked()
  if self.IsAniPlaying then
    return
  end
  self:OnControlTips(not self.isShowTips)
  local curStamina = self.popupStaminaSystem:OnGetCurStamina()
  if curStamina < _SP.NetWork.ServerGlobalConfig.stamina_regen_max then
    self.popupStaminaSystem:OnSetIsTickShowTime(self.isShowTips)
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 0)
    local curStaminaFullTime = self.popupStaminaSystem:OnGetCurStaminaFullTime()
    local curStaminaRecovereTimeStamp = self.popupStaminaSystem:OnGetCurStaminaRecoverTime()
    self:OnShowCurStaminaTime(curStaminaRecovereTimeStamp, curStaminaFullTime)
  else
    self.popupStaminaSystem:OnSetIsTickShowTime(false)
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 1)
  end
end

function c_UMG_StaminaCurrency:OnShowCurStaminaTime(curStaminaRecovereTimeStamp, curStaminaFullTimeStamp)
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogError("c_UMG_StaminaCurrency_PC : OnShowCurStaminaTime : IsServerTimeValid is nil")
    return
  end
  if curStaminaFullTimeStamp <= 0 then
    self.popupStaminaSystem:OnSetIsTickShowTime(false)
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 1)
    return
  end
  local curStaminaRecovereTime = _SP.GameTimeClockSystem:FormatDate("%H-%M-%S", curStaminaRecovereTimeStamp):gsub("-", ":")
  local curStaminaFullTime = _SP.GameTimeClockSystem:FormatDate("%H-%M-%S", curStaminaFullTimeStamp):gsub("-", ":")
  self:SetWidgetLuaBindingValue("NextStaminaTime", curStaminaRecovereTime)
  self:SetWidgetLuaBindingValue("FullStaminaTime", curStaminaFullTime)
end

function c_UMG_StaminaCurrency:Button_CloseTips_OnButtonClicked()
  if self.IsAniPlaying then
    return
  end
  self:OnControlTips(false)
end

function c_UMG_StaminaCurrency:Button_AddStamina_OnButtonClicked()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
  }, "StaminaExchangeUI")
end

function c_UMG_StaminaCurrency:Button_ShowStaminaTips_OnButtonHovered()
  self:SetWidgetLuaBindingValue("OnSeleVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_StaminaCurrency:Button_ShowStaminaTips_OnButtonUnhovered()
  self:SetWidgetLuaBindingValue("OnSeleVisibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_StaminaCurrency:Tips_In_OnAnimationEnd()
  self.IsAniPlaying = false
end

function c_UMG_StaminaCurrency:Tips_Out_OnAnimationEnd()
  self.IsAniPlaying = false
end

function c_UMG_StaminaCurrency:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    self:Button_ShowStaminaTips_OnButtonClicked()
    return true
  end
  return false
end

return c_UMG_StaminaCurrency
