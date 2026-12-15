local SMC_Common_LockpickingCommon = {}
local EnmTextCode = _SP.MsgEnum.EnmTextCode
SMC_Common_LockpickingCommon.ServerErrorTextTable = {
  [EnmTextCode.ENM_TEXT_LOCK_PICKING_INVALID_DIFF] = 1890210288,
  [EnmTextCode.ENM_TEXT_LOCK_PICKING_NO_PINS] = 1890210287,
  [EnmTextCode.ENM_TEXT_LOCK_PICKING_NO_DURABILITY] = 1890210289,
  [EnmTextCode.ENM_TEXT_LOCK_PICKING_NO_ABILITY] = 1890210290
}
SMC_Common_LockpickingCommon.WidgetPanelList = {}
return SMC_Common_LockpickingCommon
