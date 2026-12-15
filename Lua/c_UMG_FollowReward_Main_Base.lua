local c_UMG_FollowReward_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FollowReward_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Media_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_MediaReward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_1_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_2_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_3_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_3_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_4_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_4_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SocialMedia_Reward_5_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SocialMedia_Reward_5_Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:BindEvent_List_SocialMedia_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:BindEvent_List_SocialMedia_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_FollowReward_Main_Base:BindEvent_List_SocialMedia_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_FollowReward_Main_Base:BindEvent_List_SocialMedia_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_FollowReward_Main_Base
