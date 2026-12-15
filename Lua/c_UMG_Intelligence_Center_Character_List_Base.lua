local c_UMG_Intelligence_Center_Character_List_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Character_List_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Character_Panel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Character_Panel_Btn_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScaleBox_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Character_List_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Character_List_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Character_List_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Character_List_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Character_List_Base:BindEvent_Character_Panel_Btn_Dark_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Character_List_Base:BindEvent_Character_Panel_Btn_Dark_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Character_List_Base
