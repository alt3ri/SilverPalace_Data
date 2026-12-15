local SMC_Common_BagShow = {}
local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
SMC_Common_BagShow.UseButtonEffectTypeSet = {
  [UseEffectType.ShowCoreCollectionIcon] = true,
  [UseEffectType.SelectAward] = true,
  [UseEffectType.ConvertFurniture] = true,
  [UseEffectType.ConvertMonthCard] = true,
  [UseEffectType.ConvertBattlePass] = true
}
SMC_Common_BagShow.TimedItem = {
  Zero = 0,
  SecondsPerMinute = 60,
  MinutesPerHour = 60,
  HoursPerDay = 24,
  TickIntervalSeconds = 1,
  SingleUnitTimeFormat = {
    Day = "<Time d=%d></Time>",
    Hour = "<Time h=%d></Time>",
    Minute = "<Time m=%d></Time>",
    Second = "<Time s=%d></Time>"
  }
}
SMC_Common_BagShow.TimedItem.SecondsPerHour = SMC_Common_BagShow.TimedItem.SecondsPerMinute * SMC_Common_BagShow.TimedItem.MinutesPerHour
SMC_Common_BagShow.TimedItem.SecondsPerDay = SMC_Common_BagShow.TimedItem.SecondsPerHour * SMC_Common_BagShow.TimedItem.HoursPerDay
SMC_Common_BagShow.TimedItemRedDotType = {
  Tab = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Time,
  ItemAlert = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Alert,
  ItemWarn = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Warn,
  ItemNormal = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_Time_Normal
}
SMC_Common_BagShow.SelectAwardUnavailableToastID = 1000100034
SMC_Common_BagShow.ItemUseGroupName = "ItemUseUI"
SMC_Common_BagShow.WidgetPanelList = {
  {
    WidgetName = "UMG_BagMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Bag/UMG_BagMain.UMG_BagMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Bag/Controller/c_UMG_BagMainNew",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BagShow,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_BagShow.IconPath = {
  AttributeIconPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"
}
SMC_Common_BagShow.AudioIDs = {
  14029,
  14275,
  14052
}
SMC_Common_BagShow.ViewModelVariableTable = {}
SMC_Common_BagShow.ViewModelVariableTable.WidgetSwitcher_ConfirmBtnState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.HungerIncrease = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.CanvasPanel_HungerVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.RichTextBlock_UseTips = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.WidgetSwitcher_TypeIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.TaskItemIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.Button_CommonItemRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BagShow.ViewModelVariableTable.ShowNoItem = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.Button_TaskItemRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BagShow.ViewModelVariableTable.Button_ConsumeItemRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BagShow.ViewModelVariableTable.ConsumeIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.CommonItemIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.BagTabName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemName = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.HungerVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ItemInfoHungerIncrease = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemDesc = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemInfo = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ShowItemDesIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.ItemNum = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemType = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUseButtonVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.WidgetSwitcher_CharacterTypeIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.UseItemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UseItemDescVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ButtonCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.HungerText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UseText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.NoItemText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ShowHasItem = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.PCPhoneIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.PCPhoneVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.BagTabLeftName = {
  Value = "<img id=\"Left\"/>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.BagTabRightName = {
  Value = "<img id=\"Right\"/>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemEffect = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UIHungerIncrease = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UMGItemGet = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ShowUse = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.StarText = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.StarLevel = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveLevel = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveAttr1 = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveAttr2 = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveAttr1Num = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveAttr2Num = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveSkillName = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveSkillDesc = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveSkillInfo = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveEquip = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ShowUseMotive = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveAttr = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemOrMotive = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.ClearAll = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.SeleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.DecomposeText = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.StrengthenText = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.SortTypeVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.SortOrderIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.SortTypeText = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.SourceVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ShowAttr1Vis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ShowAttr2Vis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.FilterVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.IsFilter = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.AttrData = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemInfoVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.GamepadLeftVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.GamepadRightVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.GamepadRightStickVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.GamepadTipVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.GamepadTipText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.SortFocusVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.SortHoverVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.OpenListFocusVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.OpenListHoverVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.OrderFocusVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.OrderHoverVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.MotiveStateIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.DecompositionMotiveText = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_ItemName = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_ItemDesc = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_ItemDetailDesc = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Num = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_MinNum = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_MaxNum = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_LT = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_RT = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_X = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Cancel = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Comfirm = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Vis_DetailDesc = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Vis_Desc = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Vis_PC = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Vis_Gamepad = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_bReduce = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_bAdd = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_bMax = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_bSlider = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_BagShow.ViewModelVariableTable.ItemUse_Percent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BagShow.ViewModelVariableTable.ShowDecomposeButton = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.DecompositionMotiveNumText = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UMGDecompositionMotive = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UMGDecomposition = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UMGQuickChoose = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ShowDecomposeItem = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.UMGDecomposetTitle = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.UMGDecomposetTips = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.HasMotiveIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_BagShow.ViewModelVariableTable.NoMotiveList = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BagShow.ViewModelVariableTable.ButtonEnabled = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.ButtonNotEnabled = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.CloseUseWidget = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.LockVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.CollectionVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.IsLockedVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.IsCollectionVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.IsUnLockedVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.IsNotCollectionVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BagShow.ViewModelVariableTable.BagtTitleName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_BagShow
