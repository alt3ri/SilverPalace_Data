local c_UMG_CharacterShow_PropList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShow_PropList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SortFilter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tooltip_Equip_Refine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Motive_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_WBP_Common_Reverse_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Prop_WBP_Common_Sort_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Equip_Refine_Base_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Tooltip_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_Filter_Prop_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_Btn_Popup_Bg_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_Btn_Popup_Bg_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterShow_PropList_Base:BindEvent_UniFallView_Prop_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList_Base:BindEvent_UniFallView_Prop_BP_OnEntryInitialized Please override this function on Controller")
end

return c_UMG_CharacterShow_PropList_Base
