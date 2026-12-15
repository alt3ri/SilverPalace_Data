local c_UMG_Friend_Blacklist_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_Blacklist_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Friend_Blacklist_Base:BindEvent_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Friend_Blacklist_Base:BindEvent_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Friend_Blacklist_Base
