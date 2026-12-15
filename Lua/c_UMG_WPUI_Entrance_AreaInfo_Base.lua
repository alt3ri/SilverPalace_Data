local c_UMG_WPUI_Entrance_AreaInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_AreaInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RightInformation_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_ExperienceNumbers_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Bless_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Bless_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Bless_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_Relic_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Relic_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Relic_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_First_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_First_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_First_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_Optional_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Optional_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Optional_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_3_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_3_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_2_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_1_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_1_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NSlot_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_4_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_4_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Key_Check_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Entrance_TipsNum_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Overlay_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_AreaInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_AreaInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_AreaInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_AreaInfo_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_AreaInfo_Base:BindEvent_RightInformation_Btn_Check_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo_Base:BindEvent_RightInformation_Btn_Check_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WPUI_Entrance_AreaInfo_Base
