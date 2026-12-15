local c_UMG_Death_Settlement_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Death_Settlement_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Defeated_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Defeated_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VB_Retry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_IconBtn_Multi_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Retry_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Retry_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Exit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Exit_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_List_IconBtn_Multi_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Death_Settlement_V2_Base
