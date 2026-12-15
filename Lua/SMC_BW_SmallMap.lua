local SMC_BW_SmallMap = {}
SMC_BW_SmallMap.bAsyncLoadViewModel = true
SMC_BW_SmallMap.WidgetPanelList = {
  {
    WidgetName = "UMG_MiniMap",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SmallMap/UMG_MiniMap.UMG_MiniMap_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SmallMap/Controller/c_UMG_MiniMap",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_BW_SmallMap.MapMode = {RotateMode = 1, FixedMode = 2}
SMC_BW_SmallMap.ViewModelVariableTable = {}
SMC_BW_SmallMap.ViewModelVariableTable.StreetName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SmallMap.ViewModelVariableTable.Hunger = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_SmallMap.ViewModelVariableTable.Vis_WeatherTime = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_BW_SmallMap
