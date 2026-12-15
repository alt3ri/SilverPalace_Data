local c_UMG_Bag_Decompose_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Bag_Decompose_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EquipTabList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Decompose_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Decompose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WidgetSwitcher_BottomState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_CheckBox_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SelectCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_EmptyPlaceItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterGroup_WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Enhancement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterGroup_WBP_Common_Reverse_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    FilterGroup_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Button_Reduce_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FilterGroup_WBP_Common_Filter_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    FilterGroup_WBP_Common_Filter_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Button_Reduce_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_UMG_Common_Button_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChangeItemNum_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_ProgressBar_ChangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_Slider_ChangeCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChangeItemNum_Slider_ChangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Button_Add_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Button_Add_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WidgetSwitcher_ListState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_FilterAll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DecomposeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_Slider_ChangeCount_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    EmptyPlaceItem_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DecomposeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Decompose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyItem_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ItemOrMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Decompose_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipTabList_UMG_InputPromp_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipTabList_UMG_InputPromp_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPromp_EquipFilter_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterGroup_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_UMG_InputPromp_Reduce_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_UMG_InputPromp_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_Core_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Motive_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_GetMat_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CheckBox_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_Button_Decompose_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_Button_Decompose_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_FilterGroup_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Slider_ChangeCount_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Slider_ChangeCount_OnValueChanged Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonPressedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonPressedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonReleasedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Reduce_ButtonReleasedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonPressedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonPressedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonReleasedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_ChangeItemNum_Button_Add_ButtonReleasedEvent Please override this function on Controller")
end

function c_UMG_Bag_Decompose_Main_Base:BindEvent_EquipFilter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main_Base:BindEvent_EquipFilter_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Bag_Decompose_Main_Base
