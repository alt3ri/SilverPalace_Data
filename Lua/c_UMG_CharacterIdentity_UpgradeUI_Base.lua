local c_UMG_CharacterIdentity_UpgradeUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterIdentity_UpgradeUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Ascend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_UpgradeUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_UpgradeUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_UpgradeUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_UpgradeUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_UpgradeUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterIdentity_UpgradeUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_UpgradeUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterIdentity_UpgradeUI_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_UpgradeUI_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterIdentity_UpgradeUI_Base
