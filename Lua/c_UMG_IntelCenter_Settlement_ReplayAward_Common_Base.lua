local c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClaimPrompt_Refresh_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Reduce_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Reduce_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Refresh_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:OnHidden Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_UniFallView_RewardPreview_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_Btn_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_Btn_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_Btn_Reduce_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base:BindEvent_Btn_Reduce_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_IntelCenter_Settlement_ReplayAward_Common_Base
