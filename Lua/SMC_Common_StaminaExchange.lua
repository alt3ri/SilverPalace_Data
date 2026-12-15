local DataEnumTypeConfig = _SP.DataManager.DataEnumTypeConfig
local SMC_Common_StaminaExchange = {}
SMC_Common_StaminaExchange.StaminaProxyConfig = {
  [DataEnumTypeConfig.StaminaType.Common] = "Module/CommonSubModule/SubModule_StaminaExchange/Proxy/CommonStaminaProxy",
  [DataEnumTypeConfig.StaminaType.IntelCenter] = "Module/CommonSubModule/SubModule_StaminaExchange/Proxy/IntelCenterStaminaProxy"
}
return SMC_Common_StaminaExchange
