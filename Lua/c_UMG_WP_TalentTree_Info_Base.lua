local c_UMG_WP_TalentTree_Info_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_TalentTree_Info_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TotalCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActivetedCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnActivate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ActBtn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherNodeItem_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_CostItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherNodeBgState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    NodeActiveState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NodeDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentTree_Award_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AwardUnlockTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherAwardLockState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherAwardBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Scale_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScaleSlider_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Activate_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Activated_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeSlider_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_Btn_Activate_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_Btn_Activate_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_Reset_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_Reset_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Btn_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Btn_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Btn_Minus_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Btn_Minus_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Slider_Map_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_SizeSlider_Slider_Map_OnValueChanged Please override this function on Controller")
end

function c_UMG_WP_TalentTree_Info_Base:BindEvent_Btn_Activated_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_TalentTree_Info_Base:BindEvent_Btn_Activated_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WP_TalentTree_Info_Base
