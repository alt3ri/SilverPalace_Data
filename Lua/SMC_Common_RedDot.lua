local SMC_Common_RedDot = {}
SMC_Common_RedDot.TimedItem = {
  Zero = 0,
  AlertSeconds = 86400,
  WarnSeconds = 259200
}
SMC_Common_RedDot.TimedItemRedDotType = {
  Tab = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Time,
  ItemAlert = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Alert,
  ItemWarn = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Warn,
  ItemNormal = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Normal
}
return SMC_Common_RedDot
