local c_UMG_CharacterEquipment_Popup_Upgrade_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Reinforcement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reinforcement_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reinforcement_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_TIps_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_Upgrade_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_Upgrade_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Popup_Upgrade_Base
