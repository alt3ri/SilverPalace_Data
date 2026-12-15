local c_UMG_CharacterConstellation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterConstellation_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharC_Slot_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_6_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_6_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_6_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_5_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_5_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_5_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_4_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_4_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_4_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_3_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_3_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_3_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_View_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_1_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_1_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_1_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_Btn_View_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_Btn_View_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_1_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_2_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_3_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_4_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_5_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_CharacterConstellation_Base:BindEvent_CharC_Slot_6_Btn_Click_OnUnhovered Please override this function on Controller")
end

return c_UMG_CharacterConstellation_Base
