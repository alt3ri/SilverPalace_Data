local c_UMG_AffinityUI_GiftGiving_MainUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_RewardHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_RewardHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Award_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RewardNotice_Item_Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RewardNotice_Item_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardNotice_Item_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardNotice_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_Image_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_NoRewardHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_NoRewardHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Dark_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Light_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardNotice_Item_Image_Quality_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Up_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GiftTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Text_Tile_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Text_Tile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_UniFallView_MethodList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_GiftGiving_MainUI_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AffinityUI_GiftGiving_MainUI_Base
