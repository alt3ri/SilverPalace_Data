local c_UMG_CharacterMotive_UpgradeUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_UpgradeUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_EmpathyLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Asscend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharMotive_Card_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharrMotive_TabList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_UpgradeUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_UpgradeUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_UpgradeUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_UpgradeUI_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterMotive_UpgradeUI_Base
