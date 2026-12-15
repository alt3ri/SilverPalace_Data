local c_UMG_Benefits_Reward_Claim_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Benefits_Reward_Claim_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_List_Reward_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Benefits_Reward_Claim_Panel_Base
