local c_UMG_IntelCenter_Settlement_Reward_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Settlement_SPTxt_TitleItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Settlement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_ObtainItems_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:OnHidden Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_UniFallView_Reward_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Reward_Common_Base:BindEvent_List_ObtainItems_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_IntelCenter_Settlement_Reward_Common_Base
