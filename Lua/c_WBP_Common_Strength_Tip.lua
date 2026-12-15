local c_WBP_Common_Strength_Tip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_WBP_Common_Strength_Tip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StaminaTipsTypeIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaminaNextRecover = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaAllRecover = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NextStaminaTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FullStaminaTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaminaAllRecovered = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.popupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  self.OnStaminaRecovereTimeBindID = self.popupStaminaSystem.staminaRecovereTimeEvent:Register(self, self.OnShowCurStaminaTime)
end

function c_WBP_Common_Strength_Tip:OnUnInitialize()
  if self.popupStaminaSystem and self.OnStaminaRecovereTimeBindID then
    self.popupStaminaSystem.staminaRecovereTimeEvent:UnRegister(self.OnStaminaRecovereTimeBindID)
  end
end

function c_WBP_Common_Strength_Tip:OnShow()
end

function c_WBP_Common_Strength_Tip:OnShowTIps()
  local staminaFullStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700001)
  local staminaNextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700002)
  local staminaAllStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700003)
  self:SetWidgetLuaBindingValue("StaminaAllRecovered", staminaFullStr)
  self:SetWidgetLuaBindingValue("StaminaNextRecover", staminaNextStr)
  self:SetWidgetLuaBindingValue("StaminaAllRecover", staminaAllStr)
  local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
  fullStamina = fullStamina or 999
  local curStamina = self.popupStaminaSystem:OnGetCurStamina()
  if fullStamina <= curStamina then
    self.popupStaminaSystem:OnSetIsTickShowTime(false)
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 1)
  else
    self:SetWidgetLuaBindingValue("StaminaTipsTypeIndex", 0)
    local curStaminaFullTime = self.popupStaminaSystem:OnGetCurStaminaFullTime()
    local curStaminaRecovereTimeStamp = self.popupStaminaSystem:OnGetCurStaminaRecoverTime()
    self:OnShowCurStaminaTime(curStaminaRecovereTimeStamp, curStaminaFullTime)
    self.popupStaminaSystem:OnSetIsTickTime(true)
  end
end

function c_WBP_Common_Strength_Tip:OnShowCurStaminaTime(curStaminaRecovereTimeStamp, curStaminaFullTimeStamp)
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

function c_WBP_Common_Strength_Tip:OnHidden()
end

return c_WBP_Common_Strength_Tip
