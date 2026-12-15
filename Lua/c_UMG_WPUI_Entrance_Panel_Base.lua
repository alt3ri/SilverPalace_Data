local c_UMG_WPUI_Entrance_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_3_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_3_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_2_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_2_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_CanvasPanel_Unlocked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Area_Item_1_SPTextBlock_LockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_CanvasPanel_Locked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_SPTextBlock_Number_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_SPTextBlock_Number_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureBuild_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_1_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_2_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Area_Item_3_SPTextBlock_UnlockedArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureBuild_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureResearch_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureResearch_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CreatureLevel_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CreatureLevel_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EntranceReward_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EntranceReward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EntranceCollection_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_CreatureLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_1_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_1_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_2_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_2_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_3_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_Area_Item_3_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureLevel_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureLevel_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureResearch_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureResearch_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureBuild_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_CreatureBuild_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Panel_Base:BindEvent_EntranceReward_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Panel_Base:BindEvent_EntranceReward_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_WPUI_Entrance_Panel_Base
