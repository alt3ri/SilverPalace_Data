local c_UMG_AffinityUI_Dialogue_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Dialogue_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessage_Item_Schedule_Item_V2_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Dialogue_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Dialogue_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_Dialogue_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue_Base:OnHidden Please override this function on Controller")
end

return c_UMG_AffinityUI_Dialogue_Base
