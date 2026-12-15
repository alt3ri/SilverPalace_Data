local c_UMG_BagItemInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BagItemInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ShowItemDesIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HungerVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfoHungerIncrease = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMGItemGet = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SourceVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LockVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CollectionVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Use_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Use_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnHovered Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnUnhovered Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnClicked Please override this function on Controller")
end

function c_UMG_BagItemInfo_Base:BindEvent_Button_Use_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BagItemInfo_Base:BindEvent_Button_Use_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BagItemInfo_Base
