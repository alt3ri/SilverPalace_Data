local SMC_Common_OutsideAttribute = {}
SMC_Common_OutsideAttribute.CurrentValueAttributeMap = _SP.SPUtil.MakeConst({
  [_SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP] = true,
  [_SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID] = true
})
return SMC_Common_OutsideAttribute
