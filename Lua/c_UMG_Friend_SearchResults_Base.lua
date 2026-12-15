local c_UMG_Friend_SearchResults_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_SearchResults_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Friend_AddSearch_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_View_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Close_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Paste_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Search_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Paste_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Paste_OnClicked Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UniFallView_List_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextChanged Please override this function on Controller")
end

function c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Friend_SearchResults_Base:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextCommitted Please override this function on Controller")
end

return c_UMG_Friend_SearchResults_Base
