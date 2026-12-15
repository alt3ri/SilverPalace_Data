local c_UMG_Popup_PropsTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_PropsTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMGHaveText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMGPathWayText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    IdentityVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttributeVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemAttr1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemAttr2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemAttr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemAttrVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemNumVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemAttrVis1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SearchBtnVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ShowGet = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OneItemVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrDesc = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrListDesc = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeaponEntrVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTypeVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Equipment_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Equipment_Core_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:BindEvent_Button_Left_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:BindEvent_Button_Left_OnClicked Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:BindEvent_Button_Right_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:BindEvent_Button_Right_OnClicked Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:BindEvent_BtnSearch_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:BindEvent_BtnSearch_OnClicked Please override this function on Controller")
end

function c_UMG_Popup_PropsTips_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTips_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Popup_PropsTips_Base
