local c_UMG_SelectGift_Popup_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SelectGift_Popup_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_List_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Receive_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Receive_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_Btn_Receive_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_Btn_Receive_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Character_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main_Base:BindEvent_UniFallView_Weapon_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_SelectGift_Popup_Main_Base
