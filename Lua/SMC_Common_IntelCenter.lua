local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local SMC_Common_IntelCenter = {}
SMC_Common_IntelCenter.NotCollectTip = 1890000090
SMC_Common_IntelCenter.TextID_PerNMinute = 1920100264
SMC_Common_IntelCenter.MoneyIconFormat = "<img id=\"Currency_%s\"/>"
SMC_Common_IntelCenter.MoneysWithoutIcon = {
  [17] = true
}
SMC_Common_IntelCenter.ServerErrorTextTable = {
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_RISK_NOT_ENOUGH] = 1890000146,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_RISK_EXCEED_LIMIT] = 1890000147,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_FAVORITE_FULL] = 1890000148,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_LEVEL_MAX] = 1890000149,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_UPGRADE_CONDITION_NOT_MET] = 1890000150,
  [ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_INTEL_COLLECT_CD] = 1890000151
}
return SMC_Common_IntelCenter
