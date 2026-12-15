local c_UMG_ActivityAbyssGift_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityAbyssGift_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Widget_Rewards_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_UnlockTips_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Text_Subtitle_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Btn_Chest_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StageItem_Btn_Chest_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StageItem_Img_Avatar_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_StageItem_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Main_Base:BindEvent_UMG_StageItem_Btn_Chest_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Main_Base:BindEvent_UMG_StageItem_Btn_Chest_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_ActivityAbyssGift_Main_Base
