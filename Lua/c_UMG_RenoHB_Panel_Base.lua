local c_UMG_RenoHB_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RenoHB_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Inprocess_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Inprocess_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Claimed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Claimed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_Content_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Label_Content_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Claim_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Claim_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Claim_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_Keyboard_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_Keyboard_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_List_Task_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_List_Task_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_ChapterTab_List_Tab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_ChapterTab_List_Tab_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_ChapterTab_List_Tab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_ChapterTab_List_Tab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_RenoHB_Panel_Base:BindEvent_List_Task_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_RenoHB_Panel_Base:BindEvent_List_Task_BP_OnEntryInitialized Please override this function on Controller")
end

return c_UMG_RenoHB_Panel_Base
