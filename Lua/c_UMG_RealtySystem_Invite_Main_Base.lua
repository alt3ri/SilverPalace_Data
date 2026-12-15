local c_UMG_RealtySystem_Invite_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Invite_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StewardSkills_List_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Skill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_IconColor_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_IconColor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CheckIn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CheckIn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Move_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Move_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Set_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Set_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Set_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StewardSkills_List_Text_SkillNum_NotPurchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_Activate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StewardSkills_List_Text_SkillNum_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Sw_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    VB_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_CheckIn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_CheckIn_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_Move_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_Move_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_Set_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Invite_Main_Base:BindEvent_Btn_Set_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_Invite_Main_Base
