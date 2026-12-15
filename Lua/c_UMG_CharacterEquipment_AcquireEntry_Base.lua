local c_UMG_CharacterEquipment_AcquireEntry_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_AcquireEntry_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enchant_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enchant_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Use_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Duplicate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_LevelMaxed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Entry_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Enchant_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Use_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Enchant_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Enchant_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_UniFallView_Entry_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_UniFallView_Entry_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Discard_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Discard_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Use_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry_Base:BindEvent_Btn_Use_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterEquipment_AcquireEntry_Base
