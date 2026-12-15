local c_UMG_ItemCompose_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ItemCompose_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_PageTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_ContentDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_RecipeList_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_MaterialDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialDisplay_Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_OtherQualities_1_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_1_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_4_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetails_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetails_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_MaterialChoiceDisplay_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_Btn_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_SynthesizedType_Switcher_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CompositeOptions_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_UnableSynthesizeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_TipsBGColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CompositeOptions_CompositeLimitCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_LimitCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_AddButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_ExchangeCount_MaxValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_ExchangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_MinValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_ReduceButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_ComposeNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_CompositeNumSelected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CompositeOptions_Btn_Function_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_BtnCompose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_MaxButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_Btn_Compose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MaterialDisplay_RhTxt_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CompositeOptions_Switch_HandleKey_Reduce_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_CompositeOptions_Switch_HandleKey_Add_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Material_Display_HandleKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:OnShow Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_Btn_Suit_1_Btn_Select_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_Btn_Suit_1_Btn_Select_OnClicked Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_Btn_Suit_2_Btn_Select_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_Btn_Suit_2_Btn_Select_OnClicked Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_1_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_1_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_2_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_2_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_3_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_3_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_4_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_Material_Display_UMG_MaterialOtherQualities_Item_4_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnClicked Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Add_Button_Page_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Add_Button_Page_OnClicked Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Slider_ExchangeCountShow_OnMouseCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Slider_ExchangeCountShow_OnMouseCaptureEnd Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Slider_ExchangeCountShow_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Slider_ExchangeCountShow_OnValueChanged Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Reduce_Button_Page_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Reduce_Button_Page_OnClicked Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Btn_Function_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Btn_Function_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Btn_Compose_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Btn_Compose_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnPressed Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnReleased Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnHovered Please override this function on Controller")
end

function c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ItemCompose_Base:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnUnhovered Please override this function on Controller")
end

return c_UMG_ItemCompose_Base
