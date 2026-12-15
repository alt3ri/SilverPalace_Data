local c_UMG_RealtySystem_Character_Select_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Character_Select_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Invite_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:BindEvent_List_Character_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:BindEvent_List_Character_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:BindEvent_List_Character_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:BindEvent_List_Character_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:BindEvent_Btn_Invite_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:BindEvent_Btn_Invite_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Character_Select_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Character_Select_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_Character_Select_Base
